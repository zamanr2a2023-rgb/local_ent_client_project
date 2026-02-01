import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.local_transport"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    val dartDefines: Map<String, String> = run {
        val definesProperty = project.findProperty("dart-defines") as String?
        if (definesProperty.isNullOrBlank()) {
            emptyMap()
        } else {
            definesProperty.split(",")
                .mapNotNull { encoded ->
                    val decoded = String(Base64.getDecoder().decode(encoded))
                    val separatorIndex = decoded.indexOf("=")
                    if (separatorIndex <= 0) {
                        null
                    } else {
                        val key = decoded.substring(0, separatorIndex)
                        val value = decoded.substring(separatorIndex + 1)
                        key to value
                    }
                }
                .toMap()
        }
    }

    val localProperties: Map<String, String> = run {
        val propertiesFile = rootProject.file("local.properties")
        if (!propertiesFile.exists()) {
            emptyMap()
        } else {
            val properties = Properties()
            propertiesFile.inputStream().use { properties.load(it) }
            properties.stringPropertyNames().associateWith { key ->
                properties.getProperty(key).orEmpty()
            }
        }
    }

    val googleMapsApiKeyFallback: String =
        (project.findProperty("GOOGLE_MAPS_API_KEY") as String?)
            ?: System.getenv("GOOGLE_MAPS_API_KEY")
            ?: localProperties["GOOGLE_MAPS_API_KEY"]
            ?: dartDefines["GOOGLE_MAPS_API_KEY"]
            ?: ""
    val googleMapsApiKeyDev: String =
        (project.findProperty("GOOGLE_MAPS_API_KEY_DEV") as String?)
            ?: System.getenv("GOOGLE_MAPS_API_KEY_DEV")
            ?: localProperties["GOOGLE_MAPS_API_KEY_DEV"]
            ?: dartDefines["GOOGLE_MAPS_API_KEY_DEV"]
            ?: ""
    val googleMapsApiKeyProd: String =
        (project.findProperty("GOOGLE_MAPS_API_KEY_PROD") as String?)
            ?: System.getenv("GOOGLE_MAPS_API_KEY_PROD")
            ?: localProperties["GOOGLE_MAPS_API_KEY_PROD"]
            ?: dartDefines["GOOGLE_MAPS_API_KEY_PROD"]
            ?: ""
    val googleMapsApiKeyDevResolved =
        if (googleMapsApiKeyDev.isBlank()) googleMapsApiKeyFallback else googleMapsApiKeyDev
    val googleMapsApiKeyProdResolved =
        if (googleMapsApiKeyProd.isBlank()) googleMapsApiKeyFallback else googleMapsApiKeyProd

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.local_transport"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        resValue("string", "google_maps_api_key", googleMapsApiKeyFallback)
    }

    flavorDimensions += "environment"

    productFlavors {
        create("dev") {
            dimension = "environment"
            resValue("string", "google_maps_api_key", googleMapsApiKeyDevResolved)
        }
        create("prod") {
            dimension = "environment"
            resValue("string", "google_maps_api_key", googleMapsApiKeyProdResolved)
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
