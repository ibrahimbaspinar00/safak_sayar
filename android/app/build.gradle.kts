import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
// key.properties example:
// storeFile=../keystore/upload-keystore.jks
// storePassword=your-store-password
// keyAlias=upload
// keyPassword=your-key-password

fun signingValue(propertyKey: String, envKey: String): String? {
    return keystoreProperties.getProperty(propertyKey) ?: System.getenv(envKey)
}

val releaseStoreFilePath = signingValue("storeFile", "SAFAK_STORE_FILE")
val releaseStorePassword = signingValue("storePassword", "SAFAK_STORE_PASSWORD")
val releaseKeyAlias = signingValue("keyAlias", "SAFAK_KEY_ALIAS")
val releaseKeyPassword = signingValue("keyPassword", "SAFAK_KEY_PASSWORD")
val releaseStoreFile = releaseStoreFilePath
    ?.takeIf { it.isNotBlank() }
    ?.let(::file)

val releaseSigningIssues = buildList {
    if (releaseStoreFilePath.isNullOrBlank()) {
        add("storeFile (android/key.properties) or SAFAK_STORE_FILE")
    } else if (releaseStoreFile == null || !releaseStoreFile.exists()) {
        add("storeFile path not found: $releaseStoreFilePath")
    }
    if (releaseStorePassword.isNullOrBlank()) {
        add("storePassword or SAFAK_STORE_PASSWORD")
    }
    if (releaseKeyAlias.isNullOrBlank()) {
        add("keyAlias or SAFAK_KEY_ALIAS")
    }
    if (releaseKeyPassword.isNullOrBlank()) {
        add("keyPassword or SAFAK_KEY_PASSWORD")
    }
}
val hasReleaseSigning = releaseSigningIssues.isEmpty()

val isReleaseTaskRequested = gradle.startParameter.taskNames.any { taskName ->
    taskName.contains("release", ignoreCase = true)
}

android {
    namespace = "com.safaksayar.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.safaksayar.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (hasReleaseSigning) {
                storeFile = releaseStoreFile
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            if (hasReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            } else if (isReleaseTaskRequested) {
                throw GradleException(
                    "Release signing is not configured. Missing/invalid: ${releaseSigningIssues.joinToString(", ")}. " +
                        "Provide values via android/key.properties or SAFAK_* environment variables."
                )
            }
        }
    }
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:34.11.0"))
    implementation("com.google.firebase:firebase-analytics")
    // Required by Flutter deferred-component classes while avoiding core/common duplicates.
    implementation("com.google.android.play:feature-delivery:2.1.0")
}

flutter {
    source = "../.."
}
