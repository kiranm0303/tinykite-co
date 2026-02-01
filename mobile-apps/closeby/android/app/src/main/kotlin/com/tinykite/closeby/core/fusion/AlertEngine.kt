package com.tinykite.closeby.core.fusion

class AlertEngine {
    private var lastCryAlert = 0L
    private var lastFussAlert = 0L

    fun checkAlerts(state: MonitorState, pFuss: Float, pCry: Float): String? {
        val now = System.currentTimeMillis()

        if (state == MonitorState.CRYING && pCry > 0.8) {
            if (now - lastCryAlert > 30000) { // 30s cooldown
                lastCryAlert = now
                return "CRY_DETECTED"
            }
        }
        
        if (state == MonitorState.FUSSING && pFuss > 0.7) {
             if (now - lastFussAlert > 60000) { // 1m cooldown
                lastFussAlert = now
                return "ABOUT_TO_CRY"
            }
        }

        return null
    }
}
