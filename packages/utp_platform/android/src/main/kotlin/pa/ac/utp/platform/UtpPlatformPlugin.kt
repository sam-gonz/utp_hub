package pa.ac.utp.platform

import android.content.Context
import android.content.Intent
import android.content.ClipData
import android.net.Uri
import java.io.File
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/** Registered by Flutter in both the UI engine and WorkManager's background engine. */
class UtpPlatformPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    companion object {
        private const val ALIAS = "utp_hub_credentials_v1"
        private val lock = Any()
    }
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "pa.ac.utp/secure_credentials")
        channel.setMethodCallHandler(this)
    }
    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
    private fun key(): SecretKey {
        val store = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (store.getKey(ALIAS, null) as? SecretKey)?.let { return it }
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore").apply {
            init(KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).build())
        }.generateKey()
    }
    private fun decrypt(name: String, value: String): String {
        val bytes = Base64.decode(value, Base64.NO_WRAP)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(128, bytes.copyOfRange(0, 12)))
        cipher.updateAAD(name.toByteArray(Charsets.UTF_8))
        return String(cipher.doFinal(bytes.copyOfRange(12, bytes.size)), Charsets.UTF_8)
    }
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "shareCalendar") {
            try {
                val content = requireNotNull(call.argument<String>("content"))
                File(context.cacheDir, "Horario_UTP.ics").writeText(content, Charsets.UTF_8)
                val uri = Uri.parse("content://${context.packageName}.utp.calendar/Horario_UTP.ics")
                val share = Intent(Intent.ACTION_SEND).apply {
                    type = "text/calendar"
                    putExtra(Intent.EXTRA_STREAM, uri)
                    clipData = ClipData.newRawUri("Horario UTP", uri)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                context.startActivity(Intent.createChooser(share, "Exportar horario").apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_GRANT_READ_URI_PERMISSION)
                })
                result.success(null)
            } catch (_: Exception) { result.error("calendar_export", "No se pudo compartir el calendario", null) }
            return
        }
        if (call.method != "read" && call.method != "write" && call.method != "compareAndWrite") { result.notImplemented(); return }
        val name = call.argument<String>("key") ?: run { result.error("invalid_key", "Falta clave", null); return }
        try {
            synchronized(lock) {
                val prefs = context.getSharedPreferences("utp_credentials_encrypted", Context.MODE_PRIVATE)
                if (call.method == "write" || call.method == "compareAndWrite") {
                    // Both Flutter engines share this lock. A refresh may not
                    // restore a disconnected account or overwrite a newer login.
                    if (call.method == "compareAndWrite") {
                        val existing = prefs.getString(name, null)
                        val expected = requireNotNull(call.argument<String>("expected"))
                        if (existing == null || decrypt(name, existing) != expected) {
                            result.success(false)
                            return
                        }
                    }
                    val value = call.argument<String>("value")
                    val editor = prefs.edit()
                    if (value == null) editor.remove(name) else {
                        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
                        cipher.init(Cipher.ENCRYPT_MODE, key())
                        cipher.updateAAD(name.toByteArray(Charsets.UTF_8))
                        val encrypted = cipher.doFinal(value.toByteArray(Charsets.UTF_8))
                        editor.putString(name, Base64.encodeToString(cipher.iv + encrypted, Base64.NO_WRAP))
                    }
                    if (!editor.commit()) throw IllegalStateException("No se pudo guardar")
                    result.success(if (call.method == "compareAndWrite") true else null)
                } else {
                    val value = prefs.getString(name, null)
                    if (value == null) result.success(null) else {
                        result.success(decrypt(name, value))
                    }
                }
            }
        } catch (_: Exception) {
            result.error("secure_storage", "No se pudo acceder a la sesión segura. Vuelve a conectar tu cuenta.", null)
        }
    }
}
