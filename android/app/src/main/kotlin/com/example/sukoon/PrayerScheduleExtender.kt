package com.example.sukoon

import android.content.Context
import android.util.Log
import com.batoulapps.adhan.CalculationMethod
import com.batoulapps.adhan.Coordinates
import com.batoulapps.adhan.Madhab
import com.batoulapps.adhan.PrayerTimes
import com.batoulapps.adhan.data.DateComponents
import java.util.Calendar
import java.util.TimeZone

/**
 * When the Flutter-pushed schedule runs out, recalculate prayer times on-device
 * from the last known coordinates so widgets and auto-mute never need the app opened again.
 */
object PrayerScheduleExtender {
    private const val TAG = "SukoonWidget"
    /** Keep at least this many days ahead on disk. */
    private const val MIN_REMAINING_DAYS = 7
    /** How far ahead (from today) to fill when top-up is needed. */
    private const val REFILL_DAYS = 30

    /**
     * If the stored schedule ends sooner than [MIN_REMAINING_DAYS], append freshly
     * calculated days (MWL + Hanafi Asr) after the last stored day. Days already pushed
     * by the app are kept as-is (they may come from fixed city timetables).
     */
    fun ensureFresh(context: Context, nowMs: Long = System.currentTimeMillis()): Boolean {
        val coords = PrayerWidgetStore.coordinates(context) ?: return false
        val labels = PrayerWidgetStore.prayerLabels(context)
        if (labels.size < 6) return false

        val existing = PrayerWidgetStore.entries(context)
        val lastMs = existing.lastOrNull()?.ms ?: 0L
        val minHorizon = nowMs + MIN_REMAINING_DAYS * 24L * 60L * 60L * 1000L
        if (lastMs >= minHorizon) return false

        return try {
            val tz = TimeZone.getDefault()
            val today = startOfDay(tz, nowMs)
            val keepFrom = (today.clone() as Calendar).apply { add(Calendar.DAY_OF_YEAR, -1) }
            val kept = existing.filter { it.ms >= keepFrom.timeInMillis }

            val firstDay = if (lastMs > 0L) {
                startOfDay(tz, lastMs).apply { add(Calendar.DAY_OF_YEAR, 1) }
            } else {
                today.clone() as Calendar
            }
            if (firstDay.before(today)) firstDay.timeInMillis = today.timeInMillis
            val endDay = (today.clone() as Calendar).apply { add(Calendar.DAY_OF_YEAR, REFILL_DAYS) }

            val added = buildDays(coords.first, coords.second, labels, firstDay, endDay)
            PrayerWidgetStore.replaceSchedule(context, kept + added)
            Log.i(TAG, "native refill: +${added.size / 6} day(s) for ${coords.first},${coords.second}")
            true
        } catch (e: Exception) {
            Log.e(TAG, "native refill failed: ${e.message}", e)
            false
        }
    }

    private fun startOfDay(tz: TimeZone, ms: Long): Calendar =
        Calendar.getInstance(tz).apply {
            timeInMillis = ms
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }

    private fun buildDays(
        lat: Double,
        lng: Double,
        labels: Map<String, String>,
        firstDay: Calendar,
        endDay: Calendar,
    ): List<PrayerWidgetStore.Entry> {
        val coordinates = Coordinates(lat, lng)
        val params = CalculationMethod.MUSLIM_WORLD_LEAGUE.parameters.apply {
            madhab = Madhab.HANAFI
        }
        val dayCal = firstDay.clone() as Calendar
        val out = ArrayList<PrayerWidgetStore.Entry>()
        while (dayCal.before(endDay)) {
            val date = DateComponents(
                dayCal.get(Calendar.YEAR),
                dayCal.get(Calendar.MONTH) + 1,
                dayCal.get(Calendar.DAY_OF_MONTH),
            )
            val times = PrayerTimes(coordinates, date, params)
            val byKey = mapOf(
                "fajr" to times.fajr.time,
                "sunrise" to times.sunrise.time,
                "dhuhr" to times.dhuhr.time,
                "asr" to times.asr.time,
                "maghrib" to times.maghrib.time,
                "isha" to times.isha.time,
            )
            for (key in PrayerWidgetStore.PRAYER_KEYS) {
                out.add(PrayerWidgetStore.Entry(key, labels[key] ?: key, byKey.getValue(key)))
            }
            dayCal.add(Calendar.DAY_OF_YEAR, 1)
        }
        return out
    }
}
