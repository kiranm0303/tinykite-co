package com.tinykite.closeby.core.camera

import android.content.Context
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import com.tinykite.closeby.core.models.MonitorConfig
import com.tinykite.closeby.core.monitor.MonitorController
import java.util.concurrent.Executors

import com.google.common.util.concurrent.ListenableFuture
import java.util.concurrent.ExecutionException

class CameraManager(private val context: Context) {
    private val executor = Executors.newSingleThreadExecutor()
    private var cameraProvider: ProcessCameraProvider? = null
    private var preview: androidx.camera.core.Preview? = null
    private var currentConfig: MonitorConfig? = null

    fun start(config: MonitorConfig) {
        this.currentConfig = config
        println("CameraManager: Request Start. EnableCamera=${config.enableCamera}")
        
        if (!config.enableCamera) return
        
        val cameraProviderFuture = ProcessCameraProvider.getInstance(context)
        cameraProviderFuture.addListener({
            try {
                cameraProvider = cameraProviderFuture.get()
                bindCamera(config)
            } catch (e: ExecutionException) {
                e.printStackTrace()
                println("CameraManager: Error getting CameraProvider: ${e.message}")
            } catch (e: InterruptedException) {
                e.printStackTrace()
                println("CameraManager: Interrupted getting CameraProvider")
            }
        }, ContextCompat.getMainExecutor(context))
        
        
        println("CameraManager: Started")
    }

    fun setPreviewSurface(surfaceProvider: androidx.camera.core.Preview.SurfaceProvider?) {
        val provider = surfaceProvider
        ContextCompat.getMainExecutor(context).execute {
            if (provider != null) {
                println("CameraManager: Setting new Preview SurfaceProvider")
                preview = androidx.camera.core.Preview.Builder().build()
                preview?.setSurfaceProvider(provider)
            } else {
                println("CameraManager: Clearing Preview SurfaceProvider")
                preview = null
            }
            // Rebind if currently running
            if (cameraProvider != null && currentConfig != null) {
                println("CameraManager: Rebinding camera after surface change")
                bindCamera(currentConfig!!)
            }
        }
    }

    private fun bindCamera(config: MonitorConfig) {
        val cameraProvider = cameraProvider ?: return
        
        // Analysis
        val imageAnalysis = ImageAnalysis.Builder()
            .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
            .build()
            
        imageAnalysis.setAnalyzer(executor, FrameProcessor(
            onMotion = { motion ->
                MonitorController.onMotionSample(motion)
                if (motion > 5.0) {
                    val event = mapOf(
                        "type" to "telemetry",
                        "timestamp" to java.time.Instant.now().toString(),
                        "payload" to mapOf("motion" to motion, "source" to "camera")
                    )
                    MonitorController.emitEvent(event)
                }
            },
            onFrame = { jpegData ->
                // Pass frame to video streaming server
                MonitorController.onVideoFrame(jpegData)
            }
        ))

        try {
            cameraProvider.unbindAll()
            
            val useCases = mutableListOf<androidx.camera.core.UseCase>(imageAnalysis)
            if (preview != null) {
                useCases.add(preview!!)
            }

            // Robustly select the first available camera
            // Emulators often have metadata issues (e.g. ID 10) that confuse standard selectors
            val cameraSelector = if (cameraProvider.availableCameraInfos.isNotEmpty()) {
                cameraProvider.availableCameraInfos[0].cameraSelector
            } else {
                CameraSelector.DEFAULT_BACK_CAMERA
            }

            println("CameraManager: Binding To Lifecycle. UseCases: ${useCases.size}")

            cameraProvider.bindToLifecycle(
                context as LifecycleOwner,
                cameraSelector,
                *useCases.toTypedArray()
            )
            println("CameraManager: Camera bound successfully")
        } catch (e: Exception) {
            e.printStackTrace()
            println("CameraManager: FAILED to bind camera: ${e.message}")
        }
    }

    fun stop() {
        cameraProvider?.unbindAll()
        preview = null // Clear preview on stop
        println("CameraManager: Stopped")
    }
}

