package com.tinykite.closeby.core.network

import com.tinykite.closeby.core.monitor.MonitorController
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.Response
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import okio.ByteString

class EventClient {
    private var webSocket: WebSocket? = null
    private val client = OkHttpClient()

    // Callback for received audio data
    var onAudioReceived: ((ByteArray) -> Unit)? = null

    fun connect(ip: String, port: Int) {
        val request = Request.Builder()
            .url("ws://$ip:$port")
            .build()

        webSocket = client.newWebSocket(request, object : WebSocketListener() {
            override fun onOpen(webSocket: WebSocket, response: Response) {
                println("EventClient: Connected")
                // MonitorController.emitEvent(mapOf("type" to "state", "payload" to mapOf("status" to "CONNECTED")))
            }

            override fun onMessage(webSocket: WebSocket, text: String) {
                // Forward to Flutter via Controller
                // We treat all incoming text as JSON event
                // Ideally parse here or just pass raw
                // Flutter's ClosebyPlatform _parseEvent handles string
                println("EventClient: Received $text")
                // Parse the incoming JSON string to a Map
                try {
                    val type = com.google.gson.reflect.TypeToken.getParameterized(Map::class.java, String::class.java, Any::class.java).type
                    val map: Map<String, Any> = com.google.gson.Gson().fromJson(text, type)
                    MonitorController.emitEvent(map)
                } catch (e: Exception) {
                    println("EventClient: Failed to parse JSON: ${e.message}")
                    MonitorController.emitEvent(mapOf("raw" to text))
                }
            }

            override fun onMessage(webSocket: WebSocket, bytes: ByteString) {
                // Binary message - audio data
                val audioData = bytes.toByteArray()
                onAudioReceived?.invoke(audioData)
            }

            override fun onClosed(webSocket: WebSocket, code: Int, reason: String) {
                println("EventClient: Closed")
            }

            override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {
                println("EventClient: Failure ${t.message}")
            }
        })
    }

    fun sendAudio(data: ByteArray) {
        webSocket?.send(okio.ByteString.of(*data))
    }

    fun disconnect() {
        webSocket?.close(1000, "User Disconnect")
        webSocket = null
    }

    /**
     * Send binary audio data to server
     */
    fun sendAudio(audioData: ByteArray) {
        webSocket?.send(ByteString.of(*audioData))
    }
}
