plugins {
    id("com.android.application")
}

android {
    namespace = "local.reservation"
    compileSdk = 36
    enableKotlin = false

    defaultConfig {
        minSdk = 26
        targetSdk = 36
        versionCode = 2
        versionName = "1.1.0"
    }

    flavorDimensions += "target"

    productFlavors {
        create("instagram") {
            dimension = "target"
            applicationId = "com.instagram.android"
            manifestPlaceholders["reservationLabel"] = "Instagram Reservation"
        }
        create("brave") {
            dimension = "target"
            applicationId = "com.brave.browser"
            manifestPlaceholders["reservationLabel"] = "Brave Reservation"
        }
        create("protonvpn") {
            dimension = "target"
            applicationId = "ch.protonvpn.android"
            manifestPlaceholders["reservationLabel"] = "Proton VPN Reservation"
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = false
        }
    }
}
