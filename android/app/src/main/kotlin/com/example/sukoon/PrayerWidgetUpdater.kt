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
    /** Safety refresh so a missed prayer-flip alarm never leaves minus/blank forever. */
    private const val SAFETY_INTERVAL_MS = 10 * 60 * 1000L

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
            views.setTextViewText(R.id.widget_remaining, "00:00:00")
        } else {
            val remainingMs = (next.timeMs - System.currentTimeMillis()).coerceAtLeast(0L)
            views.setTextViewText(R.id.widget_prayer_name, next.name)
            views.setTextViewText(R.id.widget_prayer_clock, formatClock(next.timeMs))
            views.setTextViewText(
                R.id.widget_remaining_label,
                PrayerWidgetStore.remainingLabel(context),
            )
            if (remainingMs <= 0L) {
                // Never start a chronometer that will count into negatives.
                stopCountdown(views)
                views.setTextViewText(R.id.widget_remaining, "00:00:00")
            } else {
                startCountdown(views, remainingMs)
            }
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
            val base = SystemClock.elapsedRealtime() + remainingMs.coerceAtLeast(0L)
            views.setChronometerCountDown(R.id.widget_remaining, true)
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
     * Next wake = sooner of (prayer flip, 10-minute safety).
     * AlarmClock survives Doze on OEM phones where exact alarms are deferred.
     */
    fun scheduleTick(context: Context) {
        val next = PrayerWidgetStore.nextPrayer(context)
        val now = System.currentTimeMillis()
        val prayerFlip = next?.let { (it.timeMs + 750L).coerceAtLeast(now + 1_000L) }
        val safety = now + SAFETY_INTERVAL_MS
        val triggerAt = listOfNotNull(prayerFlip, safety).minOrNull() ?: safety

        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pi = tickPending(context)

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                am.setAlarmClock(
                    AlarmManager.AlarmClockInfo(triggerAt, showAppPending(context)),
                    pi,
                )
                Log.i(TAG, "scheduled widget wake at $triggerAt (prayer=${next?.name})")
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
        } catch (_: SecurityException) {
            am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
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
