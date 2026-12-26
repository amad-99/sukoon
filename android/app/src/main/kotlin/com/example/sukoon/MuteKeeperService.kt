package com.example.sukoon

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.util.Log

/**
 * Keeps prayer mute applied while a mute window is active.
 * Some OEMs revert ringer mode unless a foreground service is running.
 */
class MuteKeeperService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var wakeLock: PowerManager.WakeLock? = null
    private var endAtMs: Long = 0L
    private var mode: String = "silent"

    private val reapplyRunnable = object : Runnable {
        override fun run() {
            val now = System.currentTimeMillis()
            if (now >= endAtMs) {
                stopAndRestore()
                return
            }
            apply(mode)
            handler.postDelayed(this, REAPPLY_MS)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopAndRestore()
                return START_NOT_STICKY
            }
            else -> {
                mode = intent?.getStringExtra(EXTRA_MODE) ?: "silent"
                endAtMs = intent?.getLongExtra(EXTRA_END_MS, 0L) ?: 0L
                if (endAtMs <= System.currentTimeMillis()) {
                    stopAndRestore()
                    return START_NOT_STICKY
                }
                startAsForeground()
                apply(mode)
                handler.removeCallbacks(reapplyRunnable)
                handler.postDelayed(reapplyRunnable, REAPPLY_MS)
                // Hard stop at end even if EXIT alarm is dropped by OEM.
                handler.postDelayed({ stopAndRestore() }, (endAtMs - System.currentTimeMillis()).coerceAtLeast(0))
            }
        }
        return START_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        releaseWakeLock()
        super.onDestroy()
    }

    private fun apply(mode: String) {
        val audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val prefs = getSharedPreferences(MuteAlarmReceiver.PREFS, MODE_PRIVATE)
        if (!prefs.getBoolean(MuteAlarmReceiver.KEY_MUTED, false)) {
            prefs.edit()
                .putInt(MuteAlarmReceiver.KEY_PREV_RINGER, audio.ringerMode)
                .putInt(
                    MuteAlarmReceiver.KEY_PREV_FILTER,
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        nm.currentInterruptionFilter
                    } else {
                        NotificationManager.INTERRUPTION_FILTER_ALL
                    },
                )
                .apply()
        }
        acquireWakeLock()
        try {
            val ok = MuteAlarmReceiver.applyMute(audio, nm, mode)
            prefs.edit().putBoolean(MuteAlarmReceiver.KEY_MUTED, ok).apply()
            Log.i(TAG, "keeper reapply mode=$mode ok=$ok")
        } finally {
            releaseWakeLock()
        }
    }

    private fun stopAndRestore() {
        handler.removeCallbacksAndMessages(null)
        val prefs = getSharedPreferences(MuteAlarmReceiver.PREFS, MODE_PRIVATE)
        // Only restore when we actually muted — never force Normal on reschedule.
        if (prefs.getBoolean(MuteAlarmReceiver.KEY_MUTED, false)) {
            val audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            MuteAlarmReceiver.restore(audio, nm, prefs)
        }
        releaseWakeLock()
        try {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } catch (_: Exception) {
        }
        stopSelf()
    }

    private fun startAsForeground() {
        ensureChannel()
        val openApp = PendingIntent.getActivity(
            this,
            0,
            packageManager.getLaunchIntentForPackage(packageName),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification: Notification =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(this, CHANNEL_ID)
                    .setContentTitle("Sukoon")
                    .setContentText("Prayer mute is active")
                    .setSmallIcon(android.R.drawable.ic_lock_silent_mode)
                    .setContentIntent(openApp)
                    .setOngoing(true)
                    .setOnlyAlertOnce(true)
                    .setShowWhen(false)
                    .setPriority(Notification.PRIORITY_LOW)
                    .build()
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(this)
                    .setContentTitle("Sukoon")
                    .setContentText("Prayer mute is active")
                    .setSmallIcon(android.R.drawable.ic_lock_silent_mode)
                    .setContentIntent(openApp)
                    .setOngoing(true)
                    .setOnlyAlertOnce(true)
                    .setShowWhen(false)
                    .setPriority(Notification.PRIORITY_LOW)
                    .build()
            }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIF_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIF_ID, notification)
        } else {
            startForeground(NOTIF_ID, notification)
        }
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Prayer mute",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Shown while Sukoon keeps the phone muted for prayer"
            setShowBadge(false)
        }
        nm.createNotificationChannel(channel)
    }

    private fun acquireWakeLock() {
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        if (wakeLock == null) {
            wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "sukoon:mute_keeper").apply {
                setReferenceCounted(false)
            }
        }
        try {
            if (wakeLock?.isHeld == true) wakeLock?.release()
        } catch (_: Exception) {
        }
        try {
            // Short lock only while ringer/DND is being applied.
            wakeLock?.acquire(15_000L)
        } catch (e: Exception) {
            Log.w(TAG, "wakelock acquire failed: ${e.message}")
        }
    }

    private fun releaseWakeLock() {
        try {
            if (wakeLock?.isHeld == true) wakeLock?.release()
        } catch (_: Exception) {
        }
        wakeLock = null
    }

    companion object {
        private const val TAG = "SukoonMute"
        private const val CHANNEL_ID = "sukoon_mute_keeper"
        private const val NOTIF_ID = 71001
        private const val REAPPLY_MS = 60_000L
        const val ACTION_START = "com.example.sukoon.MUTE_KEEPER_START"
        const val ACTION_STOP = "com.example.sukoon.MUTE_KEEPER_STOP"
        const val EXTRA_MODE = "mode"
        const val EXTRA_END_MS = "end_ms"

        fun start(context: Context, mode: String, endAtMs: Long) {
            val i = Intent(context, MuteKeeperService::class.java).apply {
                action = ACTION_START
                putExtra(EXTRA_MODE, mode)
                putExtra(EXTRA_END_MS, endAtMs)
            }
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(i)
                } else {
                    context.startService(i)
                }
            } catch (e: Exception) {
                // Background FGS starts are blocked outside alarm/boot contexts on
                // Android 12+; still apply mute once so the window isn't missed.
                Log.w(TAG, "keeper start blocked, applying once: ${e.message}")
                MuteAlarmReceiver.applyAndRemember(context, mode)
            }
        }

        fun stop(context: Context) {
            val i = Intent(context, MuteKeeperService::class.java).apply {
                action = ACTION_STOP
            }
            try {
                context.startService(i)
            } catch (_: Exception) {
                context.stopService(Intent(context, MuteKeeperService::class.java))
            }
        }
    }
}
