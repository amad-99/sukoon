package com.example.sukoon

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "sukoon/mute_native"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scheduleMuteWindows" -> {
                        @Suppress("UNCHECKED_CAST")
                        val windows =
                            call.arguments as? List<Map<String, Any>> ?: emptyList()
                        MuteScheduler.schedule(applicationContext, windows)
                        result.success(null)
                    }
                    "cancelMuteWindows" -> {
                        MuteScheduler.cancelAll(applicationContext)
                        result.success(null)
                    }
                    "applyMuteNow" -> {
                        val mode = call.argument<String>("mode") ?: "silent"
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
                        result.success(ok)
                    }
                    "restoreMuteNow" -> {
                        val audio =
                            getSystemService(Context.AUDIO_SERVICE) as AudioManager
                        val nm =
                            getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                        val prefs =
                            getSharedPreferences(MuteAlarmReceiver.PREFS, MODE_PRIVATE)
                        MuteAlarmReceiver.restore(audio, nm, prefs)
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
                    else -> result.notImplemented()
                }
            }
    }
}
