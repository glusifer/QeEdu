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
 * Says words and reads questions with the phone's own voices. The other side is
 * lib/features/speech/data/word_speaker.dart; the outcomes are the names of
 * its SpeechOutcome. The speech service starts with the first text, not with
 * the app. Everything here runs on the main thread.
 */
class WordSpeaker(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private class Request(
        val id: String,
        val text: String,
        val locale: Locale,
        val result: MethodChannel.Result,
    ) {
        var usesNetwork = false
        var hasAccent = true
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

    fun stop() {
        finish("stopped")
        tts?.stop()
    }

    fun close() {
        channel.setMethodCallHandler(null)
        finish("stopped")
        shutDown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "speak" -> speak(call.argument("text")!!, call.argument("language")!!, result)
            "stop" -> {
                stop()
                result.success(null)
            }
            "openVoiceSettings" -> {
                openVoiceSettings()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun speak(text: String, language: String, result: MethodChannel.Result) {
        finish("stopped")
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        if (audio.getStreamVolume(AudioManager.STREAM_MUSIC) == 0) {
            tts?.stop()
            result.success("muted")
            return
        }
        request = Request("${++lastId}", text, Locale.forLanguageTag(language), result)
        if (isReady) say(offlineOnly = false) else start()
    }

    private fun start(engine: String? = null) {
        // It is starting already, and says the latest text when it's ready.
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
        val hasLanguage = tts.setLanguage(request.locale) >= TextToSpeech.LANG_AVAILABLE
        val voice = bestVoice(tts, request.locale, offlineOnly)
        if (voice != null) {
            tts.voice = voice
            request.hasAccent = hasAccent(voice, request.locale)
            request.usesNetwork = voice.isNetworkConnectionRequired
        } else if (!hasLanguage || offlineOnly) {
            finish("noVoice")
            return
        }
        val queued = tts.speak(request.text, TextToSpeech.QUEUE_FLUSH, null, request.id)
        if (queued != TextToSpeech.SUCCESS) {
            // The service has gone away. The next text starts it again.
            shutDown()
            finish("failed")
        }
    }

    /** The accent first, then one that needs no internet, then the phone's choice. */
    private fun bestVoice(tts: TextToSpeech, locale: Locale, offlineOnly: Boolean): Voice? {
        // Some phones throw here instead of returning nothing.
        val preferred = runCatching { tts.voice }.getOrNull()
        val all = runCatching { tts.voices }.getOrNull().orEmpty()
        return all
            .filter { voice ->
                iso3(voice.locale) == iso3(locale) &&
                    TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED !in voice.features.orEmpty() &&
                    !(offlineOnly && voice.isNetworkConnectionRequired)
            }
            .maxWithOrNull(
                compareBy(
                    { hasAccent(it, locale) },
                    { !it.isNetworkConnectionRequired },
                    { it.name == preferred?.name },
                    { it.quality },
                    { it.name },
                )
            )
    }

    private fun iso3(locale: Locale) = runCatching { locale.isO3Language }.getOrNull()

    /** Whether [voice] is from the country asked for. Samsung writes GBR for GB. */
    private fun hasAccent(voice: Voice, wanted: Locale) =
        wanted.country.isEmpty() ||
            voice.locale.country in setOf(wanted.country, wanted.isO3Country)

    private val progress = object : UtteranceProgressListener() {
        override fun onStart(id: String?) = Unit

        override fun onDone(id: String?) = onEnd(id) {
            finish(if (it.hasAccent) "done" else "otherAccent")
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

        /** Called on a thread of the service; skips texts that were cut off. */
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
