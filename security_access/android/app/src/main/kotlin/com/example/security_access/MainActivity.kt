package com.example.security_access

import android.content.ContentValues
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.security_access/descargas",
        ).setMethodCallHandler { call, result ->
            if (call.method != "guardarCsv") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val nombre = call.argument<String>("nombre")
            val contenido = call.argument<String>("contenido")
            if (nombre.isNullOrBlank() || contenido == null) {
                result.error("descarga", "Faltan los datos del archivo.", null)
                return@setMethodCallHandler
            }
            try {
                guardarCsv(nombre, contenido)
                result.success(null)
            } catch (error: Exception) {
                result.error("descarga", error.message, null)
            }
        }
    }

    private fun guardarCsv(nombre: String, contenido: String) {
        val seguro = nombre.replace(Regex("[/\\\\]"), "_")
        val bytes = contenido.toByteArray(Charsets.UTF_8)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val valores = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, seguro)
                put(MediaStore.MediaColumns.MIME_TYPE, "text/csv")
                put(
                    MediaStore.MediaColumns.RELATIVE_PATH,
                    Environment.DIRECTORY_DOWNLOADS,
                )
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val uri = contentResolver.insert(
                MediaStore.Downloads.EXTERNAL_CONTENT_URI,
                valores,
            ) ?: error("No se pudo crear el archivo en Descargas.")
            try {
                contentResolver.openOutputStream(uri)?.use { salida ->
                    salida.write(bytes)
                } ?: error("No se pudo escribir el archivo.")
                valores.clear()
                valores.put(MediaStore.MediaColumns.IS_PENDING, 0)
                contentResolver.update(uri, valores, null, null)
            } catch (error: Exception) {
                contentResolver.delete(uri, null, null)
                throw error
            }
            return
        }
        val carpeta = Environment.getExternalStoragePublicDirectory(
            Environment.DIRECTORY_DOWNLOADS,
        )
        if (!carpeta.exists()) {
            carpeta.mkdirs()
        }
        FileOutputStream(File(carpeta, seguro)).use { salida ->
            salida.write(bytes)
        }
    }
}
