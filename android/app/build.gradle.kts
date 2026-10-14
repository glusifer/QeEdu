import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.plugin.compose")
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
    }

    buildFeatures {
        compose = true
    }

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
    // F9-12: Glance API for home-screen widget composable UI
    implementation("androidx.glance:glance-appwidget:1.1.1")
    implementation("androidx.glance:glance-material3:1.1.1")
    // F9-12: WorkManager for periodic widget data refresh (30-min cadence)
    implementation("androidx.work:work-runtime-ktx:2.9.1")
    // F9-12: App Startup — WorkManager initialisation
    implementation("androidx.startup:startup-runtime:1.1.1")
    androidTestUtil("androidx.test:orchestrator:1.5.1")
}