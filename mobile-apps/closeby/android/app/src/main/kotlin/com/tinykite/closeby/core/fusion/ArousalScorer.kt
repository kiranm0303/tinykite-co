package com.tinykite.closeby.core.fusion

import kotlin.math.max

class ArousalScorer {
    // Weights
    private val wAudio = 0.55
    private val wMotion = 0.45

    fun score(pFuss: Float, pCry: Float, motionEnergy: Double): Double {
        val audioScore = max(pFuss.toDouble(), pCry.toDouble() * 1.5).coerceAtMost(1.0)
        val motionScore = (motionEnergy / 20.0).coerceAtMost(1.0) // Normalize motion (0..20 -> 0..1)
        
        return (wAudio * audioScore) + (wMotion * motionScore)
    }
}
