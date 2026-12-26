package com.example.sukoon

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject

/** Schedules ENTER/EXIT mute alarms. Prefers AlarmClock (most reliable under Doze/OEM). */
object MuteScheduler {
    private const val TAG = "SukoonMute"
    const val MAX_WINDOWS = 70

    fun cancelAll(context: Context, restoreMute: Boolean = true) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (i in 0 until MAX_WINDOWS) {
            am.cancel(pending(context, requestEnter(i), MuteAlarmReceiver.ACTION_ENTER))
            am.cancel(pending(context, requestExit(i), MuteAlarmReceiver.ACTION_EXIT))
            am.cancel(pending(context, requestEnterBackup(i), MuteAlarmReceiver.ACTION_ENTER))
        }
        if (restoreMute) {
            MuteKeeperService.stop(context)
        }
        context.getSharedPreferences(MuteAlarmReceiver.PREFS, Context.MODE_PRIVATE)
            .edit()
            .remove(MuteBootReceiver.KEY_SCHEDULE_JSON)
            .apply()
        Log.i(TAG, "cancelled all mute alarms restore=$restoreMute")
    }

    /**
     * [windows]: list of maps with startMs, endMs, mode ("silent"|"vibrate")
     */
    fun schedule(context: Context, windows: List<Map<String, Any>>) {
        // Keep current mute while re-arming — avoid unmute flash on OEMs.
        cancelAll(context, restoreMute = false)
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
        var keeperStarted = false
        for (w in windows) {
            if (index >= MAX_WINDOWS) break
            val start = (w["startMs"] as Number).toLong()
            val end = (w["endMs"] as Number).toLong()
            val mode = (w["mode"] as? String) ?: "silent"
            if (end <= now) continue

            if (start > now) {
                setReliable(
                    context,
                    am,
                    start,
                    pending(
                        context,
                        requestEnter(index),
                        MuteAlarmReceiver.ACTION_ENTER,
                        mode,
                        end,
                    ),
                )
                // Backup if the OEM drops the primary ENTER alarm.
                val backupAt = start + 45_000L
                if (backupAt < end) {
                    setQuietBackup(
                        am,
                        backupAt,
                        pending(
                            context,
                            requestEnterBackup(index),
                            MuteAlarmReceiver.ACTION_ENTER,
                            mode,
                            end,
                        ),
                    )
                }
            } else {
                // Already inside window — start keeper immediately.
                MuteKeeperService.start(context, mode, end)
                keeperStarted = true
            }

            setReliable(
                context,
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
        if (!keeperStarted) {
            // No active window — stop any leftover keeper from a prior schedule.
            MuteKeeperService.stop(context)
        }
        Log.i(TAG, "scheduled $index mute window(s) keeper=$keeperStarted")
    }

    private fun requestEnter(i: Int) = 4000 + i * 2
    private fun requestExit(i: Int) = 4001 + i * 2
    private fun requestEnterBackup(i: Int) = 5000 + i

    private fun pending(
        context: Context,
        requestCode: Int,
        action: String,
        mode: String? = null,
        endMs: Long? = null,
    ): PendingIntent {
        val intent = Intent(context, MuteAlarmReceiver::class.java).apply {
            this.action = action
            if (mode != null) putExtra(MuteAlarmReceiver.EXTRA_MODE, mode)
            if (endMs != null) putExtra(MuteAlarmReceiver.EXTRA_END_MS, endMs)
        }
        val flags =
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        return PendingIntent.getBroadcast(context, requestCode, intent, flags)
    }

    private fun showAppPending(context: Context): PendingIntent {
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(context, MainActivity::class.java)
        return PendingIntent.getActivity(
            context,
            9001,
            launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    /**
     * AlarmClock is exempt from Doze deferral on most devices — critical for OEMs
     * where setExactAndAllowWhileIdle is delayed until the user opens the app.
     */
    private fun setReliable(
        context: Context,
        am: AlarmManager,
        triggerAt: Long,
        pi: PendingIntent,
    ) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                am.setAlarmClock(
                    AlarmManager.AlarmClockInfo(triggerAt, showAppPending(context)),
                    pi,
                )
                return
            }
        } catch (e: Exception) {
            Log.w(TAG, "setAlarmClock failed, falling back: ${e.message}")
        }

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !am.canScheduleExactAlarms()) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                } else {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                }
            } else {
                am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        } catch (e: SecurityException) {
            Log.w(TAG, "exact alarm denied: ${e.message}")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            } else {
                am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        }
    }

    private fun setQuietBackup(
        am: AlarmManager,
        triggerAt: Long,
        pi: PendingIntent,
    ) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            } else {
                am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        } catch (_: SecurityException) {
            am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
        }
    }
}
