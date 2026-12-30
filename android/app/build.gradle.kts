import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android Gradle plugin.
    id("dev.flutter.flutter-gradle-plugin")
}

// Play upload key (audit F-08). android/key.properties is git-ignored and
// lives only on the release machine; see key.properties.example. Without
// it, release builds fail at signing ("Keystore file not set") instead of
// quietly falling back to the debug key.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = "com.qualityedify.qe_edu"

    // Changed from flutter.compileSdkVersion because file_picker /
    // flutter_plugin_android_lifecycle requires API level 36.
    compileSdk = 36

    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Enables Java 8+ standard-library API backports, such as java.time.
        isCoreLibraryDesugaringEnabled = true

        // Keep these aligned with the Kotlin JVM target below.
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.qualityedify.qe_edu"

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Required only when the effective minSdk is 20 or lower.
        multiDexEnabled = true

        // Patrol on-device tests (patrol_test/). clearPackageData gives each
        // test a fresh install: onboarding, empty DB, default settings.
        testInstrumentationRunner = "pl.leancode.patrol.PatrolJUnitRunner"
        testInstrumentationRunnerArguments["clearPackageData"] = "true"

        // `flutter build apk --target-platform android-arm64` leaves the
        // plugins' libraries for other processors in the APK, and a phone that
        // picks one of those finds no Flutter library for it and can't start
        // the app. Keep only the libraries for the platform asked for.
        val abi =
            when (providers.gradleProperty("target-platform").orNull) {
                "android-arm64" -> "arm64-v8a"
                "android-arm" -> "armeabi-v7a"
                "android-x64" -> "x86_64"
                else -> null
            }
        // Splits set their own filter; Gradle refuses both together.
        if (abi != null && !providers.gradleProperty("split-per-abi").isPresent) {
            ndk {
                // Flutter's own list of all three is already in there.
                abiFilters.clear()
                abiFilters += abi
            }
        }
    }

    // Patrol builds its test APK for this build type. The performance check
    // (patrol_test/perf_test.dart) needs profile mode, so it runs with
    // QE_TEST_BUILD_TYPE=profile; everything else stays on debug.
    testBuildType = System.getenv("QE_TEST_BUILD_TYPE") ?: "debug"

    testOptions {
        execution = "ANDROIDX_TEST_ORCHESTRATOR"
    }

    signingConfigs {
        create("release") {
            keystoreProperties.getProperty("storeFile")?.let { storeFile = file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

kotlin {
    compilerOptions {
        // Must match compileOptions Java version.
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    androidTestUtil("androidx.test:orchestrator:1.5.1")
}