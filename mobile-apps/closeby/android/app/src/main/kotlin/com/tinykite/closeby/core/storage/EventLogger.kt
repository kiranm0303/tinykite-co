package com.tinykite.closeby.core.storage

import android.content.Context
import com.google.gson.Gson
import java.io.File
import java.io.FileWriter
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class EventLogger(private val context: Context) {
    private val gson = Gson()
    private val logFile: File
    
    init {
        val date = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val dir = File(context.filesDir, "logs")
        if (!dir.exists()) dir.mkdirs()
        logFile = File(dir, "events_$date.jsonl")
    }
    
    fun log(event: Map<String, Any>) {
        try {
            val json = gson.toJson(event)
            val writer = FileWriter(logFile, true)
            writer.append(json).append("\n")
            writer.close()
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    fun getLogFilePath(): String {
        return logFile.absolutePath
    }
    
    fun clearLogs() {
        if (logFile.exists()) logFile.delete()
    }
}
