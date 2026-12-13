package com.example.sukoon

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/** SharedPreferences payload for the compact next-prayer home widget. */
object PrayerWidgetStore {
    const val PREFS = "sukoon_prayer_widget"
    const val KEY_NEXT_LABEL = "next_label"
    const val KEY_REMAINING_LABEL = "remaining_label"
    const val KEY_DAILY_TITLE = "daily_title"
    const val KEY_CITY = "city"
    const val KEY_RTL = "rtl"
    const val KEY_SCHEDULE_JSON = "schedule_json"
    const val KEY_LAT = "lat"
    const val KEY_LNG = "lng"
    const val KEY_NAMES_JSON = "names_json"

    fun save(context: Context, args: Map<*, *>) {
        @Suppress("UNCHECKED_CAST")
        val schedule = args["schedule"] as? List<Map<String, Any?>> ?: emptyList()
        val arr = JSONArray()
        for (entry in schedule) {
            val name = entry["name"] as? String ?: continue
            val ms = (entry["ms"] as? Number)?.toLong() ?: continue
            val o = JSONObject().put("name", name).put("ms", ms)
            (entry["key"] as? String)?.let { o.put("key", it) }
            arr.put(o)
        }

        val names = args["names"] as? Map<*, *>
        val namesJson = JSONObject()
        if (names != null) {
            for ((k, v) in names) {
                val key = k as? String ?: continue
                val label = v as? String ?: continue
                namesJson.put(key, label)
            }
        }

        val lat = (args["lat"] as? Number)?.toDouble()
        val lng = (args["lng"] as? Number)?.toDouble()

        val editor = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_NEXT_LABEL, args["nextLabel"] as? String ?: "Next Prayer")
            .putString(
                KEY_REMAINING_LABEL,
                args["remainingLabel"] as? String ?: "Time Remaining",
            )
            .putString(
                KEY_DAILY_TITLE,
                args["dailyTitle"] as? String ?: "Today's prayer times",
            )
            .putString(KEY_CITY, args["city"] as? String ?: "")
            .putBoolean(KEY_RTL, args["rtl"] as? Boolean ?: false)
            .putString(KEY_SCHEDULE_JSON, arr.toString())
            .putString(KEY_NAMES_JSON, namesJson.toString())

        if (lat != null && lng != null) {
            editor.putLong(KEY_LAT, java.lang.Double.doubleToRawLongBits(lat))
            editor.putLong(KEY_LNG, java.lang.Double.doubleToRawLongBits(lng))
        }

        // Commit so flip/midnight alarms see the full horizon immediately.
        editor.commit()
    }

    fun replaceSchedule(context: Context, entries: List<Entry>) {
        val arr = JSONArray()
        for (e in entries) {
            arr.put(JSONObject().put("key", e.key).put("name", e.name).put("ms", e.ms))
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_SCHEDULE_JSON, arr.toString())
            .commit()
    }

    /** One stored prayer/marker; [key] is fajr|sunrise|dhuhr|asr|maghrib|isha. */
    data class Entry(
        val key: String,
        val name: String,
        val ms: Long,
    )

    val PRAYER_KEYS = listOf("fajr", "sunrise", "dhuhr", "asr", "maghrib", "isha")

    /** Full stored schedule sorted by time. Older payloads lack "key" but are 6-per-day. */
    fun entries(context: Context): List<Entry> {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_SCHEDULE_JSON, null)
            ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            val out = ArrayList<Entry>(arr.length())
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                val key = o.optString("key").ifBlank { PRAYER_KEYS[i % 6] }
                out.add(Entry(key, o.getString("name"), o.getLong("ms")))
            }
            out.sortBy { it.ms }
            out
        } catch (_: Exception) {
            emptyList()
        }
    }

    fun coordinates(context: Context): Pair<Double, Double>? {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!prefs.contains(KEY_LAT) || !prefs.contains(KEY_LNG)) return null
        val lat = java.lang.Double.longBitsToDouble(prefs.getLong(KEY_LAT, 0L))
        val lng = java.lang.Double.longBitsToDouble(prefs.getLong(KEY_LNG, 0L))
        if (lat == 0.0 && lng == 0.0) return null
        return lat to lng
    }

    fun prayerLabels(context: Context): Map<String, String> {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_NAMES_JSON, null)
            ?: return emptyMap()
        return try {
            val o = JSONObject(raw)
            val out = LinkedHashMap<String, String>(6)
            for (k in PRAYER_KEYS) {
                if (o.has(k)) out[k] = o.getString(k)
            }
            out
        } catch (_: Exception) {
            emptyMap()
        }
    }

    fun lastScheduleMs(context: Context): Long {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_SCHEDULE_JSON, null)
            ?: return 0L
        return try {
            val arr = JSONArray(raw)
            var max = 0L
            for (i in 0 until arr.length()) {
                val ms = arr.getJSONObject(i).getLong("ms")
                if (ms > max) max = ms
            }
            max
        } catch (_: Exception) {
            0L
        }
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

    /** Today's six prayer/marker times (Fajr → Isha), for the daily times widget. */
    fun todayPrayers(
        context: Context,
        nowMs: Long = System.currentTimeMillis(),
    ): List<NextPrayer> {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_SCHEDULE_JSON, null)
            ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            val calNow = java.util.Calendar.getInstance().apply { timeInMillis = nowMs }
            val y = calNow.get(java.util.Calendar.YEAR)
            val d = calNow.get(java.util.Calendar.DAY_OF_YEAR)
            val dayCal = java.util.Calendar.getInstance()
            val out = ArrayList<NextPrayer>(6)
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                val ms = o.getLong("ms")
                dayCal.timeInMillis = ms
                if (dayCal.get(java.util.Calendar.YEAR) != y ||
                    dayCal.get(java.util.Calendar.DAY_OF_YEAR) != d
                ) {
                    continue
                }
                out.add(NextPrayer(o.getString("name"), ms))
                if (out.size >= 6) break
            }
            out
        } catch (_: Exception) {
            emptyList()
        }
    }

    fun nextLabel(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_NEXT_LABEL, "Next Prayer") ?: "Next Prayer"

    fun remainingLabel(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_REMAINING_LABEL, "Time Remaining") ?: "Time Remaining"

    fun dailyTitle(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_DAILY_TITLE, "Today's prayer times")
            ?: "Today's prayer times"

    fun city(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_CITY, "") ?: ""

    fun isRtl(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getBoolean(KEY_RTL, false)
}
