package com.example.sukoon

import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.os.Build
import android.os.PowerManager
import android.util.Log

/**
 * Fired by AlarmManager. Starts/stops [MuteKeeperService] so mute works even
 * when the Flutter UI process is dead.
 */
class MuteAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent == null) return
        val action = intent.action ?: return
        val pendingResult = goAsync()
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "sukoon:mute_alarm")
        wakeLock.setReferenceCounted(false)
        wakeLock.acquire(30_000L)

        try {
            when (action) {
                ACTION_ENTER -> {
                    val mode = intent.getStringExtra(EXTRA_MODE) ?: "silent"
                    val endMs = intent.getLongExtra(EXTRA_END_MS, 0L).let {
                        if (it > 0) it else System.currentTimeMillis() + 20 * 60_000L
                    }
                    // Apply once immediately, then hand off to keeper service.
                    val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
                    val notifications =
                        context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                    val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                    if (!prefs.getBoolean(KEY_MUTED, false)) {
                        prefs.edit()
                            .putInt(KEY_PREV_RINGER, audio.ringerMode)
                            .putInt(
                                KEY_PREV_FILTER,
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                                    notifications.currentInterruptionFilter
                                } else {
                                    NotificationManager.INTERRUPTION_FILTER_ALL
                                },
                            )
                            .apply()
                    }
                    val ok = applyMute(audio, notifications, mode)
                    prefs.edit().putBoolean(KEY_MUTED, ok).apply()
                    MuteKeeperService.start(context, mode, endMs)
                    Log.i(TAG, "ENTER mode=$mode end=$endMs ok=$ok")
                }
                ACTION_EXIT -> {
                    // Keeper stop restores if we muted; also cover case where FGS never started.
                    MuteKeeperService.stop(context)
                    val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                    if (prefs.getBoolean(KEY_MUTED, false)) {
                        val audio =
                            context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
                        val notifications =
                            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                        restore(audio, notifications, prefs)
                    }
                    Log.i(TAG, "EXIT restored")
                    // Roll the horizon forward so the chain never runs dry.
                    MutePlanner.rearm(context, force = true)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "onReceive failed: ${e.message}", e)
        } finally {
            try {
                if (wakeLock.isHeld) wakeLock.release()
            } catch (_: Exception) {
            }
            pendingResult.finish()
        }
    }

    companion object {
        const val TAG = "SukoonMute"
        const val PREFS = "sukoon_mute"
        const val ACTION_ENTER = "com.example.sukoon.MUTE_ENTER"
        const val ACTION_EXIT = "com.example.sukoon.MUTE_EXIT"
        const val EXTRA_MODE = "mode"
        const val EXTRA_END_MS = "end_ms"
        const val KEY_MUTED = "muted_by_us"
        const val KEY_PREV_RINGER = "prev_ringer"
        const val KEY_PREV_FILTER = "prev_filter"

        /** Save the user's ringer/DND state (once) and apply [mode]. */
        fun applyAndRemember(context: Context, mode: String): Boolean {
            val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
            val notifications =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            if (!prefs.getBoolean(KEY_MUTED, false)) {
                prefs.edit()
                    .putInt(KEY_PREV_RINGER, audio.ringerMode)
                    .putInt(
                        KEY_PREV_FILTER,
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            notifications.currentInterruptionFilter
                        } else {
                            NotificationManager.INTERRUPTION_FILTER_ALL
                        },
                    )
                    .apply()
            }
            val ok = applyMute(audio, notifications, mode)
            prefs.edit().putBoolean(KEY_MUTED, ok).apply()
            return ok
        }

        fun applyMute(
            audio: AudioManager,
            notifications: NotificationManager,
            mode: String,
        ): Boolean {
            val wantVibrate = mode == "vibrate"
            return try {
                val policyOk =
                    Build.VERSION.SDK_INT < Build.VERSION_CODES.M ||
                        notifications.isNotificationPolicyAccessGranted

                if (policyOk && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    // Total silence for silent; priority for vibrate.
                    notifications.setInterruptionFilter(
                        if (wantVibrate) {
                            NotificationManager.INTERRUPTION_FILTER_PRIORITY
                        } else {
                            NotificationManager.INTERRUPTION_FILTER_NONE
                        },
                    )
                }

                audio.ringerMode =
                    if (wantVibrate) {
                        AudioManager.RINGER_MODE_VIBRATE
                    } else {
                        AudioManager.RINGER_MODE_SILENT
                    }

                // OEM fallback chain.
                if (!wantVibrate && audio.ringerMode == AudioManager.RINGER_MODE_NORMAL) {
                    audio.ringerMode = AudioManager.RINGER_MODE_VIBRATE
                }
                if (policyOk &&
                    Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                    !wantVibrate &&
                    notifications.currentInterruptionFilter ==
                    NotificationManager.INTERRUPTION_FILTER_ALL
                ) {
                    notifications.setInterruptionFilter(
                        NotificationManager.INTERRUPTION_FILTER_NONE,
                    )
                }
                true
            } catch (e: SecurityException) {
                Log.e(TAG, "applyMute security: ${e.message}")
                try {
                    audio.ringerMode = AudioManager.RINGER_MODE_VIBRATE
                    true
                } catch (e2: Exception) {
                    Log.e(TAG, "applyMute fallback failed: ${e2.message}")
                    false
                }
            } catch (e: Exception) {
                Log.e(TAG, "applyMute failed: ${e.message}")
                false
            }
        }

        fun restore(
            audio: AudioManager,
            notifications: NotificationManager,
            prefs: android.content.SharedPreferences,
        ) {
            val prevRinger =
                prefs.getInt(KEY_PREV_RINGER, AudioManager.RINGER_MODE_NORMAL)
            val prevFilter =
                prefs.getInt(
                    KEY_PREV_FILTER,
                    NotificationManager.INTERRUPTION_FILTER_ALL,
                )
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                    notifications.isNotificationPolicyAccessGranted
                ) {
                    notifications.setInterruptionFilter(prevFilter)
                }
                audio.ringerMode = prevRinger
            } catch (e: Exception) {
                Log.e(TAG, "restore failed: ${e.message}")
                try {
                    audio.ringerMode = AudioManager.RINGER_MODE_NORMAL
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                        notifications.isNotificationPolicyAccessGranted
                    ) {
                        notifications.setInterruptionFilter(
                            NotificationManager.INTERRUPTION_FILTER_ALL,
                        )
                    }
                } catch (_: Exception) {
                }
            }
            prefs.edit()
                .putBoolean(KEY_MUTED, false)
                .remove(KEY_PREV_RINGER)
                .remove(KEY_PREV_FILTER)
                .apply()
        }
    }
}
