package com.example.alquiler_vehiculos

import android.content.Context
import android.content.pm.PackageManager
import android.os.BatteryManager
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import android.util.Base64
import java.io.File
import java.util.UUID
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity: local_auth muestra el diálogo de huella como fragmento.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "renta/secure_storage")
            .setMethodCallHandler { call, result ->
                try {
                    val value = call.argument<String>("value")
                    result.success(when (call.method) {
                        "encrypt" -> encrypt(value ?: error("Falta el contenido."))
                        "decrypt" -> decrypt(value ?: error("Falta el contenido."))
                        "saveImage" -> saveEncryptedImage(value ?: error("Falta la imagen."))
                        "readImage" -> readEncryptedImage(value ?: error("Falta el nombre de imagen."))
                        "deleteImage" -> deleteEncryptedImage(value ?: error("Falta el nombre de imagen."))
                        else -> null
                    })
                } catch (error: Exception) {
                    result.error("LOCAL_CIPHER", "No se pudo proteger el dato local.", null)
                }
            }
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
        // Canal propio: Dart pregunta el nivel de batería antes del seguimiento en vivo.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "renta/device")
            .setMethodCallHandler { call, result ->
                if (call.method == "getBatteryLevel") {
                    val nivel = readBatteryLevel()
                    if (nivel in 0..100) result.success(nivel)
                    else result.error("SIN_BATERIA", "No se pudo leer la batería.", null)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun readBatteryLevel(): Int {
        val manager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        return manager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    }

    private fun secureImageDirectory(): File = File(filesDir, "secure_license_photos").apply { mkdirs() }

    private fun saveEncryptedImage(base64: String): String {
        val name = "${UUID.randomUUID()}.bin"
        val encrypted = encrypt(base64)
        File(secureImageDirectory(), name).writeText(encrypted, Charsets.UTF_8)
        return name
    }

    private fun readEncryptedImage(name: String): String {
        require(name.matches(Regex("[a-fA-F0-9-]+\\.bin")))
        val file = File(secureImageDirectory(), name)
        require(file.isFile)
        return decrypt(file.readText(Charsets.UTF_8))
    }

    private fun deleteEncryptedImage(name: String): Boolean {
        require(name.matches(Regex("[a-fA-F0-9-]+\\.bin")))
        return File(secureImageDirectory(), name).delete()
    }
    private fun getOrCreateKey(): SecretKey {
        val store = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (store.getKey("renta_local_data_v1", null) as? SecretKey)?.let { return it }
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        generator.init(
            KeyGenParameterSpec.Builder(
                "renta_local_data_v1",
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
            ).setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build()
        )
        return generator.generateKey()
    }

    private fun encrypt(value: String): String {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateKey())
        val payload = cipher.iv + cipher.doFinal(value.toByteArray(Charsets.UTF_8))
        return "enc:v1:" + Base64.encodeToString(payload, Base64.NO_WRAP)
    }

    private fun decrypt(value: String): String {
        if (!value.startsWith("enc:v1:")) return value
        val payload = Base64.decode(value.removePrefix("enc:v1:"), Base64.NO_WRAP)
        require(payload.size > 12) { "Dato cifrado inválido." }
        val iv = payload.copyOfRange(0, 12)
        val ciphertext = payload.copyOfRange(12, payload.size)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, getOrCreateKey(), GCMParameterSpec(128, iv))
        return String(cipher.doFinal(ciphertext), Charsets.UTF_8)
    }
}