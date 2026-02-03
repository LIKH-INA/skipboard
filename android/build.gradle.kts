plugins {
    id("com.android.application")
    id("com.google.gms.google-services") // Firebase plugin
}

android {
    namespace = "com.example.skipboard" // MUST match Firebase package name
    compileSdk = 34

    defaultConfig {
        applicationId = "com.example.skipboard" // MUST match Firebase
        minSdk = 21
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

dependencies {
    // Firebase BoM
    implementation(platform("com.google.firebase:firebase-bom:32.2.0"))

    // Firestore
    implementation("com.google.firebase:firebase-firestore-ktx")
}
