pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.1" apply false
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}

include(":app")

// Diagnóstico temporário do CI: expõe a causa da falha como
// annotation do GitHub Actions (legível sem abrir o log).
gradle.buildFinished {
    val falha = failure
    if (falha != null) {
        var causa: Throwable? = falha
        var nivel = 0
        while (causa != null && nivel < 6) {
            val texto = (causa.message ?: causa.toString())
                .replace("\n", " | ").take(900)
            println("::error::DIAG nivel $nivel: $texto")
            causa = causa.cause
            nivel++
        }
    }
}
