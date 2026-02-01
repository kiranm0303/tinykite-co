package com.tinykite.closeby.core.audio

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import java.util.concurrent.ConcurrentLinkedQueue

class AudioPlayer {
    private var audioTrack: AudioTrack? = null
    private var isPlaying = false
    private val bufferQueue = ConcurrentLinkedQueue<ByteArray>()
    private var playThread: Thread? = null

    fun start() {
        if (isPlaying) return

        val sampleRate = 16000
        val encoding = AudioFormat.ENCODING_PCM_16BIT
        val channelMask = AudioFormat.CHANNEL_OUT_MONO
        val minBufferSize = AudioTrack.getMinBufferSize(sampleRate, channelMask, encoding)

        audioTrack = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build()
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(encoding)
                    .setSampleRate(sampleRate)
                    .setChannelMask(channelMask)
                    .build()
            )
            .setBufferSizeInBytes(minBufferSize * 2)
            .setTransferMode(AudioTrack.MODE_STREAM)
            .build()

        audioTrack?.play()
        isPlaying = true

        playThread = Thread {
            try {
                while (isPlaying) {
                    val data = bufferQueue.poll()
                    if (data != null) {
                        audioTrack?.write(data, 0, data.size)
                    } else {
                        // Avoid busy wait if queue is empty
                        Thread.sleep(10)
                    }
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
        playThread?.start()
        println("AudioPlayer: Started")
    }

    fun play(pcmData: ByteArray) {
        if (!isPlaying) return
        bufferQueue.offer(pcmData)
        // Check queue size to prevent lag buildup (drop old frames if too far behind)
        if (bufferQueue.size > 20) {
            println("AudioPlayer: Dropping frames (Lag)")
            bufferQueue.poll() // Drop oldest
        }
    }

    fun stop() {
        isPlaying = false
        try {
            playThread?.join(1000)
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
        bufferQueue.clear()
        println("AudioPlayer: Stopped")
    }
}
