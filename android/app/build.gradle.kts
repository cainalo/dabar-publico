plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "br.com.dabarcatolico.dabar"
    // 37, como no Dabar pessoal: compileSdk não muda o
    // comportamento em runtime; targetSdk segue o do Flutter.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "br.com.dabarcatolico.dabar"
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
        // APK leve: só arm64, como aprendido na Turmora.
        ndk {
            abiFilters += listOf("arm64-v8a")
        }
    }

    signingConfigs {
        // Assinatura FIXA do Dabar público (lição do Dabar pessoal,
        // 2026-12-19): assinar com a keystore de debug padrão do
        // AGP faz cada release sair com uma assinatura nova e
        // instalar por cima dá conflito de pacote. A release assina
        // com este arquivo explícito, que o CI materializa a partir
        // do segredo DABAR_PUBLICO_DEBUG_KEYSTORE_BASE64 (fail-closed:
        // sem segredo, nada é publicado) e confere a impressão
        // digital do certificado antes de publicar.
        // A senha "android"/alias "androiddebugkey" abaixo é o
        // padrão público da keystore de debug do Android — não é
        // segredo. A proteção real é o ARQUIVO da keystore nunca
        // sair do segredo do CI: quem tiver o arquivo assina como
        // o Dabar, porque a senha é conhecida de todo mundo.
        create("dabar") {
            val keystore = file("signing/debug.keystore")
            if (keystore.exists()) {
                storeFile = keystore
                storePassword = "android"
                keyAlias = "androiddebugkey"
                keyPassword = "android"
            }
        }
    }

    buildTypes {
        release {
            // Com a keystore fixa presente (CI), assina com ela.
            // Sem ela (build local de desenvolvimento), cai para a
            // debug padrão só para o build não travar — esse APK
            // local NÃO é release e o CI barra assinatura divergente.
            signingConfig = if (file("signing/debug.keystore").exists()) {
                signingConfigs.getByName("dabar")
            } else {
                signingConfigs.getByName("debug")
            }
            // R8/shrink desligados, como no Dabar pessoal: sem
            // minificação o build de release fica previsível.
            // Religar depois, com o log do R8 em mãos e regras
            // conferidas.
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

flutter {
    source = "../.."
}

