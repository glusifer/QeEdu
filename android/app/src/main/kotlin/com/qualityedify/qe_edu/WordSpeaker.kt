package com.qualityedify.qe_edu

import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioManager
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.speech.tts.Voice
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/**
 * Says English words with the phone's own voices. The other side is
 * lib/features/speech/data/word_speaker.dart; the outcomes are the names of
 * its SpeechOutcome. The speech service starts with the first word, not with
 * the app. Everything here runs on the main thread.
 */
class WordSpeaker(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private class Request(val id: String, val word: String, val result: MethodChannel.Result) {
        var usesNetwork = false
        var isBritish = true
    }

    private val main = Handler(Looper.getMainLooper())
    private val channel = MethodChannel(messenger, "qe_edu/speech")
    private var tts: TextToSpeech? = null
    private var isReady = false
    private var request: Request? = null
    private var lastId = 0
    private val triedEngines = mutableSetOf<String>()

    init {
        channel.setMethodCallHandler(this)
    }

    fun close() {
        channel.setMethodCallHandler(null)
        finish("stopped")
        shutDown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "speak" -> speak(call.arguments as String, result)
            "stop" -> {
                finish("stopped")
                tts?.stop()
                result.success(null)
            }
            "openVoiceSettings" -> {
                openVoiceSettings()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun speak(word: String, result: MethodChannel.Result) {
        finish("stopped")
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        if (audio.getStreamVolume(AudioManager.STREAM_MUSIC) == 0) {
            tts?.stop()
            result.success("muted")
            return
        }
        request = Request("${++lastId}", word, result)
        if (isReady) say(offlineOnly = false) else start()
    }

    private fun start(engine: String? = null) {
        // It is starting already, and says the latest word when it's ready.
        if (tts != null) return
        // Posted: without a speech service this is called before the
        // constructor returns.
        tts = TextToSpeech(context, { status -> main.post { onStarted(status) } }, engine)
    }

    private fun onStarted(status: Int) {
        val tts = tts ?: return
        if (status != TextToSpeech.SUCCESS) {
            // Without a chosen engine Android takes only one that came with
            // the phone, so one that the user installed is named here.
            val next = tts.engines.map { it.name }.firstOrNull(triedEngines::add)
            shutDown()
            if (next != null) {
                start(next)
            } else {
                triedEngines.clear()
                finish("noVoice")
            }
            return
        }
        triedEngines.clear()
        isReady = true
        tts.setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                .build()
        )
        tts.setOnUtteranceProgressListener(progress)
        say(offlineOnly = false)
    }

    private fun say(offlineOnly: Boolean) {
        val tts = tts ?: return
        val request = request ?: return
        val hasEnglish = tts.setLanguage(Locale.UK) >= TextToSpeech.LANG_AVAILABLE
        val voice = bestVoice(tts, offlineOnly)
        if (voice != null) {
            tts.voice = voice
            request.isBritish = isBritish(voice)
            request.usesNetwork = voice.isNetworkConnectionRequired
        } else if (!hasEnglish || offlineOnly) {
            finish("noVoice")
            return
        }
        val queued = tts.speak(request.word, TextToSpeech.QUEUE_FLUSH, null, request.id)
        if (queued != TextToSpeech.SUCCESS) {
            // The service has gone away. The next word starts it again.
            shutDown()
            finish("failed")
        }
    }

    /** British first, then one that needs no internet, then the phone's choice. */
    private fun bestVoice(tts: TextToSpeech, offlineOnly: Boolean): Voice? {
        // Some phones throw here instead of returning nothing.
        val preferred = runCatching { tts.voice }.getOrNull()
        val all = runCatching { tts.voices }.getOrNull().orEmpty()
        return all
            .filter { voice ->
                iso3(voice.locale) == "eng" &&
                    TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED !in voice.features.orEmpty() &&
                    !(offlineOnly && voice.isNetworkConnectionRequired)
            }
            .maxWithOrNull(
                compareBy(
                    { isBritish(it) },
                    { !it.isNetworkConnectionRequired },
                    { it.name == preferred?.name },
                    { it.quality },
                    { it.name },
                )
            )
    }

    private fun iso3(locale: Locale) = runCatching { locale.isO3Language }.getOrNull()

    /** Samsung writes the country as GBR. */
    private fun isBritish(voice: Voice) = voice.locale.country in setOf("GB", "GBR")

    private val progress = object : UtteranceProgressListener() {
        override fun onStart(id: String?) = Unit

        override fun onDone(id: String?) = onEnd(id) {
            finish(if (it.isBritish) "done" else "otherAccent")
        }

        override fun onStop(id: String?, interrupted: Boolean) = onEnd(id) { finish("stopped") }

        @Deprecated("Android calls the one with the code")
        override fun onError(id: String?) = onError(id, TextToSpeech.ERROR)

        override fun onError(id: String?, code: Int) = onEnd(id) {
            when {
                it.usesNetwork -> say(offlineOnly = true)
                code == TextToSpeech.ERROR_NOT_INSTALLED_YET -> finish("noVoice")
                else -> finish("failed")
            }
        }

        /** Called on a thread of the service; skips words that were cut off. */
        private fun onEnd(id: String?, action: (Request) -> Unit) {
            main.post { request?.takeIf { it.id == id }?.let(action) }
        }
    }

    private fun finish(outcome: String) {
        val ended = request ?: return
        request = null
        ended.result.success(outcome)
    }

    private fun shutDown() {
        tts?.shutdown()
        tts = null
        isReady = false
    }

    private fun openVoiceSettings() {
        val pages = listOf("com.android.settings.TTS_SETTINGS", Settings.ACTION_SETTINGS)
        // The first page that this phone has.
        pages.firstOrNull { page ->
            runCatching {
                context.startActivity(Intent(page).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            }.isSuccess
        }
    }
}
