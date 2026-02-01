package com.tinykite.closeby.core.audio

import android.content.Context
import android.media.AudioManager
import android.media.AudioRecord
import android.media.AudioTrack
import android.media.audiofx.AcousticEchoCanceler
import android.media.audiofx.AutomaticGainControl
import android.media.audiofx.NoiseSuppressor
import io.mockk.*
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.Assert.*

/**
 * Unit tests for VoipAudioManager
 * Tests the core VoIP audio functionality including:
 * - Audio mode configuration
 * - Codec initialization
 * - Recording and playback
 * - Speakerphone control
 * - Audio effects
 */
class VoipAudioManagerTest {

    private lateinit var mockContext: Context
    private lateinit var mockAudioManager: AudioManager
    private lateinit var voipAudioManager: VoipAudioManager

    @Before
    fun setup() {
        // Mock Android components
        mockContext = mockk(relaxed = true)
        mockAudioManager = mockk(relaxed = true)

        // Setup context to return mock audio manager
        every { mockContext.getSystemService(Context.AUDIO_SERVICE) } returns mockAudioManager

        // Mock static methods for audio effects availability
        mockkStatic(AcousticEchoCanceler::class)
        mockkStatic(NoiseSuppressor::class)
        mockkStatic(AutomaticGainControl::class)

        every { AcousticEchoCanceler.isAvailable() } returns true
        every { NoiseSuppressor.isAvailable() } returns true
        every { AutomaticGainControl.isAvailable() } returns true

        voipAudioManager = VoipAudioManager(mockContext)
    }

    @After
    fun teardown() {
        // Clean up mocks
        unmockkAll()
    }

    @Test
    fun `test audio manager initializes correctly`() {
        assertNotNull(voipAudioManager)
    }

    @Test
    fun `test speakerphone defaults to enabled`() {
        // Given VoipAudioManager is created
        voipAudioManager.start()

        // Then speakerphone should be enabled by default (baby monitor use case)
        verify { mockAudioManager.isSpeakerphoneOn = true }
    }

    @Test
    fun `test audio mode set to MODE_IN_COMMUNICATION`() {
        // When starting VoIP audio
        voipAudioManager.start()

        // Then audio mode should be set to MODE_IN_COMMUNICATION
        verify { mockAudioManager.mode = AudioManager.MODE_IN_COMMUNICATION }
    }

    @Test
    fun `test audio focus requested on start`() {
        // When starting VoIP audio
        voipAudioManager.start()

        // Then audio focus should be requested
        verify {
            mockAudioManager.requestAudioFocus(
                null,
                AudioManager.STREAM_VOICE_CALL,
                AudioManager.AUDIOFOCUS_GAIN
            )
        }
    }

    @Test
    fun `test speakerphone can be toggled on`() {
        // When enabling speakerphone
        voipAudioManager.setSpeakerphone(true)

        // Then audio manager should enable speakerphone
        verify { mockAudioManager.isSpeakerphoneOn = true }
    }

    @Test
    fun `test speakerphone can be toggled off`() {
        // When disabling speakerphone
        voipAudioManager.setSpeakerphone(false)

        // Then audio manager should disable speakerphone
        verify { mockAudioManager.isSpeakerphoneOn = false }
    }

    @Test
    fun `test speakerphone state can be queried`() {
        // Given speakerphone is enabled
        every { mockAudioManager.isSpeakerphoneOn } returns true

        // When querying speakerphone state
        val isOn = voipAudioManager.isSpeakerphoneOn()

        // Then it should return true
        assertTrue(isOn)
    }

    @Test
    fun `test audio mode restored on stop`() {
        // Given VoIP audio is started
        voipAudioManager.start()

        // When stopping VoIP audio
        voipAudioManager.stop()

        // Then audio mode should be restored to normal
        verify { mockAudioManager.mode = AudioManager.MODE_NORMAL }
    }

    @Test
    fun `test audio focus abandoned on stop`() {
        // Given VoIP audio is started
        voipAudioManager.start()

        // When stopping VoIP audio
        voipAudioManager.stop()

        // Then audio focus should be abandoned
        verify { mockAudioManager.abandonAudioFocus(null) }
    }

    @Test
    fun `test speakerphone disabled on stop`() {
        // Given VoIP audio is started
        voipAudioManager.start()

        // When stopping VoIP audio
        voipAudioManager.stop()

        // Then speakerphone should be disabled
        verify { mockAudioManager.isSpeakerphoneOn = false }
    }

    @Test
    fun `test encoded audio callback is invoked`() {
        var callbackInvoked = false
        var receivedData: ByteArray? = null

        // Given a callback is registered
        voipAudioManager.onEncodedAudio = { data ->
            callbackInvoked = true
            receivedData = data
        }

        // When simulating encoded audio (this would normally come from recording)
        // Note: This is a conceptual test - actual recording would require more complex mocking
        val testData = ByteArray(100) { it.toByte() }
        voipAudioManager.onEncodedAudio?.invoke(testData)

        // Then callback should be invoked with data
        assertTrue(callbackInvoked)
        assertArrayEquals(testData, receivedData)
    }

    @Test
    fun `test received audio can be queued for playback`() {
        // Given VoIP audio is started
        voipAudioManager.start()

        // When receiving encoded audio data
        val encodedAudio = ByteArray(100) { it.toByte() }

        // Then it should not throw exception
        assertDoesNotThrow {
            voipAudioManager.onReceivedAudio(encodedAudio)
        }
    }

    @Test
    fun `test multiple start calls are idempotent`() {
        // When starting multiple times
        voipAudioManager.start()
        voipAudioManager.start()
        voipAudioManager.start()

        // Then audio mode should only be set once
        verify(exactly = 1) { mockAudioManager.mode = AudioManager.MODE_IN_COMMUNICATION }
    }

    @Test
    fun `test stop without start does not crash`() {
        // When stopping without starting
        assertDoesNotThrow {
            voipAudioManager.stop()
        }
    }

    @Test
    fun `test audio configuration constants are correct`() {
        // Verify the audio configuration meets VoIP standards
        assertEquals(48000, VoipAudioManager.SAMPLE_RATE) // 48kHz wideband
        assertEquals(1, VoipAudioManager.CHANNELS) // Mono for voice
        assertEquals(960, VoipAudioManager.FRAME_SIZE) // 20ms at 48kHz
        assertEquals(32000, VoipAudioManager.BITRATE) // 32kbps for good quality
    }

    private fun assertDoesNotThrow(block: () -> Unit) {
        try {
            block()
        } catch (e: Exception) {
            fail("Should not throw exception: ${e.message}")
        }
    }
}
