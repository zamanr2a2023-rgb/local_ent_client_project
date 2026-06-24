package com.localtransport.app

import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "local_transport/maps"
    private val environmentChannelName = "local_transport/environment"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val isAvailable = isGoogleMapsApiKeyAvailable()
        Log.i("MainActivity", "Google Maps API key available at launch: $isAvailable")
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isGoogleMapsAvailable" -> {
                        val isAvailable = isGoogleMapsApiKeyAvailable()
                        Log.i(
                            "MainActivity",
                            "Google Maps availability check: $isAvailable"
                        )
                        result.success(isAvailable)
                    }
                    "getGoogleMapsApiKey" -> {
                        val apiKey = resolveGoogleMapsApiKey().orEmpty()
                        Log.i(
                            "MainActivity",
                            "Google Maps API key requested by Dart: ${apiKey.isNotBlank()}"
                        )
                        result.success(apiKey)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, environmentChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "getEnvironmentMetadata") {
                    val flavorResourceId = resources.getIdentifier(
                        "environment_flavor",
                        "string",
                        packageName
                    )
                    val flavorName =
                        if (flavorResourceId == 0) null else resources.getString(flavorResourceId)
                    val metadata = mapOf(
                        "flavor" to flavorName,
                        "applicationId" to packageName,
                    )
                    Log.i(
                        "MainActivity",
                        "Environment metadata requested: flavor=$flavorName, applicationId=$packageName"
                    )
                    result.success(metadata)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun isGoogleMapsApiKeyAvailable(): Boolean {
        return !resolveGoogleMapsApiKey().isNullOrBlank()
    }

    private fun resolveGoogleMapsApiKey(): String? {
        val resourceId = resources.getIdentifier(
            "google_maps_api_key",
            "string",
            packageName
        )
        if (resourceId == 0) {
            Log.w("MainActivity", "Google Maps API key resource missing.")
            return null
        }
        val apiKey = resources.getString(resourceId)
        if (apiKey.isBlank()) {
            Log.w("MainActivity", "Google Maps API key is blank.")
            return null
        }
        return apiKey
    }
}
