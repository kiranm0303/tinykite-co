package com.tinykite.closeby.core.fusion

enum class MonitorState {
    ASLEEP,
    STIRRING,
    AWAKE,
    FUSSING,
    CRYING
}

class StateMachine {
    private var currentState = MonitorState.ASLEEP
    private var timeInState = 0L
    private var lastUpdate = System.currentTimeMillis()

    fun update(arousal: Double, pFuss: Float, pCry: Float): MonitorState {
        val now = System.currentTimeMillis()
        val dt = now - lastUpdate
        lastUpdate = now
        timeInState += dt

        // Hysteresis Rules
        val newState = when (currentState) {
            MonitorState.ASLEEP -> {
                if (pCry > 0.7) MonitorState.CRYING
                else if (pFuss > 0.6) MonitorState.FUSSING
                else if (arousal > 0.45) MonitorState.AWAKE
                else if (arousal > 0.15) MonitorState.STIRRING
                else MonitorState.ASLEEP
            }
            MonitorState.STIRRING -> {
                if (pCry > 0.7) MonitorState.CRYING
                else if (pFuss > 0.6) MonitorState.FUSSING
                else if (arousal > 0.45) MonitorState.AWAKE
                else if (arousal < 0.15 && timeInState > 5000) MonitorState.ASLEEP
                else MonitorState.STIRRING
            }
            MonitorState.AWAKE -> {
                if (pCry > 0.7) MonitorState.CRYING
                else if (pFuss > 0.6) MonitorState.FUSSING
                else if (arousal < 0.25 && timeInState > 10000) MonitorState.ASLEEP
                else MonitorState.AWAKE
            }
            MonitorState.FUSSING -> {
                if (pCry > 0.7) MonitorState.CRYING
                else if (pFuss < 0.3 && timeInState > 3000) MonitorState.AWAKE
                else MonitorState.FUSSING
            }
            MonitorState.CRYING -> {
                if (pCry < 0.5 && timeInState > 3000) MonitorState.FUSSING
                else MonitorState.CRYING
            }
        }

        if (newState != currentState) {
            currentState = newState
            timeInState = 0
        }

        return currentState
    }
}
