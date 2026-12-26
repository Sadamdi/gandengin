package id.pecuteyay.gandengin

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "gandengin/deep_link"
    private var channel: MethodChannel? = null
    private var pendingUrl: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        channel?.setMethodCallHandler { call, result ->
            if (call.method == "initial") result.success(pendingUrl?.also { pendingUrl = null })
            else result.notImplemented()
        }
        rememberIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val url = intent.dataString ?: return
        channel?.invokeMethod("url", url) ?: run { pendingUrl = url }
    }

    private fun rememberIntent(value: Intent?) {
        pendingUrl = value?.dataString
    }
}
