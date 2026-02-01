package com.tinykite.closeby.core.ui

import android.content.Context
import android.view.View
import androidx.camera.view.PreviewView
import com.tinykite.closeby.core.monitor.MonitorController
import io.flutter.plugin.platform.PlatformView

class MonitorPreviewView(context: Context, id: Int, creationParams: Map<String?, Any?>?) : PlatformView {
    private val previewView: PreviewView = PreviewView(context)

    init {
        // Use COMPATIBLE mode (TextureView) for better Flutter integration
        previewView.implementationMode = PreviewView.ImplementationMode.COMPATIBLE
        
        // Bind to existing camera manager if available
        // Bind via Controller to handle async initialization
        MonitorController.setPreviewSurface(previewView.surfaceProvider)
    }

    override fun getView(): View {
        return previewView
    }

    override fun dispose() {
        // Clear the preview surface from manager
        MonitorController.setPreviewSurface(null)
    }
}
