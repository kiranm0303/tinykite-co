package com.tinykite.closeby.core.audio

import android.annotation.SuppressLint
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import com.tinykite.closeby.core.models.MonitorConfig
import com.tinykite.closeby.core.monitor.MonitorController
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.concurrent.thread

class AudioManager {
    private var audioRecord: AudioRecord? = null
    private var isRecording = AtomicBoolean(false)
    private var featureExtractor: AudioFeatureExtractor? = null
    private var recordingThread: Thread? = null

    @SuppressLint("MissingPermission")
    fun start(config: MonitorConfig) {
        if (!config.enableAudio) return
        if (isRecording.get()) return

        val sampleRate = 16000
        val bufferSize = AudioRecord.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        ) * 2

        audioRecord = AudioRecord(
            MediaRecorder.AudioSource.MIC,
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
            bufferSize
        )

        featureExtractor = AudioFeatureExtractor { rms, _ ->
            // Forward to Fusion
            MonitorController.onAudioSample(rms)
            
            // Emit telemetry for debugging (thottled?)
            // Emit telemetry for debugging (thottled?)
            // if (rms > 0.05) { 
            //     val event = mapOf(
            //         "type" to "telemetry",
            //         "timestamp" to java.time.Instant.now().toString(),
            //         "payload" to mapOf("rms" to rms, "source" to "audio")
            //     )
            //     MonitorController.emitEvent(event)
            // }
        }

        audioRecord?.startRecording()
        isRecording.set(true)

        recordingThread = thread(start = true) {
            val buffer = ShortArray(1024) // Chunk size
            while (isRecording.get()) {
                val read = audioRecord?.read(buffer, 0, buffer.size) ?: 0
                if (read > 0) {
                    featureExtractor?.process(buffer, read)
                }
            }
        }
        
        println("AudioManager: Started")
    }

    fun stop() {
        isRecording.set(false)
        try {
            recordingThread?.join(1000)
        } catch (e: Exception) {
            e.printStackTrace()
        }
        
        try {
            audioRecord?.stop()
            audioRecord?.release()
        } catch (e: Exception) {
            e.printStackTrace()
        }
        
        audioRecord = null
        println("AudioManager: Stopped")
    }
}

