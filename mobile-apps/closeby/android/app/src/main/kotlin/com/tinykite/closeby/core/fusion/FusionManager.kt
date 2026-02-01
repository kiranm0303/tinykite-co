package com.tinykite.closeby.core.fusion

import com.tinykite.closeby.core.ml.AudioClassifier
import com.tinykite.closeby.core.models.MonitorConfig
import com.tinykite.closeby.core.monitor.MonitorController
import java.util.Timer
import java.util.TimerTask

class FusionManager {
    private val audioClassifier = AudioClassifier()
    private val scorer = ArousalScorer()
    private val stateMachine = StateMachine()
    private val alertEngine = AlertEngine()
    
    private var timer: Timer? = null
    
    // Inputs
    @Volatile private var latestRms: Float = 0.0f
    @Volatile private var latestMotion: Double = 0.0
    
    fun onAudioFeature(rms: Float) {
        latestRms = rms
    }
    
    fun onMotionValue(motion: Double) {
        latestMotion = motion
    }

    fun start(config: MonitorConfig) {
        timer?.cancel()
        timer = Timer()
        // Run Fusion loop at 2Hz (every 500ms)
        timer?.scheduleAtFixedRate(object : TimerTask() {
            override fun run() {
                tick()
            }
        }, 0, 500)
        
        println("FusionManager: Started")
    }

    private fun tick() {
        // 1. Inference
        val probs = audioClassifier.infer(latestRms)
        val pFuss = probs[2]
        val pCry = probs[3]
        
        // 2. Score
        val arousal = scorer.score(pFuss, pCry, latestMotion)
        
        // 3. State
        val state = stateMachine.update(arousal, pFuss, pCry)
        
        // 4. Alerts
        val alert = alertEngine.checkAlerts(state, pFuss, pCry)
        
        // 5. Emit Events
        emitState(state, arousal)
        if (alert != null) {
            emitAlert(alert)
        }
    }
    
    // State filtering
    private var lastEmittedState: MonitorState? = null
    private var lastEmittedTime: Long = 0
    private val KEEP_ALIVE_INTERVAL_MS = 5000L

    private fun emitState(state: MonitorState, arousal: Double) {
        val now = System.currentTimeMillis()
        val shouldEmit = (state != lastEmittedState) || 
                         (now - lastEmittedTime >= KEEP_ALIVE_INTERVAL_MS)

        if (shouldEmit) {
            val event = mapOf(
                "type" to "state",
                "timestamp" to java.time.Instant.now().toString(),
                "payload" to mapOf(
                    "status" to state.name,
                    "arousal" to arousal,
                    "motion" to latestMotion,
                    "audio_rms" to latestRms
                )
            )
            MonitorController.emitEvent(event)
            
            lastEmittedState = state
            lastEmittedTime = now
        }
    }
    
    private fun emitAlert(alert: String) {
        val event = mapOf(
            "type" to "alert",
            "timestamp" to java.time.Instant.now().toString(),
            "payload" to mapOf("message" to alert)
        )
        MonitorController.emitEvent(event)
    }

    fun stop() {
        timer?.cancel()
        timer = null
        println("FusionManager: Stopped")
    }
}

