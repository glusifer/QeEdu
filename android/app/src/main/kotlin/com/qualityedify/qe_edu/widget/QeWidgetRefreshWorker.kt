package com.qualityedify.qe_edu.widget

import android.content.Context
import androidx.glance.appwidget.updateAll
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.util.concurrent.TimeUnit

/**
 * F9-12 — WorkManager periodic worker that triggers [QeGlanceWidget] refresh.
 *
 * Runs every 30 minutes (15-min flex window) to keep widget data fresh when
 * the main app is not in the foreground.  The app also triggers an immediate
 * refresh via MethodChannel at session-end ([MainActivity]).
 */
class QeWidgetRefreshWorker(
    appContext: Context,
    params: WorkerParameters,
) : CoroutineWorker(appContext, params) {

    override suspend fun doWork(): Result = withContext(Dispatchers.IO) {
        try {
            QeGlanceWidget().updateAll(applicationContext)
            Result.success()
        } catch (e: Exception) {
            // Non-fatal; widget self-heals on next cycle.
            Result.retry()
        }
    }

    companion object {
        private const val WORK_NAME = "qe_widget_refresh"

        /** Enqueue (or update) the unique periodic refresh job. */
        fun schedule(context: Context) {
            val request = PeriodicWorkRequestBuilder<QeWidgetRefreshWorker>(
                30, TimeUnit.MINUTES,
                15, TimeUnit.MINUTES, // flex window
            ).build()

            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                WORK_NAME,
                ExistingPeriodicWorkPolicy.UPDATE,
                request,
            )
        }
    }
}
