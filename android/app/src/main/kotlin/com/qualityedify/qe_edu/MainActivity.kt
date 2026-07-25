package com.qualityedify.qe_edu

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import androidx.glance.appwidget.updateAll
import com.qualityedify.qe_edu.widget.QeGlanceWidget
import com.qualityedify.qe_edu.widget.QeWidgetRefreshWorker

/**
 * Main Flutter activity for qeEdu.
 *
 * F9-12 additions:
 *  1. [configureFlutterEngine] registers a MethodChannel `com.qualityedify.qe_edu/widget`
 *     so the Dart layer ([AndroidWidgetUpdater]) can trigger an immediate widget refresh
 *     after a session ends — without waiting for the 30-min WorkManager tick.
 *  2. Schedules the periodic [QeWidgetRefreshWorker] via WorkManager on every launch.
 */
class MainActivity : FlutterActivity() {

    // Coroutine scope tied to the process lifetime — widget updates are
    // background IO and must not block the UI thread.
    private val ioScope = CoroutineScope(Dispatchers.IO)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // F9-12: Dart → Kotlin widget-refresh bridge
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.qualityedify.qe_edu/widget",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "refreshWidget" -> {
                    ioScope.launch {
                        try {
                            QeGlanceWidget().updateAll(this@MainActivity)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("WIDGET_ERROR", e.message, null)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }

        // F9-12: Enqueue periodic background refresh (30-min cadence).
        QeWidgetRefreshWorker.schedule(this)
    }
}
