package com.qualityedify.qe_edu

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var speaker: WordSpeaker? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        speaker = WordSpeaker(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onStop() {
        // A long question shouldn't go on after the app is left.
        speaker?.stop()
        super.onStop()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        speaker?.close()
        speaker = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
