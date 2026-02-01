package com.tinykite.closeby.core.audio

import kotlin.math.sqrt
import kotlin.math.log10

class AudioFeatureExtractor(private val onFeature: (Float, Float) -> Unit) {
    // 16kHz sample rate, 1s window = 16000 samples
    private val windowSize = 16000
    private val hopSize = 8000 // 0.5s
    
    private val buffer = ShortArray(windowSize + hopSize)
    private var bufferSize = 0
    
    fun process(samples: ShortArray, readCount: Int) {
        // Append to buffer
        // Note: This is a simple ring buffer or sliding window implementation needed
        // For simplicity: just accumulate until window size, calculate, shift
        
        // Very simple implementation:
        // Calculate RMS of the incoming chunk immediately for "fast" reaction
        // (Real log-mel requires accumulating a full window)
        
        var sum = 0.0
        for (i in 0 until readCount) {
            val sample = samples[i] / 32768.0f // Normalize -1..1
            sum += sample * sample
        }
        val rms = sqrt(sum / readCount).toFloat()
        
        // Emit RMS immediately for now (Flux)
        // Spectrogram would go here
        val logMelDummy = 0.0f // Placeholder
        
        onFeature(rms, logMelDummy)
    }
}
