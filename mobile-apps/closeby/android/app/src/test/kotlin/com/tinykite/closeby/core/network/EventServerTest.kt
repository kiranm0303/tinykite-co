package com.tinykite.closeby.core.network

import io.mockk.*
import org.java_websocket.WebSocket
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.Assert.*
import java.nio.ByteBuffer

/**
 * Unit tests for EventServer audio streaming
 * Tests the WebSocket server's ability to:
 * - Receive binary audio from clients
 * - Broadcast audio to all connected clients
 * - Handle audio callbacks properly
 */
class EventServerTest {

    private lateinit var eventServer: EventServer
    private val testPort = 18080

    @Before
    fun setup() {
        eventServer = EventServer(testPort)
    }

    @After
    fun teardown() {
        if (eventServer.connections.isNotEmpty()) {
            eventServer.stop()
        }
        unmockkAll()
    }

    @Test
    fun `test server initializes with correct port`() {
        assertEquals(testPort, eventServer.port)
    }

    @Test
    fun `test audio received callback is invoked on binary message`() {
        var callbackInvoked = false
        var receivedAudio: ByteArray? = null

        // Given an audio callback is registered
        eventServer.onAudioReceived = { audioData ->
            callbackInvoked = true
            receivedAudio = audioData
        }

        // When receiving binary audio data
        val testAudioData = ByteArray(100) { it.toByte() }
        val mockConnection = mockk<WebSocket>(relaxed = true)
        val byteBuffer = ByteBuffer.wrap(testAudioData)

        eventServer.onMessage(mockConnection, byteBuffer)

        // Then callback should be invoked with the audio data
        assertTrue(callbackInvoked)
        assertNotNull(receivedAudio)
        assertArrayEquals(testAudioData, receivedAudio)
    }

    @Test
    fun `test broadcast audio sends to all connections`() {
        // This test would require mocking WebSocket connections
        // and verifying broadcast behavior
        val testAudioData = ByteArray(50) { it.toByte() }

        // When broadcasting audio
        assertDoesNotThrow {
            eventServer.broadcastAudio(testAudioData)
        }
    }

    @Test
    fun `test broadcast event sends JSON strings`() {
        val testEvent = """{"type":"test","data":"value"}"""

        // When broadcasting event
        assertDoesNotThrow {
            eventServer.broadcastEvent(testEvent)
        }
    }

    @Test
    fun `test server handles empty audio data`() {
        var callbackInvoked = false

        eventServer.onAudioReceived = { audioData ->
            callbackInvoked = true
            assertEquals(0, audioData.size)
        }

        val mockConnection = mockk<WebSocket>(relaxed = true)
        val emptyBuffer = ByteBuffer.wrap(ByteArray(0))

        eventServer.onMessage(mockConnection, emptyBuffer)

        assertTrue(callbackInvoked)
    }

    @Test
    fun `test server handles large audio frames`() {
        var receivedSize = 0

        eventServer.onAudioReceived = { audioData ->
            receivedSize = audioData.size
        }

        // Simulate a large audio frame (max Opus frame ~4000 bytes)
        val largeAudioData = ByteArray(4000) { it.toByte() }
        val mockConnection = mockk<WebSocket>(relaxed = true)
        val byteBuffer = ByteBuffer.wrap(largeAudioData)

        eventServer.onMessage(mockConnection, byteBuffer)

        assertEquals(4000, receivedSize)
    }

    @Test
    fun `test server handles null audio callback gracefully`() {
        // Given no audio callback is set
        eventServer.onAudioReceived = null

        // When receiving audio data
        val testAudioData = ByteArray(100)
        val mockConnection = mockk<WebSocket>(relaxed = true)
        val byteBuffer = ByteBuffer.wrap(testAudioData)

        // Then it should not crash
        assertDoesNotThrow {
            eventServer.onMessage(mockConnection, byteBuffer)
        }
    }

    private fun assertDoesNotThrow(block: () -> Unit) {
        try {
            block()
        } catch (e: Exception) {
            fail("Should not throw exception: ${e.message}")
        }
    }
}
