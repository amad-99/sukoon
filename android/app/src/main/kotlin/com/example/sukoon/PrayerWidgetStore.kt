package com.example.sukoon

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/** SharedPreferences payload for the compact next-prayer home widget. */
object PrayerWidgetStore {
    const val PREFS = "sukoon_prayer_widget"
    const val KEY_NEXT_LABEL = "next_label"
    const val KEY_REMAINING_LABEL = "remaining_label"
    const val KEY_CITY = "city"
    const val KEY_RTL = "rtl"
    const val KEY_SCHEDULE_JSON = "schedule_json"

    fun save(context: Context, args: Map<*, *>) {
        @Suppress("UNCHECKED_CAST")
        val schedule = args["schedule"] as? List<Map<String, Any?>> ?: emptyList()
        val arr = JSONArray()
        for (entry in schedule) {
            val name = entry["name"] as? String ?: continue
            val ms = (entry["ms"] as? Number)?.toLong() ?: continue
            arr.put(JSONObject().put("name", name).put("ms", ms))
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_NEXT_LABEL, args["nextLabel"] as? String ?: "Next Prayer")
            .putString(
                KEY_REMAINING_LABEL,
                args["remainingLabel"] as? String ?: "Time Remaining",
            )
            .putString(KEY_CITY, args["city"] as? String ?: "")
            .putBoolean(KEY_RTL, args["rtl"] as? Boolean ?: false)
            .putString(KEY_SCHEDULE_JSON, arr.toString())
            .apply()
    }

    data class NextPrayer(
        val name: String,
        val timeMs: Long,
    )

    fun nextPrayer(context: Context, nowMs: Long = System.currentTimeMillis()): NextPrayer? {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_SCHEDULE_JSON, null)
            ?: return null
        return try {
            val arr = JSONArray(raw)
            var best: NextPrayer? = null
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                val ms = o.getLong("ms")
                if (ms <= nowMs) continue
                val candidate = NextPrayer(o.getString("name"), ms)
                if (best == null || candidate.timeMs < best.timeMs) {
                    best = candidate
                }
            }
            best
        } catch (_: Exception) {
            null
        }
    }

    fun nextLabel(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_NEXT_LABEL, "Next Prayer") ?: "Next Prayer"

    fun remainingLabel(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_REMAINING_LABEL, "Time Remaining") ?: "Time Remaining"

    fun city(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_CITY, "") ?: ""

    fun isRtl(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getBoolean(KEY_RTL, false)
}
