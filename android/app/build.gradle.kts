import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.firebase.crashlytics")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.localtransport.app"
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
    val firebaseAppCheckDebugSecret: String =
        System.getenv("APP_CHECK_DEBUG_TOKEN_FROM_CI") ?: ""

    val keyProperties: Properties = Properties().apply {
        val keyPropertiesFile = rootProject.file("key.properties")
        if (keyPropertiesFile.exists()) {
            keyPropertiesFile.inputStream().use(::load)
        }
    }

    fun resolveSigningValue(
        propertyKey: String,
        envKey: String,
    ): String =
        (project.findProperty(envKey) as String?)
            ?: System.getenv(envKey)
            ?: keyProperties.getProperty(propertyKey).orEmpty()

    val releaseStoreFilePath = resolveSigningValue(
        propertyKey = "storeFile",
        envKey = "ANDROID_UPLOAD_STORE_FILE",
    )
    val releaseStorePassword = resolveSigningValue(
        propertyKey = "storePassword",
        envKey = "ANDROID_UPLOAD_STORE_PASSWORD",
    )
    val releaseKeyAlias = resolveSigningValue(
        propertyKey = "keyAlias",
        envKey = "ANDROID_UPLOAD_KEY_ALIAS",
    )
    val releaseKeyPassword = resolveSigningValue(
        propertyKey = "keyPassword",
        envKey = "ANDROID_UPLOAD_KEY_PASSWORD",
    )

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    signingConfigs {
        create("release") {
            if (releaseStoreFilePath.isNotBlank()) {
                storeFile = rootProject.file(releaseStoreFilePath)
            }
            if (releaseStorePassword.isNotBlank()) {
                storePassword = releaseStorePassword
            }
            if (releaseKeyAlias.isNotBlank()) {
                keyAlias = releaseKeyAlias
            }
            if (releaseKeyPassword.isNotBlank()) {
                keyPassword = releaseKeyPassword
            }
        }
    }

    defaultConfig {
        applicationId = "com.localtransport.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        resValue("string", "google_maps_api_key", googleMapsApiKeyFallback)
        resValue("string", "environment_flavor", "prod")
        testInstrumentationRunnerArguments["firebaseAppCheckDebugSecret"] =
            firebaseAppCheckDebugSecret
    }

    flavorDimensions += "environment"

    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "Local Transport Dev")
            resValue("string", "environment_flavor", "dev")
            resValue("string", "google_maps_api_key", googleMapsApiKeyDevResolved)
        }
        create("prod") {
            dimension = "environment"
            resValue("string", "app_name", "Local Transport")
            resValue("string", "environment_flavor", "prod")
            resValue("string", "google_maps_api_key", googleMapsApiKeyProdResolved)
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}

// `flutter run` without `--flavor` looks for app-debug.apk, but product
// flavors only emit app-<flavor>-debug.apk. Mirror dev as the default.
tasks.register("syncFlutterDefaultDebugApk") {
    group = "build"
    description =
        "Copies app-dev-debug.apk to app-debug.apk for flavor-less Flutter tooling."

    doLast {
        val buildDir = layout.buildDirectory.get().asFile
        val flutterApkDir = buildDir.resolve("outputs/flutter-apk")
        val devFlutterApk = flutterApkDir.resolve("app-dev-debug.apk")
        val devLegacyApk = buildDir.resolve("outputs/apk/dev/debug/app-dev-debug.apk")

        val sourceApk =
            when {
                devFlutterApk.isFile -> devFlutterApk
                devLegacyApk.isFile -> devLegacyApk
                else ->
                    error(
                        "Dev debug APK not found. Expected $devFlutterApk or $devLegacyApk.",
                    )
            }

        flutterApkDir.mkdirs()
        sourceApk.copyTo(flutterApkDir.resolve("app-debug.apk"), overwrite = true)
    }
}

afterEvaluate {
    tasks.named("assembleDebug").configure {
        finalizedBy("syncFlutterDefaultDebugApk")
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
