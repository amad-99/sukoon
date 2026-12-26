package com.example.sukoon

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.PowerManager
import android.util.Log

/** AlarmClock heartbeat: revive the guard if an OEM killed it, then catch up. */
class PrayerGuardReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val pending = goAsync()
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "sukoon:guard_alarm")
        wakeLock.setReferenceCounted(false)
        wakeLock.acquire(20_000L)
        try {
            PrayerScheduleExtender.ensureFresh(context)
            if (PrayerWidgetUpdater.anyWidgetPresent(context)) {
                PrayerWidgetUpdater.updateAll(context)
            } else {
                MutePlanner.catchUp(context)
                MutePlanner.rearm(context, force = true)
            }
            PrayerGuardService.cancelNotifications(context)
            PrayerWidgetUpdater.scheduleHeartbeat(context)
        } catch (e: Exception) {
            Log.e("SukoonGuard", "heartbeat failed: ${e.message}", e)
        } finally {
            try {
                if (wakeLock.isHeld) wakeLock.release()
            } catch (_: Exception) {
            }
            pending.finish()
        }
    }
}
