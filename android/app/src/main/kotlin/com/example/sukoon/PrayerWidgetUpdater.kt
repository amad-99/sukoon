package com.example.sukoon

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import java.util.Calendar
import java.util.Locale

/** Renders and refreshes all next-prayer widget instances. */
object PrayerWidgetUpdater {
    const val ACTION_TICK = "com.example.sukoon.WIDGET_TICK"
    private const val TAG = "SukoonWidget"
    private const val REQUEST_TICK = 7101
    private const val REQUEST_SHOW = 7102

    fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, PrayerWidgetProvider::class.java),
        )
        if (ids.isEmpty()) {
            cancelTick(context)
            return
        }
        for (id in ids) {
            updateAppWidget(context, manager, id)
        }
        scheduleTick(context)
    }

    fun updateAppWidget(
        context: Context,
        manager: AppWidgetManager,
        appWidgetId: Int,
    ) {
        val views = RemoteViews(context.packageName, R.layout.widget_prayer)
        val next = PrayerWidgetStore.nextPrayer(context)
        val city = PrayerWidgetStore.city(context)
        val rtl = PrayerWidgetStore.isRtl(context)

        views.setTextViewText(R.id.widget_next_label, PrayerWidgetStore.nextLabel(context))
        views.setTextViewText(
            R.id.widget_city,
            city.ifBlank { context.getString(R.string.widget_prayer_title) },
        )
        views.setViewVisibility(
            R.id.widget_city,
            if (city.isBlank()) View.GONE else View.VISIBLE,
        )

        if (next == null) {
            views.setTextViewText(
                R.id.widget_prayer_name,
                context.getString(R.string.widget_prayer_empty),
            )
            views.setTextViewText(R.id.widget_prayer_clock, "—")
            views.setTextViewText(R.id.widget_remaining_label, "")
            stopCountdown(views)
            views.setTextViewText(R.id.widget_remaining, "—")
        } else {
            val remainingMs = (next.timeMs - System.currentTimeMillis()).coerceAtLeast(0L)
            views.setTextViewText(R.id.widget_prayer_name, next.name)
            views.setTextViewText(R.id.widget_prayer_clock, formatClock(next.timeMs))
            views.setTextViewText(
                R.id.widget_remaining_label,
                PrayerWidgetStore.remainingLabel(context),
            )
            startCountdown(views, remainingMs)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.JELLY_BEAN_MR1) {
            views.setInt(
                R.id.widget_root,
                "setLayoutDirection",
                if (rtl) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
            )
        }

        val openApp = PendingIntent.getActivity(
            context,
            appWidgetId,
            Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            pendingFlags(),
        )
        views.setOnClickPendingIntent(R.id.widget_root, openApp)
        manager.updateAppWidget(appWidgetId, views)
    }

    /** Live second-by-second countdown via system Chronometer (API 24+). */
    private fun startCountdown(views: RemoteViews, remainingMs: Long) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            val base = SystemClock.elapsedRealtime() + remainingMs
            views.setChronometerCountDown(R.id.widget_remaining, true)
            // Always wrap formatElapsedTime so width stays closer to HH:MM:SS.
            views.setChronometer(R.id.widget_remaining, base, "%s", true)
        } else {
            stopCountdown(views)
            views.setTextViewText(R.id.widget_remaining, formatRemaining(remainingMs))
        }
    }

    private fun stopCountdown(views: RemoteViews) {
        views.setChronometer(R.id.widget_remaining, SystemClock.elapsedRealtime(), null, false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            views.setChronometerCountDown(R.id.widget_remaining, false)
        }
    }

    /**
     * Fire when the current prayer ends so name/clock flip without opening the app.
     * Uses AlarmClock (same as mute) — setExactAndAllowWhileIdle is deferred on many OEMs.
     */
    fun scheduleTick(context: Context) {
        val next = PrayerWidgetStore.nextPrayer(context)
        if (next == null) {
            cancelTick(context)
            return
        }
        val now = System.currentTimeMillis()
        val triggerAt = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            // Exact prayer moment (+ a beat so remaining is past zero).
            (next.timeMs + 750L).coerceAtLeast(now + 1_000L)
        } else {
            ((now / 60_000L) + 1L) * 60_000L
        }
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pi = tickPending(context)

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                am.setAlarmClock(
                    AlarmManager.AlarmClockInfo(triggerAt, showAppPending(context)),
                    pi,
                )
                Log.i(TAG, "scheduled prayer flip via AlarmClock at $triggerAt")
                return
            }
        } catch (e: Exception) {
            Log.w(TAG, "setAlarmClock failed, falling back: ${e.message}")
        }

        try {
            when {
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.M ->
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                else ->
                    am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
            Log.i(TAG, "scheduled prayer flip via exact alarm at $triggerAt")
        } catch (_: SecurityException) {
            am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            Log.w(TAG, "scheduled prayer flip via inexact alarm at $triggerAt")
        }
    }

    private fun formatRemaining(ms: Long): String {
        val totalSec = (ms / 1000L).coerceAtLeast(0L)
        val hours = totalSec / 3600
        val minutes = (totalSec % 3600) / 60
        val seconds = totalSec % 60
        return String.format(Locale.US, "%02d:%02d:%02d", hours, minutes, seconds)
    }

    fun cancelTick(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.cancel(tickPending(context))
    }

    private fun tickPending(context: Context): PendingIntent {
        val intent = Intent(context, PrayerWidgetProvider::class.java).setAction(ACTION_TICK)
        return PendingIntent.getBroadcast(context, REQUEST_TICK, intent, pendingFlags())
    }

    private fun showAppPending(context: Context): PendingIntent {
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(context, MainActivity::class.java)
        return PendingIntent.getActivity(
            context,
            REQUEST_SHOW,
            launch,
            pendingFlags(),
        )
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
