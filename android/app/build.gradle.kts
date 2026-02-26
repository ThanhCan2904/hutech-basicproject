plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.doancoso"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // --- BẬT DESUGARING Ở ĐÂY ---
        isCoreLibraryDesugaringEnabled = true

        // Chỉnh về VERSION_1_8 để tương thích tốt nhất với các plugin Flutter
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.doancoso"

        // Khuyến nghị nâng minSdk lên 21 để chạy mượt mà các thư viện hiện đại
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        multiDexEnabled = true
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

dependencies {
    implementation("androidx.multidex:multidex:2.0.1")

    // --- THÊM THƯ VIỆN DESUGARING (BẮT BUỘC) ---
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3")
}
