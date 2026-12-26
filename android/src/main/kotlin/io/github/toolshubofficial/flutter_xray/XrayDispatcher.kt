package io.github.toolshubofficial.flutter_xray

import android.os.Handler
import android.os.Looper
import libXray.LibXray
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Process-wide threads for libXray, shared by every Flutter engine.
 * Lifecycle calls are serialized in FIFO order; other calls run in parallel.
 */
internal object XrayDispatcher {
    val lifecycle: ExecutorService = Executors.newSingleThreadExecutor()
    private val parallel: ExecutorService = Executors.newFixedThreadPool(4)
    private val main = Handler(Looper.getMainLooper())

    /** Calls libXray off the main thread and reports back on it. */
    fun invoke(requestJson: String, exclusive: Boolean, done: (Result<String>) -> Unit) {
        val executor = if (exclusive) lifecycle else parallel
        executor.execute {
            val result = runCatching { LibXray.invoke(requestJson) }
            main.post { done(result) }
        }
    }
}
