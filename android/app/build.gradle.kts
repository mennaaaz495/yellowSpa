// android/app/build.gradle.kts

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// الطريقة الصحيحة لإضافة Google Services plugin في Kotlin DSL
apply(plugin = "com.google.gms.google-services")

android {
    namespace = "com.example.yellowspa"

    // ⚡️ أهم تعديل: رفع SDK & NDK عشان كل Plugins الحديثة تشتغل
    compileSdk = 36
    ndkVersion = "28.2.13676358" // استخدمي النسخة المثبتة عندك
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.yellowspa"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = 1
        versionName = "1.0.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
