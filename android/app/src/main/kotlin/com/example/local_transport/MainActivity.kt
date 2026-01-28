package com.example.local_transport

import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "local_transport/maps"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val isAvailable = isGoogleMapsApiKeyAvailable()
        Log.i("MainActivity", "Google Maps API key available at launch: $isAvailable")
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "isGoogleMapsAvailable") {
                    val isAvailable = isGoogleMapsApiKeyAvailable()
                    Log.i(
                        "MainActivity",
                        "Google Maps availability check: $isAvailable"
                    )
                    result.success(isAvailable)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun isGoogleMapsApiKeyAvailable(): Boolean {
        val resourceId = resources.getIdentifier(
            "google_maps_api_key",
            "string",
            packageName
        )
        if (resourceId == 0) {
            Log.w("MainActivity", "Google Maps API key resource missing.")
            return false
        }
        val apiKey = resources.getString(resourceId)
        if (apiKey.isBlank()) {
            Log.w("MainActivity", "Google Maps API key is blank.")
            return false
        }
        return true
    }
}
