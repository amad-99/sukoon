package com.example.sukoon

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import android.widget.RemoteViews
import androidx.core.content.ContextCompat
import java.util.Calendar
import java.util.Locale

/** Home-screen widget: all of today's prayer times in one compact row. */
object DailyPrayerWidgetUpdater {
    private const val TAG = "SukoonDailyWidget"

    private val nameIds = intArrayOf(
        R.id.widget_name_0,
        R.id.widget_name_1,
        R.id.widget_name_2,
        R.id.widget_name_3,
        R.id.widget_name_4,
        R.id.widget_name_5,
    )
    private val timeIds = intArrayOf(
        R.id.widget_time_0,
        R.id.widget_time_1,
        R.id.widget_time_2,
        R.id.widget_time_3,
        R.id.widget_time_4,
        R.id.widget_time_5,
    )

    fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, DailyPrayerWidgetProvider::class.java),
        )
        for (id in ids) {
            updateAppWidget(context, manager, id)
        }
    }

    fun updateAppWidget(
        context: Context,
        manager: AppWidgetManager,
        appWidgetId: Int,
    ) {
        try {
            val views = RemoteViews(context.packageName, R.layout.widget_daily_prayer)
            val city = PrayerWidgetStore.city(context)
            val prayers = PrayerWidgetStore.todayPrayers(context)
            val next = PrayerWidgetStore.nextPrayer(context)
            val now = System.currentTimeMillis()
            val rtl = PrayerWidgetStore.isRtl(context)

            PrayerWidgetUpdater.applyLayoutDirection(views, R.id.widget_daily_root, rtl)

            val dailyTitle = PrayerWidgetStore.dailyTitle(context)
            val title = if (city.isBlank()) dailyTitle else "$dailyTitle · $city"
            views.setTextViewText(R.id.widget_daily_title, title)

            val accent = ContextCompat.getColor(context, R.color.widget_accent)
            val onPrimary = ContextCompat.getColor(context, R.color.widget_on_primary)
            val muted = ContextCompat.getColor(context, R.color.widget_on_primary_muted)

            for (i in 0 until 6) {
                if (i < prayers.size) {
                    val p = prayers[i]
                    val isNext = next != null && next.timeMs == p.timeMs
                    val passed = p.timeMs <= now && !isNext
                    views.setTextViewText(nameIds[i], p.name)
                    views.setTextViewText(timeIds[i], formatClock(p.timeMs))
                    views.setTextColor(nameIds[i], if (isNext) accent else muted)
                    views.setTextColor(
                        timeIds[i],
                        when {
                            isNext -> accent
                            passed -> muted
                            else -> onPrimary
                        },
                    )
                } else {
                    views.setTextViewText(nameIds[i], "—")
                    views.setTextViewText(timeIds[i], "—")
                    views.setTextColor(nameIds[i], muted)
                    views.setTextColor(timeIds[i], muted)
                }
            }

            val openApp = PendingIntent.getActivity(
                context,
                appWidgetId + 9000,
                Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                },
                pendingFlags(),
            )
            views.setOnClickPendingIntent(R.id.widget_daily_root, openApp)
            manager.updateAppWidget(appWidgetId, views)
        } catch (e: Exception) {
            Log.e(TAG, "updateAppWidget failed: ${e.message}", e)
        }
    }

    private fun pendingFlags(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
    }

    private fun formatClock(timeMs: Long): String {
        val cal = Calendar.getInstance().apply { timeInMillis = timeMs }
        return String.format(
            Locale.US,
            "%02d:%02d",
            cal.get(Calendar.HOUR_OF_DAY),
            cal.get(Calendar.MINUTE),
        )
    }
}
