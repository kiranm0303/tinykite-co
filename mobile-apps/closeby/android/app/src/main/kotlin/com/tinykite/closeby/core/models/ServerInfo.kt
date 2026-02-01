package com.tinykite.closeby.core.models

data class ServerInfo(
    val ip: String,
    val port: Int,
    val deviceId: String,
    val fingerprint: String,
    val capabilities: List<String>,
    val videoPort: Int? = null
) {
    fun toMap(): Map<String, Any> {
        val map = mutableMapOf(
            "ip" to ip,
            "port" to port,
            "deviceId" to deviceId,
            "fingerprint" to fingerprint,
            "capabilities" to capabilities
        )
        videoPort?.let { map["videoPort"] = it }
        return map
    }
}
