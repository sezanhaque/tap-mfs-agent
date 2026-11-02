import java.util.Properties
import java.io.FileInputStream
import java.text.SimpleDateFormat
import java.util.Date

plugins {
    id("com.android.application")

    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration

    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("org.jetbrains.kotlin.android")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.trustandpay.agentapp"
    compileSdk = 36
    ndkVersion = "28.2.13676358" // "29.0.14033849 rc4"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17

        // enable core library desugaring
        isCoreLibraryDesugaringEnabled = true
    }

    // A helper function to get latest Git commit timestamp
    fun getLatestCommitTimeStamp(): String {
        val process = Runtime.getRuntime().exec("git log -1 --format=%ct")
        val timestamp = process.inputStream.bufferedReader().readText().trim().toLongOrNull()
            ?: (System.currentTimeMillis() / 1000)
        val date = Date(timestamp * 1000)
        val formatter = SimpleDateFormat("yyyyMMdd_HHmmss")
        return formatter.format(date)
    }

    // Correct Kotlin DSL syntax for renaming APKs
    applicationVariants.all {
        outputs.all {
            val outputImpl = this as com.android.build.gradle.internal.api.BaseVariantOutputImpl
            outputImpl.outputFileName = "tap-AgentApp-${name}-${versionName}-${versionCode}_${getLatestCommitTimeStamp()}.apk"
        }
    }

    // Kotlin DSL way to configure Kotlin options
    kotlin {
        jvmToolchain(17)
    }
    
    // After upgrading from minSDKVersion from 21 to 23 the apk size
    // becomes bigger as it does not compress native libraries (.so)
    // to improve  runtime performance.
    // So we are forcing legacy packaging to compress.
    packagingOptions {
        jniLibs {
            useLegacyPackaging = true
        }
    }

    // BuildConfig.DEBUG is read by the security services (debug-only log/rethrow).
    buildFeatures {
        buildConfig = true
    }

    // Native Level 1 SSL-pin comparison module (mirrors the Customer App's cpp/ setup).
    // No abiFilters on purpose: all default ABIs are built; ABI split handles delivery.
    externalNativeBuild {
        cmake {
            path = file("src/main/cpp/CMakeLists.txt")
        }
    }

    defaultConfig {
        applicationId = "com.trustandpay.agentapp"
        minSdk = 23
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        multiDexEnabled = true
        ndk.debugSymbolLevel = "FULL"

        // For the instrumented PayloadCrypto Known-Answer Tests (androidTest) —
        // they exercise the real libtapcodec.so offset chain on a device.
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = keystoreProperties["storeFile"]?.let { file(it) }
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            if (keystorePropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            }

            // Enables code-related app optimization.
            isMinifyEnabled = true

            // Enables resource shrinking.
            isShrinkResources = true

            proguardFiles(
                // Default file with automatically generated optimization rules.
                getDefaultProguardFile("proguard-android-optimize.txt"), 
                // Custom ProGuard rules file.
                "proguard-rules.pro"
            )
        }
    }
}

dependencies {
    // Firebase BOM
    implementation(platform("com.google.firebase:firebase-bom:34.3.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-messaging")

    // Required for flutter_local_notifications
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")

    // Google Play services
    implementation("com.google.android.gms:play-services-auth:21.4.0")
    implementation("com.google.android.gms:play-services-auth-api-phone:18.3.0")
    implementation("com.google.android.gms:play-services-basement:18.9.0")

    // For flutter local notification:
    // There have been reports that enabling desugaring may result in a Flutter apps crashing on Android 12L and above.
    // This would be an issue with Flutter itself, not the plugin.
    // One possible fix is adding the WindowManager library as a dependency
    implementation("androidx.window:window:1.5.0")
    implementation("androidx.window:window-java:1.5.0")

    // BluetoothPrinterService uses IntentCompat (>= 1.10) and LocationManagerCompat directly.
    implementation("androidx.core:core-ktx:1.16.0")
    
    // Root detection library
    implementation("com.scottyab:rootbeer-lib:0.1.1")

    // JVM unit tests (ChunkedWriter is pure Kotlin).
    testImplementation("junit:junit:4.13.2")

    // Instrumented tests for the payload-encryption crypto (PayloadCryptoTest —
    // cross-platform Known-Answer Test against the real libtapcodec.so).
    androidTestImplementation("junit:junit:4.13.2")
    androidTestImplementation("androidx.test.ext:junit:1.3.0")
    androidTestImplementation("androidx.test:runner:1.7.0")
}

flutter {
    source = "../.."
}
