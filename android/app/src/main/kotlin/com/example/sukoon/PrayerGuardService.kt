package com.example.sukoon

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log

/**
 * Stays alive while a widget is on the home screen or auto-mute is on.
 * OEM battery managers drop AlarmManager work after the app sits unused;
 * this service keeps the countdown from going negative and applies mute
 * even if the ENTER alarm never fires.
 */
class PrayerGuardService : Service() {
    private val handler = Handler(Looper.getMainLooper())

    private val tick = object : Runnable {
        override fun run() {
            try {
                tickOnce()
            } catch (e: Exception) {
                Log.e(TAG, "tick failed: ${e.message}", e)
            }
            handler.postDelayed(this, TICK_MS)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopSelfSafely()
            return START_NOT_STICKY
        }
        if (!shouldRun(this) || AppVisibility.inForeground) {
            stopSelfSafely()
            return START_NOT_STICKY
        }
        try {
            startAsForeground()
        } catch (e: Exception) {
            Log.e(TAG, "foreground start failed: ${e.message}", e)
            stopSelf()
            return START_NOT_STICKY
        }
        handler.removeCallbacks(tick)
        handler.post(tick)
        PrayerWidgetUpdater.scheduleHeartbeat(this)
        return START_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }

    private fun tickOnce() {
        if (!shouldRun(this) || AppVisibility.inForeground) {
            stopSelfSafely()
            return
        }
        PrayerScheduleExtender.ensureFresh(this)
        if (PrayerWidgetUpdater.anyWidgetPresent(this)) {
            PrayerWidgetUpdater.refreshViews(this)
        }
        MutePlanner.catchUp(this)
        MutePlanner.rearm(this)
    }

    private fun stopSelfSafely() {
        handler.removeCallbacksAndMessages(null)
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
        val text = guardText()
        val builder =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(this, CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(this)
            }
        builder
            .setContentTitle(getString(R.string.guard_notification_title))
            .setContentText(text)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentIntent(openApp)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setPriority(Notification.PRIORITY_MIN)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_DEFERRED)
        }
        val notification = builder.build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIF_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIF_ID, notification)
        }
    }

    private fun guardText(): String {
        val widgets = PrayerWidgetUpdater.anyWidgetPresent(this)
        val mute = MutePlanner.isEnabled(this)
        return when {
            widgets && mute -> getString(R.string.guard_notification_text_both)
            mute -> getString(R.string.guard_notification_text_mute)
            else -> getString(R.string.guard_notification_text_widgets)
        }
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val channel = NotificationChannel(
            CHANNEL_ID,
            getString(R.string.guard_channel_name),
            NotificationManager.IMPORTANCE_MIN,
        ).apply {
            description = getString(R.string.guard_channel_desc)
            setShowBadge(false)
            setSound(null, null)
            enableVibration(false)
        }
        nm.createNotificationChannel(channel)
    }

    companion object {
        private const val TAG = "SukoonGuard"
        // New id so Android picks up IMPORTANCE_MIN; old channel stays unused.
        private const val CHANNEL_ID = "sukoon_prayer_guard_quiet"
        private const val NOTIF_ID = 71002
        private const val TICK_MS = 30_000L
        const val ACTION_START = "com.example.sukoon.GUARD_START"
        const val ACTION_STOP = "com.example.sukoon.GUARD_STOP"

        fun shouldRun(context: Context): Boolean {
            return PrayerWidgetUpdater.anyWidgetPresent(context) ||
                MutePlanner.isEnabled(context)
        }

        fun sync(context: Context) {
            // While the app is open, keep the status bar clear.
            if (AppVisibility.inForeground) {
                stop(context)
                return
            }
            if (shouldRun(context)) start(context) else stop(context)
        }

        fun start(context: Context) {
            val i = Intent(context, PrayerGuardService::class.java).apply {
                action = ACTION_START
            }
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(i)
                } else {
                    context.startService(i)
                }
            } catch (e: Exception) {
                Log.w(TAG, "guard start blocked: ${e.message}")
            }
        }

        fun stop(context: Context) {
            val i = Intent(context, PrayerGuardService::class.java).apply {
                action = ACTION_STOP
            }
            try {
                context.startService(i)
            } catch (_: Exception) {
                context.stopService(Intent(context, PrayerGuardService::class.java))
            }
        }
    }
}
