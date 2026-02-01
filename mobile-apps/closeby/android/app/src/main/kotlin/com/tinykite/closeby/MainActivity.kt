package com.tinykite.closeby

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import com.tinykite.closeby.core.monitor.MonitorController

class MainActivity : FlutterActivity() {
    private val METHOD_CHANNEL = "closeby/core"
    private val EVENT_CHANNEL = "closeby/events"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Setup Method Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "monitorStart" -> {
                    val config = call.arguments as? Map<String, Any> ?: emptyMap()
                    MonitorController.startMonitor(this, config)
                    result.success(null)
                }
                "monitorStop" -> {
                    MonitorController.stopMonitor(this)
                    result.success(null)
                }
                "networkStartServer" -> {
                    try {
                        val info = MonitorController.startServer()
                        result.success(info)
                    } catch (e: Exception) {
                        result.error("SERVER_ERROR", e.message, null)
                    }
                }
                "networkStopServer" -> {
                    MonitorController.stopServer()
                    result.success(null)
                }
                "networkConnect" -> {
                    val info = call.arguments as? Map<String, Any> ?: emptyMap()
                    MonitorController.connectToMonitor(info)
                    result.success(null)
                }
                "exportLogs" -> {
                    val logs = MonitorController.exportLogs(this)
                    result.success(logs)
                }
                "sendAudio" -> {
                    val data = call.argument<ByteArray>("data")
                    if (data != null) {
                        MonitorController.sendAudio(data)
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGUMENT", "Audio data is null", null)
                    }
                }
                "setSpeakerphone" -> {
                    val args = call.arguments as? Map<String, Any> ?: emptyMap()
                    val enabled = args["enabled"] as? Boolean ?: false
                    MonitorController.setSpeakerphone(enabled)
                    result.success(null)
                }
                "isSpeakerphoneOn" -> {
                    val isOn = MonitorController.isSpeakerphoneOn()
                    result.success(isOn)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        // Setup Event Channel
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    MonitorController.setEventSink(events)
                }

                override fun onCancel(arguments: Any?) {
                    MonitorController.setEventSink(null)
                }
            }
        )

        // Register View Factory
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory("monitor_preview", com.tinykite.closeby.core.ui.MonitorPreviewFactory())
    }
}

