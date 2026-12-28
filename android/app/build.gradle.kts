plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase is only used for push. Its four public values come from .env, which
// isn't in git; without them the app builds and runs without push.
val dotEnv = rootProject.file("../.env").takeIf { it.exists() }?.readLines().orEmpty()
    .filter { it.contains("=") && !it.trim().startsWith("#") }
    .associate { it.substringBefore("=").trim() to it.substringAfter("=").trim() }
val firebaseNames = mapOf(
    "google_app_id" to "FIREBASE_APP_ID",
    "google_api_key" to "FIREBASE_API_KEY",
    "gcm_defaultSenderId" to "FIREBASE_SENDER_ID",
    "project_id" to "FIREBASE_PROJECT_ID",
)

android {
    namespace = "com.hobiverse.hobiverse"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "30.0.16248370"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    lint {
        // Android's lint needs Java 21 and crashes on Java 17 in a Firebase file.
        // "flutter analyze" still checks our own code.
        checkReleaseBuilds = false
    }

    buildFeatures {
        resValues = true
    }

    defaultConfig {
        for ((resource, name) in firebaseNames) {
            dotEnv[name]?.takeIf { it.isNotEmpty() }?.let { resValue("string", resource, it) }
        }
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.hobiverse.hobiverse"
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

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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
