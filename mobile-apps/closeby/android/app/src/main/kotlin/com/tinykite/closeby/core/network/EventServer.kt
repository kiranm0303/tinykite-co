package com.tinykite.closeby.core.network

import org.java_websocket.WebSocket
import org.java_websocket.handshake.ClientHandshake
import org.java_websocket.server.WebSocketServer
import java.net.InetSocketAddress
import java.nio.ByteBuffer

class EventServer(port: Int) : WebSocketServer(InetSocketAddress(port)) {
    private val connections = mutableListOf<WebSocket>()

    // Callback for received audio from clients
    var onAudioReceived: ((ByteArray) -> Unit)? = null

    override fun onOpen(conn: WebSocket, handshake: ClientHandshake) {
        println("EventServer: New connection from " + conn.remoteSocketAddress)
        connections.add(conn)
        // Send "Hello" or Challenge
    }

    override fun onClose(conn: WebSocket, code: Int, reason: String, remote: Boolean) {
        println("EventServer: Connection closed")
        connections.remove(conn)
    }

    override fun onMessage(conn: WebSocket, message: String) {
        println("EventServer: Message received: $message")
        // Handle Handshake / Heartbeat
    }
    
    override fun onMessage(conn: WebSocket, message: java.nio.ByteBuffer) {
        // Binary message - assumed to be Audio
        // We can just dump the raw bytes to the audio player
        val bytes = ByteArray(message.remaining())
        message.get(bytes)
        com.tinykite.closeby.core.monitor.MonitorController.playAudio(bytes)
    }

    override fun onMessage(conn: WebSocket, message: ByteBuffer) {
        // Binary message - audio data
        val audioData = ByteArray(message.remaining())
        message.get(audioData)

        // Forward to audio handler
        onAudioReceived?.invoke(audioData)
    }

    override fun onError(conn: WebSocket?, ex: Exception) {
        ex.printStackTrace()
    }

    override fun onStart() {
        println("EventServer: Started on port $port")
    }

    fun broadcastEvent(eventJson: String) {
        println("EventServer: Broadcasting: $eventJson")
        broadcast(eventJson)
    }

    /**
     * Broadcast binary audio data to all connected clients
     */
    fun broadcastAudio(audioData: ByteArray) {
        broadcast(audioData)
    }
}
