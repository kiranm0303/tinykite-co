package com.tinykite.closeby.core.camera

import android.graphics.ImageFormat
import android.graphics.Rect
import android.graphics.YuvImage
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import java.io.ByteArrayOutputStream
import java.nio.ByteBuffer

class FrameProcessor(
    private val onMotion: (Double) -> Unit,
    private val onFrame: ((ByteArray) -> Unit)? = null
) : ImageAnalysis.Analyzer {
    private var previousBuffer: ByteArray? = null
    private var lastMotionProcessTime = 0L
    private var lastFrameProcessTime = 0L
    private val motionProcessIntervalMs = 500 // 0.5s for motion detection
    private val frameProcessIntervalMs = 66 // ~15 FPS for video streaming

    override fun analyze(image: ImageProxy) {
        val currentTime = System.currentTimeMillis()

        // Process motion detection (less frequently)
        if (currentTime - lastMotionProcessTime >= motionProcessIntervalMs) {
            processMotion(image)
            lastMotionProcessTime = currentTime
        }

        // Encode and send frame for streaming (more frequently)
        if (onFrame != null && currentTime - lastFrameProcessTime >= frameProcessIntervalMs) {
            encodeAndSendFrame(image)
            lastFrameProcessTime = currentTime
        }

        image.close()
    }

    private fun processMotion(image: ImageProxy) {
        // Get Y plane (grayscale) for motion detection
        val buffer = image.planes[0].buffer
        buffer.rewind() // Reset position
        val data = ByteArray(buffer.remaining())
        buffer.get(data)

        if (previousBuffer != null) {
            val motion = calculateMotion(data, previousBuffer!!)
            if (motion > 0) {
                println("FrameProcessor: Motion Detected: $motion")
            }
            onMotion(motion)
        }

        previousBuffer = data.clone()
    }

    private fun encodeAndSendFrame(image: ImageProxy) {
        try {
            // Convert ImageProxy to JPEG
            val jpegData = imageProxyToJpeg(image)
            if (jpegData != null && jpegData.isNotEmpty()) {
                // println("FrameProcessor: Frame Encoded (${jpegData.size} bytes)") // Verbose
                onFrame?.invoke(jpegData)
            } else {
                println("FrameProcessor: Frame encoding failed (empty or null)")
            }
        } catch (e: Exception) {
            println("FrameProcessor: Error encoding frame: ${e.message}")
        }
    }

    private fun imageProxyToJpeg(image: ImageProxy): ByteArray? {
        // ImageProxy format should be YUV_420_888
        if (image.format != ImageFormat.YUV_420_888) {
            println("FrameProcessor: Unsupported image format: ${image.format}")
            return null
        }

        val yBuffer = image.planes[0].buffer
        val uBuffer = image.planes[1].buffer
        val vBuffer = image.planes[2].buffer

        val ySize = yBuffer.remaining()
        val uSize = uBuffer.remaining()
        val vSize = vBuffer.remaining()

        val nv21 = ByteArray(ySize + uSize + vSize)

        // Copy Y plane
        yBuffer.rewind()
        yBuffer.get(nv21, 0, ySize)

        // Copy U and V planes (interleaved for NV21)
        vBuffer.rewind()
        uBuffer.rewind()

        val uvPixelStride = image.planes[1].pixelStride
        if (uvPixelStride == 1) {
            // Planes are already interleaved
            vBuffer.get(nv21, ySize, vSize)
            uBuffer.get(nv21, ySize + vSize, uSize)
        } else {
            // Need to interleave manually
            var pos = ySize
            for (i in 0 until uSize step uvPixelStride) {
                nv21[pos++] = vBuffer.get(i)
                nv21[pos++] = uBuffer.get(i)
            }
        }

        // Convert NV21 to JPEG
        val yuvImage = YuvImage(nv21, ImageFormat.NV21, image.width, image.height, null)
        val outputStream = ByteArrayOutputStream()
        val quality = 80 // JPEG quality (0-100)
        yuvImage.compressToJpeg(Rect(0, 0, image.width, image.height), quality, outputStream)

        return outputStream.toByteArray()
    }

    private fun calculateMotion(current: ByteArray, previous: ByteArray): Double {
        if (current.size != previous.size) return 0.0

        var sumDiff = 0L
        // Sample pixels to save CPU (e.g., every 4th pixel)
        val step = 4
        var count = 0

        for (i in current.indices step step) {
            val diff = Math.abs(current[i].toInt() - previous[i].toInt())
            sumDiff += diff
            count++
        }

        return if (count > 0) sumDiff.toDouble() / count else 0.0
    }
}
