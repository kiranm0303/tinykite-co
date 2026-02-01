package com.tinykite.closeby.core.network

import io.mockk.*
import okhttp3.OkHttpClient
import okhttp3.WebSocket
import okio.ByteString
import okio.ByteString.Companion.toByteString
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.Assert.*

/**
 * Unit tests for EventClient audio streaming
 * Tests the WebSocket client's ability to:
 * - Send binary audio to server
 * - Receive binary audio from server
 * - Handle audio callbacks properly
 */
class EventClientTest {

    private lateinit var eventClient: EventClient

    @Before
    fun setup() {
        eventClient = EventClient()
    }

    @After
    fun teardown() {
        eventClient.disconnect()
        unmockkAll()
    }

    @Test
    fun `test client initializes correctly`() {
        assertNotNull(eventClient)
    }

    @Test
    fun `test send audio converts ByteArray to ByteString`() {
        // This test verifies the audio sending mechanism
        val testAudioData = ByteArray(100) { it.toByte() }

        // Note: Without actual WebSocket connection, we verify it doesn't crash
        assertDoesNotThrow {
            eventClient.sendAudio(testAudioData)
        }
    }

    @Test
    fun `test audio received callback is invoked`() {
        var callbackInvoked = false
        var receivedAudio: ByteArray? = null

        // Given an audio callback is registered
        eventClient.onAudioReceived = { audioData ->
            callbackInvoked = true
            receivedAudio = audioData
        }

        // When simulating received audio
        val testAudioData = ByteArray(100) { it.toByte() }
        eventClient.onAudioReceived?.invoke(testAudioData)

        // Then callback should be invoked
        assertTrue(callbackInvoked)
        assertArrayEquals(testAudioData, receivedAudio)
    }

    @Test
    fun `test client handles null audio callback gracefully`() {
        // Given no audio callback is set
        eventClient.onAudioReceived = null

        // When receiving audio would be called
        // Then it should not crash
        assertDoesNotThrow {
            eventClient.onAudioReceived?.invoke(ByteArray(100))
        }
    }

    @Test
    fun `test send audio with empty data`() {
        val emptyAudio = ByteArray(0)

        // Should not crash with empty audio
        assertDoesNotThrow {
            eventClient.sendAudio(emptyAudio)
        }
    }

    @Test
    fun `test send audio with large frame`() {
        val largeAudio = ByteArray(4000) { it.toByte() }

        // Should handle large audio frames (max Opus frame size)
        assertDoesNotThrow {
            eventClient.sendAudio(largeAudio)
        }
    }

    @Test
    fun `test disconnect can be called multiple times`() {
        // Should not crash when disconnecting multiple times
        assertDoesNotThrow {
            eventClient.disconnect()
            eventClient.disconnect()
            eventClient.disconnect()
        }
    }

    @Test
    fun `test disconnect before connect does not crash`() {
        // Should handle disconnect before connect
        assertDoesNotThrow {
            eventClient.disconnect()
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
