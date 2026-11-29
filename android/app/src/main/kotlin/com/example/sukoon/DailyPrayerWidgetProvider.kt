package com.example.sukoon

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent

/** Compact home-screen widget: all prayer times for today. */
class DailyPrayerWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            DailyPrayerWidgetUpdater.updateAppWidget(context, appWidgetManager, id)
        }
        // Midnight / flip alarms live in PrayerWidgetUpdater; keep them armed
        // even when only the daily widget is installed.
        PrayerWidgetUpdater.scheduleAlarms(context)
    }

    override fun onEnabled(context: Context) {
        DailyPrayerWidgetUpdater.updateAll(context)
        PrayerWidgetUpdater.scheduleAlarms(context)
    }

    override fun onDisabled(context: Context) {
        if (!PrayerWidgetUpdater.anyWidgetPresent(context)) {
            PrayerWidgetUpdater.cancelAlarms(context)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            PrayerWidgetUpdater.ACTION_TICK,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_DATE_CHANGED,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_USER_PRESENT,
            -> {
                DailyPrayerWidgetUpdater.updateAll(context)
                if (PrayerWidgetUpdater.anyWidgetPresent(context)) {
                    PrayerWidgetUpdater.scheduleAlarms(context)
                }
            }
        }
    }
}
