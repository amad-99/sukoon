package com.example.sukoon

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "sukoon/mute_native"
    private val widgetChannelName = "sukoon/widget_native"
    private val screenChannelName = "sukoon/screen"

    override fun onStart() {
        super.onStart()
        AppVisibility.inForeground = true
        // Drop any leftover always-on guard notification from older builds.
        PrayerGuardService.stop(applicationContext)
        PrayerGuardService.cancelNotifications(applicationContext)
    }

    override fun onStop() {
        AppVisibility.inForeground = false
        // Keep widgets and mute armed after the user leaves the app.
        PrayerGuardService.sync(applicationContext)
        super.onStop()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, screenChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setKeepScreenOn" -> {
                        val on = call.argument<Boolean>("on") ?: false
                        if (on) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updatePrayerWidget" -> {
                        @Suppress("UNCHECKED_CAST")
                        val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                        PrayerWidgetStore.save(applicationContext, args)
                        PrayerWidgetUpdater.updateAll(applicationContext)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scheduleMuteWindows" -> {
                        val args = call.arguments as? Map<*, *>
                        @Suppress("UNCHECKED_CAST")
                        val windows =
                            args?.get("windows") as? List<Map<String, Any>> ?: emptyList()
                        val config = args?.get("config") as? Map<*, *>
                        if (config != null) {
                            MutePlanner.saveConfig(applicationContext, config)
                        }
                        val planned = config != null &&
                            MutePlanner.rearm(applicationContext, force = true, fallback = windows)
                        if (!planned) {
                            MuteScheduler.schedule(applicationContext, windows)
                        }
                        PrayerGuardService.sync(applicationContext)
                        result.success(null)
                    }
                    "cancelMuteWindows" -> {
                        MutePlanner.disable(applicationContext)
                        MuteScheduler.cancelAll(applicationContext)
                        PrayerGuardService.sync(applicationContext)
                        result.success(null)
                    }
                    "applyMuteNow" -> {
                        val mode = call.argument<String>("mode") ?: "silent"
                        val endMs = call.argument<Number>("endMs")?.toLong()
                            ?: (System.currentTimeMillis() + 15_000L)
                        val audio =
                            getSystemService(Context.AUDIO_SERVICE) as AudioManager
                        val nm =
                            getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                        val prefs =
                            getSharedPreferences(MuteAlarmReceiver.PREFS, MODE_PRIVATE)
                        if (!prefs.getBoolean(MuteAlarmReceiver.KEY_MUTED, false)) {
                            prefs.edit()
                                .putInt(MuteAlarmReceiver.KEY_PREV_RINGER, audio.ringerMode)
                                .putInt(
                                    MuteAlarmReceiver.KEY_PREV_FILTER,
                                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                                        nm.currentInterruptionFilter
                                    } else {
                                        NotificationManager.INTERRUPTION_FILTER_ALL
                                    },
                                )
                                .apply()
                        }
                        val ok = MuteAlarmReceiver.applyMute(audio, nm, mode)
                        prefs.edit().putBoolean(MuteAlarmReceiver.KEY_MUTED, ok).apply()
                        // Keep mute alive the same way background alarms do.
                        MuteKeeperService.start(applicationContext, mode, endMs)
                        result.success(ok)
                    }
                    "restoreMuteNow" -> {
                        MuteKeeperService.stop(applicationContext)
                        val prefs =
                            getSharedPreferences(MuteAlarmReceiver.PREFS, MODE_PRIVATE)
                        if (prefs.getBoolean(MuteAlarmReceiver.KEY_MUTED, false)) {
                            val audio =
                                getSystemService(Context.AUDIO_SERVICE) as AudioManager
                            val nm =
                                getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                            MuteAlarmReceiver.restore(audio, nm, prefs)
                        }
                        result.success(true)
                    }
                    "isNotificationPolicyAccessGranted" -> {
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
                            result.success(true)
                            return@setMethodCallHandler
                        }
                        val nm =
                            getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                        result.success(nm.isNotificationPolicyAccessGranted)
                    }
                    "openNotificationPolicySettings" -> {
                        val intent =
                            Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(null)
                    }
                    "canScheduleExactAlarms" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            val am =
                                getSystemService(Context.ALARM_SERVICE) as android.app.AlarmManager
                            result.success(am.canScheduleExactAlarms())
                        } else {
                            result.success(true)
                        }
                    }
                    "openExactAlarmSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            val intent =
                                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM)
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                        }
                        result.success(null)
                    }
                    "isIgnoringBatteryOptimizations" -> {
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
                            result.success(true)
                            return@setMethodCallHandler
                        }
                        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                        result.success(pm.isIgnoringBatteryOptimizations(packageName))
                    }
                    "requestIgnoreBatteryOptimizations" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val intent = Intent(
                                Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                                Uri.parse("package:$packageName"),
                            )
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                        }
                        result.success(null)
                    }
                    "openBatteryOptimizationSettings" -> {
                        val intent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
