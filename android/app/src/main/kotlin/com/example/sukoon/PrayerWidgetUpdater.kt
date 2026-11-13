package com.example.sukoon

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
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
    private const val REQUEST_FLIP = 7103
    private const val REQUEST_SHOW = 7102
    private const val MINUTE_MS = 60_000L

    fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, PrayerWidgetProvider::class.java),
        )
        if (ids.isEmpty()) {
            cancelAlarms(context)
            return
        }
        for (id in ids) {
            updateAppWidget(context, manager, id)
        }
        scheduleAlarms(context)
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
            views.setTextViewText(R.id.widget_remaining, "00:00:00")
        } else {
            val remainingMs = (next.timeMs - System.currentTimeMillis()).coerceAtLeast(0L)
            views.setTextViewText(R.id.widget_prayer_name, next.name)
            views.setTextViewText(R.id.widget_prayer_clock, formatClock(next.timeMs))
            views.setTextViewText(
                R.id.widget_remaining_label,
                PrayerWidgetStore.remainingLabel(context),
            )
            views.setTextViewText(R.id.widget_remaining, formatRemaining(remainingMs))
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

    /**
     * Two alarms:
     * 1) Minute/near-prayer refresh — keeps countdown accurate without Chronometer negatives.
     * 2) Exact prayer-flip — advances name as soon as Adhan time passes (Fajr → Sunrise, etc.).
     */
    fun scheduleAlarms(context: Context) {
        val next = PrayerWidgetStore.nextPrayer(context)
        val now = System.currentTimeMillis()
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        val refreshIn = when {
            next == null -> 15 * MINUTE_MS
            next.timeMs - now <= 5 * MINUTE_MS -> 30_000L
            else -> MINUTE_MS
        }
        setWake(context, am, now + refreshIn, tickPending(context), "refresh")

        if (next != null) {
            // Fire just after the prayer moment so nextPrayer() advances.
            val flipAt = (next.timeMs + 1_000L).coerceAtLeast(now + 2_000L)
            setWake(context, am, flipAt, flipPending(context), "flip:${next.name}")
        }
    }

    private fun setWake(
        context: Context,
        am: AlarmManager,
        triggerAt: Long,
        pi: PendingIntent,
        label: String,
    ) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                am.setAlarmClock(
                    AlarmManager.AlarmClockInfo(triggerAt, showAppPending(context)),
                    pi,
                )
                Log.i(TAG, "scheduled $label at $triggerAt")
                return
            }
        } catch (e: Exception) {
            Log.w(TAG, "setAlarmClock $label failed: ${e.message}")
        }
        try {
            when {
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.M ->
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                else ->
                    am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        } catch (_: SecurityException) {
            am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
        }
    }

    fun cancelAlarms(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.cancel(tickPending(context))
        am.cancel(flipPending(context))
    }

    /** @deprecated use [cancelAlarms] */
    fun cancelTick(context: Context) = cancelAlarms(context)

    /** @deprecated use [scheduleAlarms] */
    fun scheduleTick(context: Context) = scheduleAlarms(context)

    private fun formatRemaining(ms: Long): String {
        val totalSec = (ms / 1000L).coerceAtLeast(0L)
        val hours = totalSec / 3600
        val minutes = (totalSec % 3600) / 60
        val seconds = totalSec % 60
        return String.format(Locale.US, "%02d:%02d:%02d", hours, minutes, seconds)
    }

    private fun tickPending(context: Context): PendingIntent {
        val intent = Intent(context, PrayerWidgetProvider::class.java).setAction(ACTION_TICK)
        return PendingIntent.getBroadcast(context, REQUEST_TICK, intent, pendingFlags())
    }

    private fun flipPending(context: Context): PendingIntent {
        val intent = Intent(context, PrayerWidgetProvider::class.java).setAction(ACTION_TICK)
        return PendingIntent.getBroadcast(context, REQUEST_FLIP, intent, pendingFlags())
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
