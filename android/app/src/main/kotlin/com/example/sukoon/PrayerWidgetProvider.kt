package com.example.sukoon

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent

/** Compact home-screen widget: next prayer name, clock time, and countdown. */
class PrayerWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            PrayerWidgetUpdater.updateAppWidget(context, appWidgetManager, id)
        }
        PrayerWidgetUpdater.scheduleAlarms(context)
    }

    override fun onEnabled(context: Context) {
        PrayerWidgetUpdater.updateAll(context)
    }

    override fun onDisabled(context: Context) {
        // Daily widget may still be on the home screen — only cancel when both are gone.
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
            Intent.ACTION_SCREEN_ON,
            -> PrayerWidgetUpdater.updateAll(context)
        }
    }
}
