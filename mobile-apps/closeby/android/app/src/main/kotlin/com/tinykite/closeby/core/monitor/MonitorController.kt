package com.tinykite.closeby.core.monitor

import android.content.Context
import android.content.Intent
import com.tinykite.closeby.core.audio.AudioManager
import com.tinykite.closeby.core.audio.VoipAudioManager
import com.tinykite.closeby.core.camera.CameraManager
import com.tinykite.closeby.core.fusion.FusionManager
import com.tinykite.closeby.core.models.MonitorConfig
import com.tinykite.closeby.core.models.ServerInfo
import io.flutter.plugin.common.EventChannel

object MonitorController {
    private var eventSink: EventChannel.EventSink? = null
    
    // Managers
    var cameraManager: CameraManager? = null
    private var audioManager: AudioManager? = null
    private var audioPlayer: com.tinykite.closeby.core.audio.AudioPlayer? = null
    private var voipAudioManager: VoipAudioManager? = null
    private var fusionManager: FusionManager? = null
    
    // ... (rest of file)


    
    fun playAudio(data: ByteArray) {
        audioPlayer?.play(data)
    }

    fun sendAudio(data: ByteArray) {
        eventClient?.sendAudio(data)
    }
    
    fun setEventSink(sink: EventChannel.EventSink?) {
        eventSink = sink
    }
    
    // View Integration
    private var pendingSurfaceProvider: androidx.camera.core.Preview.SurfaceProvider? = null

    fun setPreviewSurface(provider: androidx.camera.core.Preview.SurfaceProvider?) {
        pendingSurfaceProvider = provider
        cameraManager?.setPreviewSurface(provider)
    }
    
    // Networking & Storage
    private var eventServer: com.tinykite.closeby.core.network.EventServer? = null
    private var videoStreamServer: com.tinykite.closeby.core.network.VideoStreamServer? = null
    private var eventClient: com.tinykite.closeby.core.network.EventClient? = null
    private var eventLogger: com.tinykite.closeby.core.storage.EventLogger? = null
    private val gson = com.google.gson.Gson()
    
    fun emitEvent(event: Map<String, Any>) {
        // Send to Local Flutter UI
        runOnMainThread {
            eventSink?.success(event)
        }
        
        // Log to Disk (if configured, assuming yes for now)
        eventLogger?.log(event)
        
        // Send to Connected Viewers (if acting as Server)
        val json = gson.toJson(event)
        println("MonitorController: Emitting Event: $json")
        eventServer?.broadcastEvent(json)
    }
    
    private fun runOnMainThread(action: () -> Unit) {
        android.os.Handler(android.os.Looper.getMainLooper()).post(action)
    }
    
    fun startMonitor(context: Context, configMap: Map<String, Any>) {
        // Init Logger
        eventLogger = com.tinykite.closeby.core.storage.EventLogger(context)
        
        val intent = Intent(context, MonitorService::class.java)
        // Pass validation params if needed, but we can also set a static config
        // For simplicity with complex objects, we might use a static holder or JSON extras
        // Here we just pass the map entries as extras if they were simple, 
        // but re-parsing in service is easier if we just pass a JSON string or rely on singleton config.
        // Let's rely on the Service calling back to us to get the config, 
        // OR pass the config to the Service to pass back to us.
        // Actually simplest: Controller holds the config state. Service just ensures process life.
        this.currentConfig = MonitorConfig.fromMap(configMap)
        
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
            context.startForegroundService(intent)
        } else {
            context.startService(intent)
        }
    }
    
    fun stopMonitor(context: Context) {
        val intent = Intent(context, MonitorService::class.java)
        context.stopService(intent)
        stopPipelines()
    }
    
    // Config State
    private var currentConfig: MonitorConfig = MonitorConfig()

    // Called by Service onStartCommand
    fun startPipelines(context: Context) {
        if (cameraManager == null) cameraManager = CameraManager(context)
        if (audioManager == null) audioManager = AudioManager()
        if (audioPlayer == null) audioPlayer = com.tinykite.closeby.core.audio.AudioPlayer()
        if (voipAudioManager == null) {
            voipAudioManager = VoipAudioManager(context)

            // Wire up VoIP audio for bidirectional communication
            voipAudioManager?.onEncodedAudio = { encodedData ->
                // If acting as server, broadcast to all clients
                eventServer?.broadcastAudio(encodedData)

                // If acting as client, send to server
                eventClient?.sendAudio(encodedData)
            }
        }
        if (fusionManager == null) fusionManager = FusionManager()

        // Restore pending preview surface if waiting
        if (pendingSurfaceProvider != null) {
            cameraManager?.setPreviewSurface(pendingSurfaceProvider)
        }

        cameraManager?.start(currentConfig)
        audioManager?.start(currentConfig)
        audioPlayer?.start()
        voipAudioManager?.start()
        fusionManager?.start(currentConfig)

        sendStateEvent("MONITOR_STARTED")
    }
    
    fun onAudioSample(rms: Float) {
        fusionManager?.onAudioFeature(rms)
    }
    
    fun onMotionSample(motion: Double) {
        fusionManager?.onMotionValue(motion)
    }

    fun onVideoFrame(jpegData: ByteArray) {
        videoStreamServer?.updateFrame(jpegData)
    }
    
    // Called by Service onDestroy or stopMonitor
    fun stopPipelines() {
        cameraManager?.stop()
        audioManager?.stop()
        audioPlayer?.stop()
        voipAudioManager?.stop()
        fusionManager?.stop()

        sendStateEvent("MONITOR_STOPPED")
    }
    
    private fun sendStateEvent(status: String) {
        val event = mapOf(
            "type" to "state",
            "timestamp" to java.time.Instant.now().toString(),
            "payload" to mapOf("status" to status)
        )
        emitEvent(event)
    }
    
    fun startServer(): Map<String, Any> {
        if (eventServer != null) {
            stopServer()
        }

        // Start Event Server (WebSocket)
        val eventPort = 8080
        eventServer = com.tinykite.closeby.core.network.EventServer(eventPort)

        // Wire up audio reception from clients
        eventServer?.onAudioReceived = { audioData ->
            voipAudioManager?.onReceivedAudio(audioData)
        }

        eventServer?.start()

        // Start Video Stream Server (HTTP MJPEG)
        val videoPort = 8081
        videoStreamServer = com.tinykite.closeby.core.network.VideoStreamServer(videoPort)
        videoStreamServer?.start()

        // Get IP Address
        val ip = getIpAddress()

        val info = ServerInfo(
            ip = ip,
            port = eventPort,
            deviceId = android.os.Build.MODEL,
            fingerprint = com.tinykite.closeby.core.network.CryptoManager().getPublicKey(), // Stub fingerprint
            capabilities = listOf("camera", "audio", "events"),
            videoPort = videoPort
        )
        return info.toMap()
    }
    
    fun stopServer() {
        try {
            eventServer?.stop()
            videoStreamServer?.stop()
        } catch (e: Exception) {
            e.printStackTrace()
        }
        eventServer = null
        videoStreamServer = null
    }
    
    fun connectToMonitor(serverInfo: Map<String, Any>) {
        if (eventClient != null) {
           eventClient?.disconnect()
        }

        val ip = serverInfo["ip"] as? String ?: return
        val port = (serverInfo["port"] as? Number)?.toInt() ?: 8080

        eventClient = com.tinykite.closeby.core.network.EventClient()

        // Wire up audio reception from server
        eventClient?.onAudioReceived = { audioData ->
            voipAudioManager?.onReceivedAudio(audioData)
        }

        eventClient?.connect(ip, port)
    }

    /**
     * Send audio data to the connected monitor (client to server)
     */
    fun sendAudioToServer(audioData: ByteArray) {
        eventClient?.sendAudio(audioData)
    }

    /**
     * Toggle speakerphone for VoIP audio
     */
    fun setSpeakerphone(enabled: Boolean) {
        voipAudioManager?.setSpeakerphone(enabled)
    }

    /**
     * Check if speakerphone is enabled
     */
    fun isSpeakerphoneOn(): Boolean {
        return voipAudioManager?.isSpeakerphoneOn() ?: false
    }

    private fun getIpAddress(): String {
        try {
            val interfaces = java.net.NetworkInterface.getNetworkInterfaces()
            while (interfaces.hasMoreElements()) {
                val networkInterface = interfaces.nextElement()
                val addresses = networkInterface.inetAddresses
                while (addresses.hasMoreElements()) {
                    val address = addresses.nextElement()
                    if (!address.isLoopbackAddress && address is java.net.Inet4Address) {
                        return address.hostAddress ?: "127.0.0.1"
                    }
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
        return "127.0.0.1"
    }
    
    fun exportLogs(context: Context): String {
        return com.tinykite.closeby.core.storage.ExportManager(context).getLatestLogContent()
    }
}
