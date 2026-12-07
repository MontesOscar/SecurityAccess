import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hayFirmaRelease = keystorePropertiesFile.exists()
if (hayFirmaRelease) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

// Flutter pasa cada --dart-define en base64, separados por comas.
val dartDefines = (project.findProperty("dart-defines") as String?)
    ?.split(",")
    ?.filter { it.isNotBlank() }
    ?.map { String(Base64.getDecoder().decode(it)) }
    ?: emptyList()
fun valorDartDefine(nombre: String): String? = dartDefines
    .firstOrNull { it.startsWith("$nombre=") }
    ?.removePrefix("$nombre=")
    ?.trim()
val ambienteRelease = valorDartDefine("AMBIENTE")
val apiUrlRelease = valorDartDefine("API_URL")

// Un release de entrega necesita el keystore, el ambiente de producción y la IP real
// de la API. Sin esto el build termina "bien" pero el APK no sirve en el teléfono.
gradle.taskGraph.whenReady {
    val esRelease = allTasks.any {
        it.project == project && it.name.contains("Release")
    }
    if (!esRelease) return@whenReady
    if (!hayFirmaRelease) {
        throw GradleException(
            "Falta android/key.properties. El release no se firma con la clave " +
                "de depuración. Revisa la sección 11 del manual.",
        )
    }
    if (ambienteRelease != "produccion") {
        throw GradleException(
            "El release se compila con el ambiente de producción: " +
                "--dart-define-from-file=ambientes/produccion.json. " +
                "Revisa la sección 12 del manual.",
        )
    }
    if (apiUrlRelease.isNullOrEmpty()) {
        throw GradleException(
            "Falta API_URL en ambientes/produccion.json. Revisa la sección 12 del manual.",
        )
    }
    val invalidas = listOf("IP-DE-LA-API", "10.0.2.2", "localhost", "127.0.0.1", "0.0.0.0")
    if (invalidas.any { apiUrlRelease.contains(it) }) {
        throw GradleException(
            "API_URL=$apiUrlRelease no funciona en un teléfono real. Escribe en " +
                "ambientes/produccion.json la IPv4 de la computadora de la API (ipconfig).",
        )
    }
}

android {
    namespace = "com.example.security_access"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Identificador definitivo. No se cambia después de instalar en producción:
        // Android lo trataría como otra app y no se podría actualizar.
        applicationId = "mx.edu.utez.securityaccess"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hayFirmaRelease) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Sin key.properties el build de release se detiene arriba.
            // La firma de depuración solo deja configurar el proyecto.
            signingConfig = if (hayFirmaRelease) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
