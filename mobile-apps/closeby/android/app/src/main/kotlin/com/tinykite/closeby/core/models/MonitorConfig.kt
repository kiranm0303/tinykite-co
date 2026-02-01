package com.tinykite.closeby.core.models

data class MonitorConfig(
    val thresholdCry: Double = 0.8,
    val thresholdFuss: Double = 0.6,
    val enableCamera: Boolean = true,
    val enableAudio: Boolean = true,
    val enableNotifications: Boolean = true
) {
    companion object {
        fun fromMap(map: Map<String, Any>): MonitorConfig {
            return MonitorConfig(
                thresholdCry = (map["thresholdCry"] as? Number)?.toDouble() ?: 0.8,
                thresholdFuss = (map["thresholdFuss"] as? Number)?.toDouble() ?: 0.6,
                enableCamera = map["enableCamera"] as? Boolean ?: true,
                enableAudio = map["enableAudio"] as? Boolean ?: true,
                enableNotifications = map["enableNotifications"] as? Boolean ?: true
            )
        }
    }
}
