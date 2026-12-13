package com.example.sukoon

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import org.json.JSONArray

/**
 * After reboot, re-arms mute alarms from the last schedule Flutter persisted.
 */
class MuteBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        val ok = action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_LOCKED_BOOT_COMPLETED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED ||
            action == Intent.ACTION_TIME_CHANGED ||
            action == Intent.ACTION_TIMEZONE_CHANGED
        if (!ok) return
        PrayerKeepAliveWorker.ensureScheduled(context)
        rearmMute(context)
        // Also revive home-screen prayer widgets after reboot / time change.
        try {
            PrayerWidgetUpdater.updateAll(context)
        } catch (e: Exception) {
            Log.e(MuteAlarmReceiver.TAG, "widget refresh after boot failed: ${e.message}")
        }
    }

    private fun rearmMute(context: Context) {
        if (MutePlanner.rearm(context, force = true)) return
        // Schedules saved before the planner existed: replay the stored windows.
        val prefs = context.getSharedPreferences(MuteAlarmReceiver.PREFS, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_SCHEDULE_JSON, null) ?: return
        try {
            val arr = JSONArray(raw)
            val windows = mutableListOf<Map<String, Any>>()
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                windows.add(
                    mapOf(
                        "startMs" to o.getLong("startMs"),
                        "endMs" to o.getLong("endMs"),
                        "mode" to o.getString("mode"),
                    ),
                )
            }
            MuteScheduler.schedule(context, windows)
            Log.i(MuteAlarmReceiver.TAG, "re-armed ${windows.size} windows after boot")
        } catch (e: Exception) {
            Log.e(MuteAlarmReceiver.TAG, "boot reschedule failed: ${e.message}")
        }
    }

    companion object {
        const val KEY_SCHEDULE_JSON = "schedule_json"
    }
}
