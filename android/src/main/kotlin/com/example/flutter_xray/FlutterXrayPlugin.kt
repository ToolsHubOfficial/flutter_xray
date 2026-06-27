package com.example.flutter_xray

import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

import libXray.LibXray
import android.os.Handler
import android.os.Looper
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

class FlutterXrayPlugin : FlutterPlugin, MethodCallHandler {

    private lateinit var channel: MethodChannel

    // 🔥 Single dispatcher thread (important)
    private val executor = Executors.newSingleThreadExecutor()

    // 🔥 Main thread handler
    private val mainHandler = Handler(Looper.getMainLooper())

    // 🔥 Prevent concurrent runXray
    private val isXrayRunning = AtomicBoolean(false)

    override fun onAttachedToEngine(
        @NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding
    ) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "flutter_xray")
        channel.setMethodCallHandler(this)

        try {
            LibXray.touch()
        } catch (e: Exception) {
            throw RuntimeException("LibXray init failed", e)
        }
    }

    override fun onMethodCall(
        @NonNull call: MethodCall,
        @NonNull result: Result
    ) {

        when (call.method) {

            // -------------------------
            // SAFE SYNC CALLS
            // -------------------------
            "xrayVersion" -> {
                safeSync(result, "VERSION_ERROR") {
                    LibXray.xrayVersion()
                }
            }

            "setTunFd" -> {
                val fd = call.argument<Int>("fd") ?: -1
                safeSync(result, "TUN_ERROR") {
                    LibXray.setTunFd(fd)
                    null
                }
            }

            "resetDns" -> {
                safeSync(result, "DNS_ERROR") {
                    LibXray.resetDns()
                    true
                }
            }

            "getFreePorts" -> {
                val count = call.argument<Int>("count") ?: 1
                safeSync(result, "PORT_ERROR") {
                    LibXray.getFreePorts(count.toLong())
                }
            }

            // -------------------------
            // HEAVY CALLS (QUEUE)
            // -------------------------
            "ping" -> {
                val base64 = call.argument<String>("base64Text") ?: ""
                runAsync(result, "PING_ERROR") {
                    LibXray.ping(base64)
                }
            }

            "queryStats" -> {
                val base64 = call.argument<String>("base64Text") ?: ""
                runAsync(result, "STATS_ERROR") {
                    LibXray.queryStats(base64)
                }
            }

            "testXray" -> {
                val base64 = call.argument<String>("base64Text") ?: ""
                runAsync(result, "TEST_ERROR") {
                    LibXray.testXray(base64)
                }
            }

            // -------------------------
            // RUN / STOP CONTROLLED
            // -------------------------
            "runXray" -> {
                val base64 = call.argument<String>("base64Text") ?: ""

                if (!isXrayRunning.compareAndSet(false, true)) {
                    result.error("ALREADY_RUNNING", "Xray is already running", null)
                    return
                }

                runAsync(result, "RUN_ERROR") {
                    LibXray.runXray(base64)
                }
            }

            "runXrayFromJSON" -> {
                val base64 = call.argument<String>("base64Text") ?: ""

                if (!isXrayRunning.compareAndSet(false, true)) {
                    result.error("ALREADY_RUNNING", "Xray is already running", null)
                    return
                }

                runAsync(result, "RUN_ERROR") {
                    LibXray.runXrayFromJSON(base64)
                }
            }

            "stopXray" -> {
                runAsync(result, "STOP_ERROR") {
                    val res = LibXray.stopXray()
                    isXrayRunning.set(false)
                    res
                }
            }

            // -------------------------
            // DNS (stateful)
            // -------------------------
            "initDns" -> {
                val base64 = call.argument<String>("base64Text") ?: ""
                runAsync(result, "DNS_INIT_ERROR") {
                    LibXray.initDns(null, base64)
                    true
                }
            }

            // -------------------------
            // SHARE / UTIL
            // -------------------------
            "convertShareLinksToXrayJson" -> {
                val base64 = call.argument<String>("base64Text") ?: ""
                safeSync(result, "CONVERT_ERROR") {
                    LibXray.convertShareLinksToXrayJson(base64)
                }
            }

            "convertXrayJsonToShareLinks" -> {
                val base64 = call.argument<String>("base64Text") ?: ""
                safeSync(result, "CONVERT_ERROR") {
                    LibXray.convertXrayJsonToShareLinks(base64)
                }
            }

            "countGeoData" -> {
                val base64 = call.argument<String>("base64Text") ?: ""
                safeSync(result, "GEO_ERROR") {
                    LibXray.countGeoData(base64)
                }
            }

            "readGeoFiles" -> {
                val base64 = call.argument<String>("base64Text") ?: ""
                safeSync(result, "GEO_ERROR") {
                    LibXray.readGeoFiles(base64)
                }
            }

            else -> result.notImplemented()
        }
    }

    // -------------------------
    // CORE EXECUTOR (ASYNC)
    // -------------------------
    private fun <T> runAsync(result: Result, errorCode: String, block: () -> T) {
        executor.execute {
            try {
                val res = block()
                mainHandler.post {
                    result.success(res)
                }
            } catch (e: Exception) {
                mainHandler.post {
                    result.error(errorCode, e.message, null)
                }
            }
        }
    }

    // -------------------------
    // SYNC WRAPPER
    // -------------------------
    private fun <T> safeSync(result: Result, errorCode: String, block: () -> T) {
        try {
            result.success(block())
        } catch (e: Exception) {
            result.error(errorCode, e.message, null)
        }
    }

    override fun onDetachedFromEngine(
        @NonNull binding: FlutterPlugin.FlutterPluginBinding
    ) {
        channel.setMethodCallHandler(null)
        executor.shutdown()

        // important cleanup
        isXrayRunning.set(false)
    }
}
