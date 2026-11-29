package com.example.sukoon

import android.content.Context
import android.util.Log
import com.batoulapps.adhan.CalculationMethod
import com.batoulapps.adhan.Coordinates
import com.batoulapps.adhan.Madhab
import com.batoulapps.adhan.PrayerTimes
import com.batoulapps.adhan.data.DateComponents
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.TimeZone

/**
 * When the Flutter-pushed schedule runs out, recalculate prayer times on-device
 * from the last known coordinates so widgets never need the app opened again.
 */
object PrayerScheduleExtender {
    private const val TAG = "SukoonWidget"
    /** Keep at least this many days ahead on disk. */
    private const val MIN_REMAINING_DAYS = 7
    /** How far to refill when top-up is needed. */
    private const val REFILL_DAYS = 30

    /**
     * If the stored schedule ends sooner than [MIN_REMAINING_DAYS], replace the
     * future portion with freshly calculated times (MWL + Hanafi Asr).
     */
    fun ensureFresh(context: Context, nowMs: Long = System.currentTimeMillis()): Boolean {
        val coords = PrayerWidgetStore.coordinates(context) ?: return false
        val labels = PrayerWidgetStore.prayerLabels(context)
        if (labels.size < 6) return false

        val lastMs = PrayerWidgetStore.lastScheduleMs(context)
        val minHorizon = nowMs + MIN_REMAINING_DAYS * 24L * 60L * 60L * 1000L
        if (lastMs >= minHorizon) return false

        return try {
            val arr = buildSchedule(coords.first, coords.second, labels, nowMs, REFILL_DAYS)
            PrayerWidgetStore.replaceSchedule(context, arr)
            Log.i(TAG, "native refill: ${arr.length() / 6} day(s) for ${coords.first},${coords.second}")
            true
        } catch (e: Exception) {
            Log.e(TAG, "native refill failed: ${e.message}", e)
            false
        }
    }

    private fun buildSchedule(
        lat: Double,
        lng: Double,
        labels: Map<String, String>,
        nowMs: Long,
        days: Int,
    ): JSONArray {
        val coordinates = Coordinates(lat, lng)
        val params = CalculationMethod.MUSLIM_WORLD_LEAGUE.parameters.apply {
            madhab = Madhab.HANAFI
        }
        val tz = TimeZone.getDefault()
        val dayCal = Calendar.getInstance(tz).apply {
            timeInMillis = nowMs
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val arr = JSONArray()
        for (i in 0 until days) {
            val y = dayCal.get(Calendar.YEAR)
            val m = dayCal.get(Calendar.MONTH) + 1
            val d = dayCal.get(Calendar.DAY_OF_MONTH)
            val date = DateComponents(y, m, d)
            val times = PrayerTimes(coordinates, date, params)
            put(arr, labels["fajr"] ?: "Fajr", times.fajr.time)
            put(arr, labels["sunrise"] ?: "Sunrise", times.sunrise.time)
            put(arr, labels["dhuhr"] ?: "Dhuhr", times.dhuhr.time)
            put(arr, labels["asr"] ?: "Asr", times.asr.time)
            put(arr, labels["maghrib"] ?: "Maghrib", times.maghrib.time)
            put(arr, labels["isha"] ?: "Isha", times.isha.time)
            dayCal.add(Calendar.DAY_OF_YEAR, 1)
        }
        return arr
    }

    private fun put(arr: JSONArray, name: String, epochMs: Long) {
        arr.put(JSONObject().put("name", name).put("ms", epochMs))
    }
}
