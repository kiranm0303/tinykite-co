package com.tinykite.closeby.core.ml

class AudioClassifier {
    // Returns [p_silence, p_noise, p_fuss, p_cry]
    fun infer(rms: Float): FloatArray {
        // Placeholder logic based on RMS thresholds
        val pCry = if (rms > 0.1) (rms * 5).coerceAtMost(1.0f) else 0.0f
        val pFuss = if (rms > 0.02 && rms <= 0.1) (rms * 10).coerceAtMost(0.8f) else 0.0f
        val pSilence = if (rms <= 0.01) 1.0f else 0.0f
        
        return floatArrayOf(pSilence, 0.0f, pFuss, pCry)
    }
}
