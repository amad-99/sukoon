package com.example.sukoon

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject

/** Schedules exact ENTER/EXIT mute alarms for prayer windows. */
object MuteScheduler {
    private const val TAG = "SukoonMute"
    private const val MAX_WINDOWS = 24

    fun cancelAll(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (i in 0 until MAX_WINDOWS) {
            am.cancel(pending(context, requestEnter(i), MuteAlarmReceiver.ACTION_ENTER))
            am.cancel(pending(context, requestExit(i), MuteAlarmReceiver.ACTION_EXIT))
        }
        context.getSharedPreferences(MuteAlarmReceiver.PREFS, Context.MODE_PRIVATE)
            .edit()
            .remove(MuteBootReceiver.KEY_SCHEDULE_JSON)
            .apply()
        Log.i(TAG, "cancelled all mute alarms")
    }

    /**
     * [windows]: list of maps with startMs, endMs, mode ("silent"|"vibrate")
     */
    fun schedule(context: Context, windows: List<Map<String, Any>>) {
        cancelAll(context)
        // Persist for BOOT_COMPLETED re-arm.
        val arr = JSONArray()
        for (w in windows) {
            arr.put(
                JSONObject()
                    .put("startMs", (w["startMs"] as Number).toLong())
                    .put("endMs", (w["endMs"] as Number).toLong())
                    .put("mode", (w["mode"] as? String) ?: "silent"),
            )
        }
        context.getSharedPreferences(MuteAlarmReceiver.PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(MuteBootReceiver.KEY_SCHEDULE_JSON, arr.toString())
            .apply()

        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val now = System.currentTimeMillis()
        var index = 0
        for (w in windows) {
            if (index >= MAX_WINDOWS) break
            val start = (w["startMs"] as Number).toLong()
            val end = (w["endMs"] as Number).toLong()
            val mode = (w["mode"] as? String) ?: "silent"
            if (end <= now) continue

            if (start > now) {
                setExact(
                    am,
                    start,
                    pending(
                        context,
                        requestEnter(index),
                        MuteAlarmReceiver.ACTION_ENTER,
                        mode,
                    ),
                )
            } else {
                // Already inside window — apply immediately.
                val intent = Intent(context, MuteAlarmReceiver::class.java).apply {
                    action = MuteAlarmReceiver.ACTION_ENTER
                    putExtra(MuteAlarmReceiver.EXTRA_MODE, mode)
                }
                context.sendBroadcast(intent)
            }

            setExact(
                am,
                end,
                pending(
                    context,
                    requestExit(index),
                    MuteAlarmReceiver.ACTION_EXIT,
                ),
            )
            index++
        }
        Log.i(TAG, "scheduled $index mute window(s)")
    }

    private fun requestEnter(i: Int) = 4000 + i * 2
    private fun requestExit(i: Int) = 4001 + i * 2

    private fun pending(
        context: Context,
        requestCode: Int,
        action: String,
        mode: String? = null,
    ): PendingIntent {
        val intent = Intent(context, MuteAlarmReceiver::class.java).apply {
            this.action = action
            if (mode != null) putExtra(MuteAlarmReceiver.EXTRA_MODE, mode)
        }
        val flags =
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        return PendingIntent.getBroadcast(context, requestCode, intent, flags)
    }

    private fun setExact(am: AlarmManager, triggerAt: Long, pi: PendingIntent) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            } else {
                am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        } catch (e: SecurityException) {
            // Android 12+ may require SCHEDULE_EXACT_ALARM; fall back.
            Log.w(TAG, "exact alarm denied, using setAndAllowWhileIdle: ${e.message}")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            } else {
                am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        }
    }
}
