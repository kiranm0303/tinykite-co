package com.tinykite.closeby.core.storage

import android.content.Context
import java.io.File

class ExportManager(private val context: Context) {
    fun getLogFiles(): List<File> {
        val dir = File(context.filesDir, "logs")
        if (!dir.exists()) return emptyList()
        return dir.listFiles()?.toList() ?: emptyList()
    }
    
    fun getLatestLogContent(): String {
        val files = getLogFiles().sortedByDescending { it.lastModified() }
        if (files.isEmpty()) return ""
        return files.first().readText()
    }
}
