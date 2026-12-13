package com.example.sukoon

import android.content.Context
import android.util.Log
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.concurrent.TimeUnit

/**
 * Safety net when OEM battery managers drop our alarms: periodically re-renders
 * widgets, tops up the prayer schedule, and re-arms widget + mute alarms.
 */
class PrayerKeepAliveWorker(
    context: Context,
    params: WorkerParameters,
) : Worker(context, params) {
    override fun doWork(): Result {
        return try {
            PrayerWidgetUpdater.updateAll(applicationContext)
            Result.success()
        } catch (e: Exception) {
            Log.e(TAG, "keep-alive failed: ${e.message}", e)
            Result.retry()
        }
    }

    companion object {
        private const val TAG = "SukoonKeepAlive"
        private const val WORK_NAME = "sukoon_keep_alive"

        fun ensureScheduled(context: Context) {
            try {
                val request = PeriodicWorkRequestBuilder<PrayerKeepAliveWorker>(
                    1,
                    TimeUnit.HOURS,
                ).build()
                WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                    WORK_NAME,
                    ExistingPeriodicWorkPolicy.KEEP,
                    request,
                )
            } catch (e: Exception) {
                Log.e(TAG, "enqueue failed: ${e.message}", e)
            }
        }
    }
}
