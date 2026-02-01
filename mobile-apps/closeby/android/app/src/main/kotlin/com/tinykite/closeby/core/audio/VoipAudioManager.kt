package com.tinykite.closeby.core.audio

import android.annotation.SuppressLint
import android.content.Context
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioRecord
import android.media.AudioTrack
import android.media.MediaRecorder
import android.media.audiofx.AcousticEchoCanceler
import android.media.audiofx.AutomaticGainControl
import android.media.audiofx.NoiseSuppressor
import org.concentus.OpusApplication
import org.concentus.OpusDecoder
import org.concentus.OpusEncoder
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.ConcurrentLinkedQueue
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.concurrent.thread

/**
 * VoipAudioManager - High-quality two-way audio for voice communication
 * Provides WhatsApp/Google Meet quality audio with:
 * - Opus codec compression (48kHz wideband)
 * - Acoustic Echo Cancellation (AEC)
 * - Noise Suppression (NS)
 * - Automatic Gain Control (AGC)
 * - Proper audio routing for VoIP
 */
class VoipAudioManager(private val context: Context) {

    // Audio configuration optimized for voice
    companion object {
        const val SAMPLE_RATE = 48000  // 48kHz for high quality
        const val CHANNELS = 1         // Mono for voice
        const val FRAME_SIZE = 960     // 20ms at 48kHz (optimal for Opus)
        const val BITRATE = 32000      // 32kbps (good quality for voice)
    }

    // Recording
    private var audioRecord: AudioRecord? = null
    private var recordingThread: Thread? = null
    private val isRecording = AtomicBoolean(false)

    // Playback
    private var audioTrack: AudioTrack? = null
    private var playbackThread: Thread? = null
    private val isPlaying = AtomicBoolean(false)
    private val playbackQueue = ConcurrentLinkedQueue<ShortArray>()

    // Audio effects (hardware-accelerated)
    private var acousticEchoCanceler: AcousticEchoCanceler? = null
    private var noiseSuppressor: NoiseSuppressor? = null
    private var automaticGainControl: AutomaticGainControl? = null

    // Opus codec
    private var opusEncoder: OpusEncoder? = null
    private var opusDecoder: OpusDecoder? = null

    // System audio manager
    private val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    // Callback for encoded audio data ready to send
    var onEncodedAudio: ((ByteArray) -> Unit)? = null

    @SuppressLint("MissingPermission")
    fun start() {
        if (isRecording.get() && isPlaying.get()) {
            println("VoipAudioManager: Already started")
            return
        }

        println("VoipAudioManager: Starting...")

        // Configure audio mode for VoIP communication
        configureAudioMode()

        // Initialize Opus codec
        initializeCodec()

        // Start recording
        startRecording()

        // Start playback
        startPlayback()

        println("VoipAudioManager: Started successfully")
    }

    fun stop() {
        println("VoipAudioManager: Stopping...")

        // Stop recording
        stopRecording()

        // Stop playback
        stopPlayback()

        // Release codec
        releaseCodec()

        // Restore audio mode
        restoreAudioMode()

        println("VoipAudioManager: Stopped")
    }

    /**
     * Feed received encoded audio data for playback
     */
    fun onReceivedAudio(encodedData: ByteArray) {
        try {
            val decoder = opusDecoder ?: return

            // Decode Opus to PCM
            val pcmData = ShortArray(FRAME_SIZE)
            val decodedSamples = decoder.decode(encodedData, 0, encodedData.size, pcmData, 0, FRAME_SIZE, false)

            if (decodedSamples > 0) {
                // Add to playback queue
                playbackQueue.offer(pcmData.copyOf(decodedSamples))
            }
        } catch (e: Exception) {
            println("VoipAudioManager: Decode error: ${e.message}")
            e.printStackTrace()
        }
    }

    private fun configureAudioMode() {
        // Set audio mode to MODE_IN_COMMUNICATION (VoIP mode)
        // This enables:
        // - Hardware echo cancellation
        // - Noise suppression
        // - Proper audio routing (earpiece/speaker)
        // - Lower latency
        audioManager.mode = AudioManager.MODE_IN_COMMUNICATION

        // Enable speakerphone by default for baby monitor use case
        // Parents need to hear the baby without holding phone to ear
        audioManager.isSpeakerphoneOn = true

        // Request audio focus for voice communication
        audioManager.requestAudioFocus(
            null,
            AudioManager.STREAM_VOICE_CALL,
            AudioManager.AUDIOFOCUS_GAIN
        )

        println("VoipAudioManager: Audio mode configured (MODE_IN_COMMUNICATION, speakerphone ON)")
    }

    private fun restoreAudioMode() {
        audioManager.mode = AudioManager.MODE_NORMAL
        audioManager.abandonAudioFocus(null)
        audioManager.isSpeakerphoneOn = false
    }

    private fun initializeCodec() {
        try {
            // Initialize Opus encoder
            // OpusApplication.VOIP optimizes for voice with lower latency
            opusEncoder = OpusEncoder(SAMPLE_RATE, CHANNELS, OpusApplication.OPUS_APPLICATION_VOIP)
            opusEncoder?.bitrate = BITRATE
            opusEncoder?.complexity = 10  // Maximum quality (0-10)
            opusEncoder?.signalType = OpusEncoder.OPUS_SIGNAL_VOICE
            opusEncoder?.useVBR = true   // Variable bitrate for better quality
            opusEncoder?.useDTX = true   // Discontinuous transmission (save bandwidth on silence)

            // Initialize Opus decoder
            opusDecoder = OpusDecoder(SAMPLE_RATE, CHANNELS)

            println("VoipAudioManager: Opus codec initialized (48kHz, ${BITRATE}bps)")
        } catch (e: Exception) {
            println("VoipAudioManager: Failed to initialize codec: ${e.message}")
            e.printStackTrace()
        }
    }

    private fun releaseCodec() {
        opusEncoder = null
        opusDecoder = null
    }

    @SuppressLint("MissingPermission")
    private fun startRecording() {
        if (isRecording.get()) return

        try {
            val bufferSize = AudioRecord.getMinBufferSize(
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT
            ) * 4  // Larger buffer for stability

            // Use VOICE_COMMUNICATION source for echo cancellation
            audioRecord = AudioRecord(
                MediaRecorder.AudioSource.VOICE_COMMUNICATION,  // Best for VoIP
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                bufferSize
            )

            val audioSessionId = audioRecord?.audioSessionId ?: return

            // Enable hardware audio effects if available
            enableAudioEffects(audioSessionId)

            audioRecord?.startRecording()
            isRecording.set(true)

            // Start recording thread
            recordingThread = thread(start = true, name = "VoIP-Recording") {
                val pcmBuffer = ShortArray(FRAME_SIZE)
                val encoder = opusEncoder ?: return@thread

                while (isRecording.get()) {
                    try {
                        val read = audioRecord?.read(pcmBuffer, 0, FRAME_SIZE) ?: 0

                        if (read == FRAME_SIZE) {
                            // Encode to Opus
                            val encodedBuffer = ByteArray(4000)  // Max Opus frame size
                            val encodedSize = encoder.encode(pcmBuffer, 0, FRAME_SIZE, encodedBuffer, 0, encodedBuffer.size)

                            if (encodedSize > 0) {
                                // Send encoded data
                                val trimmedData = encodedBuffer.copyOf(encodedSize)
                                onEncodedAudio?.invoke(trimmedData)
                            }
                        }
                    } catch (e: Exception) {
                        println("VoipAudioManager: Recording error: ${e.message}")
                    }
                }
            }

            println("VoipAudioManager: Recording started")
        } catch (e: Exception) {
            println("VoipAudioManager: Failed to start recording: ${e.message}")
            e.printStackTrace()
        }
    }

    private fun stopRecording() {
        isRecording.set(false)

        try {
            recordingThread?.join(2000)
        } catch (e: Exception) {
            e.printStackTrace()
        }

        disableAudioEffects()

        try {
            audioRecord?.stop()
            audioRecord?.release()
        } catch (e: Exception) {
            e.printStackTrace()
        }

        audioRecord = null
        recordingThread = null
    }

    private fun startPlayback() {
        if (isPlaying.get()) return

        try {
            val bufferSize = AudioTrack.getMinBufferSize(
                SAMPLE_RATE,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT
            ) * 4  // Larger buffer to prevent underruns

            audioTrack = AudioTrack(
                AudioManager.STREAM_VOICE_CALL,  // Use voice call stream for proper routing
                SAMPLE_RATE,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                bufferSize,
                AudioTrack.MODE_STREAM
            )

            audioTrack?.play()
            isPlaying.set(true)

            // Start playback thread
            playbackThread = thread(start = true, name = "VoIP-Playback") {
                val silenceBuffer = ShortArray(FRAME_SIZE)  // Pre-filled with zeros

                while (isPlaying.get()) {
                    try {
                        // Get audio from queue or play silence
                        val audioData = playbackQueue.poll() ?: silenceBuffer

                        // Write to audio track
                        audioTrack?.write(audioData, 0, audioData.size)

                        // Small sleep to prevent CPU spinning when queue is empty
                        if (playbackQueue.isEmpty()) {
                            Thread.sleep(5)
                        }
                    } catch (e: Exception) {
                        println("VoipAudioManager: Playback error: ${e.message}")
                    }
                }
            }

            println("VoipAudioManager: Playback started")
        } catch (e: Exception) {
            println("VoipAudioManager: Failed to start playback: ${e.message}")
            e.printStackTrace()
        }
    }

    private fun stopPlayback() {
        isPlaying.set(false)

        try {
            playbackThread?.join(2000)
        } catch (e: Exception) {
            e.printStackTrace()
        }

        try {
            audioTrack?.stop()
            audioTrack?.release()
        } catch (e: Exception) {
            e.printStackTrace()
        }

        audioTrack = null
        playbackThread = null
        playbackQueue.clear()
    }

    private fun enableAudioEffects(audioSessionId: Int) {
        try {
            // Enable Acoustic Echo Cancellation (AEC)
            if (AcousticEchoCanceler.isAvailable()) {
                acousticEchoCanceler = AcousticEchoCanceler.create(audioSessionId)
                acousticEchoCanceler?.enabled = true
                println("VoipAudioManager: AEC enabled")
            } else {
                println("VoipAudioManager: AEC not available on this device")
            }

            // Enable Noise Suppression (NS)
            if (NoiseSuppressor.isAvailable()) {
                noiseSuppressor = NoiseSuppressor.create(audioSessionId)
                noiseSuppressor?.enabled = true
                println("VoipAudioManager: NS enabled")
            } else {
                println("VoipAudioManager: NS not available on this device")
            }

            // Enable Automatic Gain Control (AGC)
            if (AutomaticGainControl.isAvailable()) {
                automaticGainControl = AutomaticGainControl.create(audioSessionId)
                automaticGainControl?.enabled = true
                println("VoipAudioManager: AGC enabled")
            } else {
                println("VoipAudioManager: AGC not available on this device")
            }
        } catch (e: Exception) {
            println("VoipAudioManager: Error enabling audio effects: ${e.message}")
            e.printStackTrace()
        }
    }

    private fun disableAudioEffects() {
        try {
            acousticEchoCanceler?.release()
            acousticEchoCanceler = null

            noiseSuppressor?.release()
            noiseSuppressor = null

            automaticGainControl?.release()
            automaticGainControl = null
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    /**
     * Toggle speaker phone
     */
    fun setSpeakerphone(enabled: Boolean) {
        audioManager.isSpeakerphoneOn = enabled
        println("VoipAudioManager: Speakerphone ${if (enabled) "enabled" else "disabled"}")
    }

    /**
     * Check if speaker phone is on
     */
    fun isSpeakerphoneOn(): Boolean = audioManager.isSpeakerphoneOn
}
