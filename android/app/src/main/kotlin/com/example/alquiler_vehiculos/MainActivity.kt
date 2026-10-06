package com.example.alquiler_vehiculos

import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "renta/maps_config")
            .setMethodCallHandler { call, result ->
                if (call.method == "isConfigured") {
                    val appInfo = packageManager.getApplicationInfo(
                        packageName,
                        PackageManager.GET_META_DATA
                    )
                    val key = appInfo.metaData
                        ?.getString("com.google.android.geo.API_KEY")
                        .orEmpty()
                    result.success(key.isNotBlank())
                } else {
                    result.notImplemented()
                }
            }
    }
}