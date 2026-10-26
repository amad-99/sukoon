package com.example.sukoon

import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.os.Build
import android.util.Log

/**
 * Applies / restores ringer mode from AlarmManager even when the Flutter UI
 * process is not running.
 */
class MuteAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent == null) return
        val action = intent.action ?: return
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val notifications =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        when (action) {
            ACTION_ENTER -> {
                val mode = intent.getStringExtra(EXTRA_MODE) ?: "silent"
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
                Log.i(TAG, "ENTER mode=$mode ok=$ok")
            }
            ACTION_EXIT -> {
                restore(audio, notifications, prefs)
                Log.i(TAG, "EXIT restored")
            }
        }
    }

    companion object {
        const val TAG = "SukoonMute"
        const val PREFS = "sukoon_mute"
        const val ACTION_ENTER = "com.example.sukoon.MUTE_ENTER"
        const val ACTION_EXIT = "com.example.sukoon.MUTE_EXIT"
        const val EXTRA_MODE = "mode"
        const val KEY_MUTED = "muted_by_us"
        const val KEY_PREV_RINGER = "prev_ringer"
        const val KEY_PREV_FILTER = "prev_filter"

        fun applyMute(
            audio: AudioManager,
            notifications: NotificationManager,
            mode: String,
        ): Boolean {
            val wantVibrate = mode == "vibrate"
            return try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                    notifications.isNotificationPolicyAccessGranted
                ) {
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
                // OEM fallback: if silent didn't stick, try vibrate.
                if (!wantVibrate &&
                    audio.ringerMode == AudioManager.RINGER_MODE_NORMAL
                ) {
                    audio.ringerMode = AudioManager.RINGER_MODE_VIBRATE
                }
                true
            } catch (e: SecurityException) {
                Log.e(TAG, "applyMute security: ${e.message}")
                // Last resort without policy access — may work on some OEMs.
                try {
                    audio.ringerMode =
                        if (wantVibrate) {
                            AudioManager.RINGER_MODE_VIBRATE
                        } else {
                            AudioManager.RINGER_MODE_VIBRATE
                        }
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
