package com.example.sukoon

import android.content.Context
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/**
 * Builds auto-mute windows on-device from the stored prayer schedule and the
 * user's mute settings, so mute keeps working for days without opening the app.
 */
object MutePlanner {
    private const val TAG = "SukoonMute"
    private const val PREFS = "sukoon_mute_config"
    private const val KEY_ENABLED = "enabled"
    private const val KEY_MODE = "mode"
    private const val KEY_OFFSET = "offset_minutes"
    private const val KEY_DURATION = "duration_minutes"
    private const val KEY_FRIDAY_DURATION = "friday_duration_minutes"
    private const val KEY_LAST_PLAN_AT = "last_plan_at"
    private const val MINUTE_MS = 60_000L
    /** Re-arm identical plans at most this often (OEMs sometimes drop alarms silently). */
    private const val REARM_INTERVAL_MS = 60 * MINUTE_MS
    /** A window ending this soon is treated as finished (alarms can fire a little early). */
    private const val END_GRACE_MS = MINUTE_MS

    data class Config(
        val enabled: Boolean,
        val mode: String,
        val offsetMinutes: Int,
        val durationMinutes: Int,
        val fridayDurationMinutes: Int,
    )

    fun saveConfig(context: Context, args: Map<*, *>) {
        val duration = (args["durationMinutes"] as? Number)?.toInt() ?: 20
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_ENABLED, args["enabled"] as? Boolean ?: true)
            .putString(KEY_MODE, args["mode"] as? String ?: "silent")
            .putInt(KEY_OFFSET, (args["offsetMinutes"] as? Number)?.toInt() ?: 0)
            .putInt(KEY_DURATION, duration)
            .putInt(
                KEY_FRIDAY_DURATION,
                (args["fridayDurationMinutes"] as? Number)?.toInt() ?: duration,
            )
            .remove(KEY_LAST_PLAN_AT)
            .commit()
    }

    fun disable(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_ENABLED, false)
            .remove(KEY_LAST_PLAN_AT)
            .commit()
    }

    fun isEnabled(context: Context): Boolean {
        val cfg = config(context) ?: return false
        return cfg.enabled
    }

    /**
     * If an ENTER/EXIT alarm was dropped, apply or restore mute from the
     * stored prayer schedule so the phone still silences at Adhan.
     */
    fun catchUp(context: Context) {
        try {
            val cfg = config(context) ?: return
            val prefs = context.getSharedPreferences(MuteAlarmReceiver.PREFS, Context.MODE_PRIVATE)
            val muted = prefs.getBoolean(MuteAlarmReceiver.KEY_MUTED, false)
            if (!cfg.enabled) {
                if (muted) restoreNow(context, prefs)
                return
            }
            val now = System.currentTimeMillis()
            val active = buildWindows(context, cfg, now).firstOrNull { w ->
                val start = (w["startMs"] as Number).toLong()
                val end = (w["endMs"] as Number).toLong()
                now >= start && now < end
            }
            if (active != null) {
                val mode = active["mode"] as? String ?: cfg.mode
                val end = (active["endMs"] as Number).toLong()
                MuteAlarmReceiver.applyAndRemember(context, mode)
                MuteKeeperService.start(context, mode, end)
            } else if (muted) {
                restoreNow(context, prefs)
            }
        } catch (e: Exception) {
            Log.e(TAG, "catchUp failed: ${e.message}", e)
        }
    }

    private fun restoreNow(context: Context, prefs: android.content.SharedPreferences) {
        MuteKeeperService.stop(context)
        if (prefs.getBoolean(MuteAlarmReceiver.KEY_MUTED, false)) {
            val audio = context.getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager
            MuteAlarmReceiver.restore(audio, nm, prefs)
        }
    }

    private fun config(context: Context): Config? {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!prefs.contains(KEY_ENABLED)) return null
        return Config(
            enabled = prefs.getBoolean(KEY_ENABLED, false),
            mode = prefs.getString(KEY_MODE, "silent") ?: "silent",
            offsetMinutes = prefs.getInt(KEY_OFFSET, 0),
            durationMinutes = prefs.getInt(KEY_DURATION, 20),
            fridayDurationMinutes = prefs.getInt(KEY_FRIDAY_DURATION, 20),
        )
    }

    /**
     * Recompute and arm upcoming mute windows. Returns false when auto-mute is
     * off or was never configured. [fallback] is used only when no stored prayer
     * schedule exists yet.
     */
    fun rearm(
        context: Context,
        force: Boolean = false,
        fallback: List<Map<String, Any>> = emptyList(),
    ): Boolean {
        return try {
            val cfg = config(context) ?: return false
            if (!cfg.enabled) return false
            val now = System.currentTimeMillis()

            var windows = buildWindows(context, cfg, now)
            if (windows.isEmpty()) {
                windows = fallback.filter { (it["endMs"] as Number).toLong() > now + END_GRACE_MS }
            }

            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val lastAt = prefs.getLong(KEY_LAST_PLAN_AT, 0L)
            val unchanged = toJson(windows) == storedPlanJson(context)
            // Always re-set alarms when forced (OEM may have dropped them).
            // Unforced ticks skip only when the plan is identical and recent.
            if (!force && unchanged && now - lastAt in 0 until REARM_INTERVAL_MS) {
                MutePlanner.catchUp(context)
                return true
            }

            MuteScheduler.schedule(context, windows)
            prefs.edit().putLong(KEY_LAST_PLAN_AT, now).apply()
            Log.i(TAG, "planner armed ${windows.size} window(s) force=$force")
            true
        } catch (e: Exception) {
            Log.e(TAG, "planner rearm failed: ${e.message}", e)
            false
        }
    }

    private fun buildWindows(context: Context, cfg: Config, nowMs: Long): List<Map<String, Any>> {
        PrayerScheduleExtender.ensureFresh(context, nowMs)
        val cal = Calendar.getInstance()
        val out = ArrayList<Map<String, Any>>()
        for (e in PrayerWidgetStore.entries(context)) {
            if (e.key == "sunrise") continue
            cal.timeInMillis = e.ms
            val isFridayDhuhr =
                e.key == "dhuhr" && cal.get(Calendar.DAY_OF_WEEK) == Calendar.FRIDAY
            val length = if (isFridayDhuhr) cfg.fridayDurationMinutes else cfg.durationMinutes
            val start = e.ms + cfg.offsetMinutes * MINUTE_MS
            val end = start + length * MINUTE_MS
            if (end <= nowMs + END_GRACE_MS) continue
            out.add(mapOf("startMs" to start, "endMs" to end, "mode" to cfg.mode))
            if (out.size >= MuteScheduler.MAX_WINDOWS) break
        }
        return out
    }

    private fun toJson(windows: List<Map<String, Any>>): String {
        val arr = JSONArray()
        for (w in windows) {
            arr.put(
                JSONObject()
                    .put("startMs", (w["startMs"] as Number).toLong())
                    .put("endMs", (w["endMs"] as Number).toLong())
                    .put("mode", w["mode"] as? String ?: "silent"),
            )
        }
        return arr.toString()
    }

    private fun storedPlanJson(context: Context): String? =
        context.getSharedPreferences(MuteAlarmReceiver.PREFS, Context.MODE_PRIVATE)
            .getString(MuteBootReceiver.KEY_SCHEDULE_JSON, null)
}
