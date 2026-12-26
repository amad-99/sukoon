package com.example.sukoon

import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import android.util.Log

/**
 * Catch-up helper for widgets and prayer mute.
 *
 * A sticky foreground service used to keep this work alive, but Android then
 * requires a permanent status-bar notification and the 30s tick drained battery.
 * Widgets, mute, and prayer flips now stay alive through AlarmManager, widget
 * updates, and a periodic heartbeat — with no always-on notification.
 */
class PrayerGuardService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Leftover starts from an older install: never stay in the foreground.
        stopSelfSafely()
        return START_NOT_STICKY
    }

    private fun stopSelfSafely() {
        try {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } catch (_: Exception) {
        }
        stopSelf()
    }

    companion object {
        private const val TAG = "SukoonGuard"
        private const val NOTIF_ID = 71002
        private val OLD_NOTIF_IDS = intArrayOf(71002, 71003)
        const val ACTION_START = "com.example.sukoon.GUARD_START"
        const val ACTION_STOP = "com.example.sukoon.GUARD_STOP"

        fun shouldRun(context: Context): Boolean {
            return PrayerWidgetUpdater.anyWidgetPresent(context) ||
                MutePlanner.isEnabled(context)
        }

        /** Refresh widgets / mute and keep the heartbeat armed. Never shows a notification. */
        fun sync(context: Context) {
            stop(context)
            cancelNotifications(context)
            if (!shouldRun(context)) {
                PrayerWidgetUpdater.scheduleHeartbeat(context)
                return
            }
            try {
                catchUpNow(context)
            } catch (e: Exception) {
                Log.e(TAG, "catch-up failed: ${e.message}", e)
            }
            PrayerWidgetUpdater.scheduleHeartbeat(context)
        }

        fun catchUpNow(context: Context) {
            PrayerScheduleExtender.ensureFresh(context)
            if (PrayerWidgetUpdater.anyWidgetPresent(context)) {
                PrayerWidgetUpdater.refreshViews(context)
            }
            MutePlanner.catchUp(context)
            MutePlanner.rearm(context)
        }

        fun start(context: Context) {
            sync(context)
        }

        fun stop(context: Context) {
            try {
                context.stopService(Intent(context, PrayerGuardService::class.java))
            } catch (_: Exception) {
            }
        }

        fun cancelNotifications(context: Context) {
            try {
                val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                for (id in OLD_NOTIF_IDS) {
                    nm.cancel(id)
                }
                nm.cancel(NOTIF_ID)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    nm.deleteNotificationChannel("sukoon_prayer_guard")
                    nm.deleteNotificationChannel("sukoon_prayer_guard_quiet")
                }
            } catch (_: Exception) {
            }
        }
    }
}
