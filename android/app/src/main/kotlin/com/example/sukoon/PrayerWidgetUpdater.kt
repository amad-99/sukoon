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
    private const val REQUEST_FLIP = 7103
    private const val REQUEST_MIDNIGHT = 7104
    private const val REQUEST_SHOW = 7102
    private const val REQUEST_HEARTBEAT = 7105
    private const val REQUEST_FLIP_BASE = 7200
    private const val FLIP_COUNT = 12
    private const val MINUTE_MS = 60_000L
    const val ACTION_HEARTBEAT = "com.example.sukoon.GUARD_HEARTBEAT"

    fun updateAll(context: Context) {
        // Top up from lat/lng on-device so widgets outlive the Flutter-pushed horizon.
        PrayerScheduleExtender.ensureFresh(context)
        refreshViews(context)
        // Keep flip/midnight alarms as long as *any* Sukoon widget is on the home screen.
        if (anyWidgetPresent(context)) {
            scheduleAlarms(context)
        } else {
            cancelAlarms(context)
        }
        // Any wake-up is a chance to repair mute alarms an OEM may have dropped.
        MutePlanner.catchUp(context)
        MutePlanner.rearm(context)
        PrayerGuardService.stop(context)
        PrayerGuardService.cancelNotifications(context)
        scheduleHeartbeat(context)
    }

    /**
     * Unlock / screen-on: redraw widgets and apply mute if a window is active.
     * Avoid re-arming every AlarmClock on each unlock — that burns battery.
     */
    fun onUserPresent(context: Context) {
        PrayerScheduleExtender.ensureFresh(context)
        if (anyWidgetPresent(context)) {
            refreshViews(context)
        }
        MutePlanner.catchUp(context)
        MutePlanner.rearm(context)
        PrayerGuardService.cancelNotifications(context)
        scheduleHeartbeat(context)
    }

    /** Redraw widgets only — used by the guard tick so we don't restart ourselves. */
    fun refreshViews(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, PrayerWidgetProvider::class.java),
        )
        for (id in ids) {
            updateAppWidget(context, manager, id)
        }
        DailyPrayerWidgetUpdater.updateAll(context)
    }

    fun anyWidgetPresent(context: Context): Boolean {
        val manager = AppWidgetManager.getInstance(context)
        val nextIds = manager.getAppWidgetIds(
            ComponentName(context, PrayerWidgetProvider::class.java),
        )
        if (nextIds.isNotEmpty()) return true
        val dailyIds = manager.getAppWidgetIds(
            ComponentName(context, DailyPrayerWidgetProvider::class.java),
        )
        return dailyIds.isNotEmpty()
    }

    fun updateAppWidget(
        context: Context,
        manager: AppWidgetManager,
        appWidgetId: Int,
    ) {
        try {
            val views = RemoteViews(context.packageName, R.layout.widget_prayer)
            val next = PrayerWidgetStore.nextPrayer(context)
            val city = PrayerWidgetStore.city(context)
            val rtl = PrayerWidgetStore.isRtl(context)

            applyLayoutDirection(views, R.id.widget_root, rtl)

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
                // Stop countdown.
                views.setChronometer(
                    R.id.widget_remaining,
                    SystemClock.elapsedRealtime(),
                    null,
                    false,
                )
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    views.setChronometerCountDown(R.id.widget_remaining, false)
                }
                views.setTextViewText(R.id.widget_remaining, "00:00:00")
            } else {
                val remainingMs =
                    (next.timeMs - System.currentTimeMillis()).coerceAtLeast(0L)
                views.setTextViewText(R.id.widget_prayer_name, next.name)
                views.setTextViewText(R.id.widget_prayer_clock, formatClock(next.timeMs))
                views.setTextViewText(
                    R.id.widget_remaining_label,
                    PrayerWidgetStore.remainingLabel(context),
                )
                // Never start a countdown at 0 — Chronometer would keep going negative
                // if the next refresh is delayed by the launcher / OEM.
                if (remainingMs <= 0L) {
                    views.setChronometer(
                        R.id.widget_remaining,
                        SystemClock.elapsedRealtime(),
                        null,
                        false,
                    )
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                        views.setChronometerCountDown(R.id.widget_remaining, false)
                    }
                    views.setTextViewText(R.id.widget_remaining, "00:00:00")
                } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    // Live seconds without per-second widget pushes (those break many launchers).
                    // Chronometer base MUST be elapsedRealtime, not wall-clock epoch ms.
                    val base = SystemClock.elapsedRealtime() + remainingMs
                    views.setChronometerCountDown(R.id.widget_remaining, true)
                    views.setChronometer(R.id.widget_remaining, base, null, true)
                } else {
                    views.setTextViewText(
                        R.id.widget_remaining,
                        formatRemaining(remainingMs),
                    )
                }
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
        } catch (e: Exception) {
            Log.e(TAG, "updateAppWidget failed: ${e.message}", e)
        }
    }

    /**
     * Keep widgets alive without the app:
     * - flip at next Adhan (advance name / countdown)
     * - refresh at local midnight (new day's row on daily widget)
     * - light periodic refresh (Doze-safe, not every second)
     */
    fun scheduleAlarms(context: Context) {
        val next = PrayerWidgetStore.nextPrayer(context)
        val now = System.currentTimeMillis()
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        val refreshIn = when {
            next == null -> 30 * MINUTE_MS
            next.timeMs - now <= 5 * MINUTE_MS -> 60_000L
            else -> 30 * MINUTE_MS
        }
        // Countdown seconds are drawn by the launcher Chronometer. A quiet exact
        // refresh is enough here; AlarmClock is reserved for prayer flips.
        setQuietExact(am, now + refreshIn, tickPending(context), "refresh")

        // Arm the next several prayer flips so one dropped alarm cannot stall
        // the widget for days.
        val upcoming = PrayerWidgetStore.entries(context)
            .filter { it.ms > now }
            .take(FLIP_COUNT)
        for (i in 0 until FLIP_COUNT) {
            val pi = flipPendingAt(context, i)
            am.cancel(pi)
            if (i < upcoming.size) {
                val flipAt = (upcoming[i].ms + 1_000L).coerceAtLeast(now + 2_000L)
                setWake(context, am, flipAt, pi, "flip:${upcoming[i].name}")
            }
        }

        // Always roll the daily list / next prayer when the calendar day changes.
        setWake(context, am, nextMidnightMs(now), midnightPending(context), "midnight")
        scheduleHeartbeat(context)
    }

    fun scheduleHeartbeat(context: Context) {
        if (!PrayerGuardService.shouldRun(context)) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            am.cancel(heartbeatPending(context))
            return
        }
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        // Quiet exact: keeps the status bar free of a permanent alarm-clock icon.
        // Prayer flips and mute windows still use AlarmClock.
        setQuietExact(
            am,
            System.currentTimeMillis() + 15 * MINUTE_MS,
            heartbeatPending(context),
            "heartbeat",
        )
    }

    private fun nextMidnightMs(nowMs: Long): Long {
        val cal = Calendar.getInstance().apply {
            timeInMillis = nowMs
            add(Calendar.DAY_OF_YEAR, 1)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 5)
            set(Calendar.MILLISECOND, 0)
        }
        return cal.timeInMillis
    }

    private fun setQuietExact(
        am: AlarmManager,
        triggerAt: Long,
        pi: PendingIntent,
        label: String,
    ) {
        try {
            when {
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.M ->
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                else ->
                    am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
            Log.d(TAG, "scheduled quiet $label at $triggerAt")
        } catch (_: SecurityException) {
            am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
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
        setQuietExact(am, triggerAt, pi, label)
    }

    fun cancelAlarms(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.cancel(tickPending(context))
        am.cancel(flipPending(context))
        for (i in 0 until FLIP_COUNT) {
            am.cancel(flipPendingAt(context, i))
        }
        am.cancel(midnightPending(context))
        if (!MutePlanner.isEnabled(context)) {
            am.cancel(heartbeatPending(context))
        }
    }

    fun cancelTick(context: Context) = cancelAlarms(context)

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

    private fun flipPendingAt(context: Context, index: Int): PendingIntent {
        val intent = Intent(context, PrayerWidgetProvider::class.java).setAction(ACTION_TICK)
        return PendingIntent.getBroadcast(
            context,
            REQUEST_FLIP_BASE + index,
            intent,
            pendingFlags(),
        )
    }

    private fun heartbeatPending(context: Context): PendingIntent {
        val intent = Intent(context, PrayerGuardReceiver::class.java).setAction(ACTION_HEARTBEAT)
        return PendingIntent.getBroadcast(context, REQUEST_HEARTBEAT, intent, pendingFlags())
    }

    private fun midnightPending(context: Context): PendingIntent {
        val intent = Intent(context, PrayerWidgetProvider::class.java).setAction(ACTION_TICK)
        return PendingIntent.getBroadcast(context, REQUEST_MIDNIGHT, intent, pendingFlags())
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

    /** Match app language direction (LTR English / RTL Kurdish & Arabic). */
    internal fun applyLayoutDirection(views: RemoteViews, rootId: Int, rtl: Boolean) {
        val direction =
            if (rtl) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR
        try {
            views.setInt(rootId, "setLayoutDirection", direction)
        } catch (e: Exception) {
            Log.w(TAG, "layoutDirection not applied: ${e.message}")
        }
    }
}
