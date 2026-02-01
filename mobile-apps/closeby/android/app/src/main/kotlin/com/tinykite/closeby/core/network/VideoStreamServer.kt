package com.tinykite.closeby.core.network

import java.io.OutputStream
import java.net.ServerSocket
import java.net.Socket
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.concurrent.thread

/**
 * MJPEG HTTP streaming server for camera frames.
 * Serves video stream at /live endpoint.
 */
class VideoStreamServer(private val port: Int = 8081) {
    private var serverSocket: ServerSocket? = null
    private val executor = Executors.newCachedThreadPool()
    private val isRunning = AtomicBoolean(false)
    private val clients = CopyOnWriteArrayList<ClientHandler>()

    @Volatile
    private var latestFrame: ByteArray? = null

    fun start() {
        if (isRunning.get()) {
            println("VideoStreamServer: Already running")
            return
        }

        thread(name = "VideoStreamServer") {
            try {
                serverSocket = ServerSocket(port)
                isRunning.set(true)
                println("VideoStreamServer: Started on port $port")

                while (isRunning.get() && serverSocket?.isClosed == false) {
                    try {
                        val client = serverSocket?.accept()
                        client?.let {
                            println("VideoStreamServer: Client connected from ${it.inetAddress}")
                            val handler = ClientHandler(it)
                            clients.add(handler)
                            executor.execute(handler)
                        }
                    } catch (e: Exception) {
                        if (isRunning.get()) {
                            e.printStackTrace()
                        }
                    }
                }
            } catch (e: Exception) {
                e.printStackTrace()
            } finally {
                println("VideoStreamServer: Server thread stopped")
            }
        }
    }

    fun stop() {
        println("VideoStreamServer: Stopping...")
        isRunning.set(false)

        // Close all client connections
        clients.forEach { it.close() }
        clients.clear()

        // Close server socket
        try {
            serverSocket?.close()
        } catch (e: Exception) {
            e.printStackTrace()
        }
        serverSocket = null

        executor.shutdown()
        println("VideoStreamServer: Stopped")
    }

    /**
     * Update the latest frame to be streamed to all clients
     */
    fun updateFrame(jpegData: ByteArray) {
        latestFrame = jpegData
    }

    fun getPort(): Int = port

    private inner class ClientHandler(private val socket: Socket) : Runnable {
        private var output: OutputStream? = null
        private val isActive = AtomicBoolean(true)

        override fun run() {
            try {
                val input = socket.getInputStream()
                output = socket.getOutputStream()

                // Read HTTP request (we don't parse it, just consume it)
                val requestBuffer = ByteArray(4096)
                input.read(requestBuffer)
                val request = String(requestBuffer).substringBefore("\r\n\r\n")

                println("VideoStreamServer: Request: ${request.lines().firstOrNull()}")

                // Check if it's a request for /live
                if (request.contains("GET /live") || request.contains("GET / ")) {
                    streamMjpeg()
                } else {
                    // Serve a simple HTML page
                    serveHomePage()
                }
            } catch (e: Exception) {
                if (isActive.get()) {
                    println("VideoStreamServer: Client error: ${e.message}")
                }
            } finally {
                close()
            }
        }

        private fun serveHomePage() {
            val html = """
                <html>
                <head><title>Closeby Camera Stream</title></head>
                <body style="margin:0; background:#000; display:flex; justify-content:center; align-items:center; height:100vh;">
                    <img src="/live" style="max-width:100%; max-height:100%; object-fit:contain;" />
                </body>
                </html>
            """.trimIndent()

            val response = "HTTP/1.1 200 OK\r\n" +
                    "Content-Type: text/html\r\n" +
                    "Content-Length: ${html.length}\r\n" +
                    "Connection: close\r\n" +
                    "\r\n" +
                    html

            output?.write(response.toByteArray())
            output?.flush()
        }

        private fun streamMjpeg() {
            // Send MJPEG HTTP headers
            val headers = "HTTP/1.1 200 OK\r\n" +
                    "Content-Type: multipart/x-mixed-replace; boundary=--frame\r\n" +
                    "Cache-Control: no-cache, no-store, must-revalidate\r\n" +
                    "Pragma: no-cache\r\n" +
                    "Expires: 0\r\n" +
                    "Connection: keep-alive\r\n" +
                    "\r\n"

            output?.write(headers.toByteArray())
            output?.flush()

            println("VideoStreamServer: Streaming MJPEG to client")

            // Stream frames
            while (isActive.get() && !socket.isClosed) {
                try {
                    val frame = latestFrame
                    if (frame != null && frame.isNotEmpty()) {
                        // MJPEG frame format
                        val frameHeader = "--frame\r\n" +
                                "Content-Type: image/jpeg\r\n" +
                                "Content-Length: ${frame.size}\r\n" +
                                "\r\n"

                        output?.write(frameHeader.toByteArray())
                        output?.write(frame)
                        output?.write("\r\n".toByteArray())
                        output?.flush()
                    }

                    // Throttle to ~15 FPS
                    Thread.sleep(66)
                } catch (e: Exception) {
                    if (isActive.get()) {
                        println("VideoStreamServer: Stream error: ${e.message}")
                    }
                    break
                }
            }

            println("VideoStreamServer: Client disconnected")
        }

        fun close() {
            isActive.set(false)
            clients.remove(this)
            try {
                output?.close()
                socket.close()
            } catch (e: Exception) {
                // Ignore
            }
        }
    }
}
