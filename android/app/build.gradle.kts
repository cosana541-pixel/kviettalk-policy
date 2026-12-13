import java.io.FileInputStream
import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

val hasReleaseSigningConfig = listOf(
    "storeFile",
    "storePassword",
    "keyAlias",
    "keyPassword",
).all { key -> keystoreProperties.getProperty(key).isNullOrBlank().not() }

val dartDefines = (project.findProperty("dart-defines") as String?)
    .orEmpty()
    .split(',')
    .mapNotNull { encoded ->
        runCatching {
            String(Base64.getDecoder().decode(encoded), Charsets.UTF_8)
        }.getOrNull()
    }
    .filter { it.contains('=') }
    .associate { define -> define.substringBefore('=') to define.substringAfter('=') }

val testAdMobAndroidAppId = "ca-app-pub-3940256099942544~3347511713"
val releaseAdMobAndroidAppId = dartDefines["ADMOB_ANDROID_APP_ID"]
val releaseAdMobAndroidBannerAdUnitId = dartDefines["ADMOB_ANDROID_BANNER_AD_UNIT_ID"]
val samplePublisher = testAdMobAndroidAppId.substringBefore('~')

abstract class ValidateReleaseAdMob : DefaultTask() {
    @get:Input
    abstract val validAppId: Property<Boolean>

    @get:Input
    abstract val validBannerId: Property<Boolean>

    @TaskAction
    fun validate() {
        require(validAppId.get()) {
            "Release requires a production ADMOB_ANDROID_APP_ID dart-define."
        }
        require(validBannerId.get()) {
            "Release requires a production ADMOB_ANDROID_BANNER_AD_UNIT_ID dart-define."
        }
    }
}

androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        val validation = tasks.register<ValidateReleaseAdMob>(
            "validate${variant.name.replaceFirstChar { it.uppercaseChar() }}AdMob",
        ) {
            validAppId.set(
                releaseAdMobAndroidAppId?.let {
                    it.matches(Regex("ca-app-pub-\\d{16}~\\d{10}")) &&
                        it.substringBefore('~') != samplePublisher
                } ?: false,
            )
            validBannerId.set(
                releaseAdMobAndroidBannerAdUnitId?.let {
                    it.matches(Regex("ca-app-pub-\\d{16}/\\d{10}")) &&
                        it.substringBefore('/') != samplePublisher
                } ?: false,
            )
        }
        variant.lifecycleTasks.registerPreBuild(validation)
    }
}

android {
    namespace = "com.cosana.kviettalk"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.cosana.kviettalk"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = testAdMobAndroidAppId
    }

    signingConfigs {
        create("release") {
            if (hasReleaseSigningConfig) {
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            manifestPlaceholders["admobAppId"] = testAdMobAndroidAppId
        }
        release {
            manifestPlaceholders["admobAppId"] =
                releaseAdMobAndroidAppId ?: "missing-production-admob-app-id"
            signingConfig = if (hasReleaseSigningConfig) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}
