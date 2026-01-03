plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.android)
    alias(libs.plugins.kotlin.compose)
    alias(libs.plugins.kotlin.serialization)
    alias(libs.plugins.hilt)
    alias(libs.plugins.ksp)
    alias(libs.plugins.google.services)
}

fun stringProperty(name: String, defaultValue: String): String {
    return (project.findProperty(name) as? String)?.takeIf { it.isNotBlank() } ?: defaultValue
}

android {
    namespace = "com.orangecountyfl.occc"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.orangecountyfl.occc"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0"

        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"

        // Build config fields
        buildConfigField("String", "GOOGLE_WEB_CLIENT_ID", "\"YOUR_WEB_CLIENT_ID.apps.googleusercontent.com\"")
        buildConfigField("Boolean", "DEMO_MODE", "false")
        buildConfigField("Boolean", "AUTH_ENABLED", stringProperty("OCCC_AUTH_ENABLED", "false"))
        buildConfigField("Boolean", "LIVE_DATA_ENABLED", stringProperty("OCCC_LIVE_DATA_ENABLED", "false"))
        buildConfigField("Boolean", "REPORTS_ENABLED", stringProperty("OCCC_REPORTS_ENABLED", "false"))
        buildConfigField(
            "String",
            "SSL_PIN_PRIMARY",
            "\"${stringProperty("OCCC_SSL_PIN_PRIMARY", "")}\""
        )
        buildConfigField(
            "String",
            "SSL_PIN_BACKUP",
            "\"${stringProperty("OCCC_SSL_PIN_BACKUP", "")}\""
        )

        // Localization - specify supported languages
        resourceConfigurations += listOf("en", "es", "fr", "de", "pt", "zh", "ja", "ko", "ar", "it")
    }

    buildTypes {
        debug {
            isDebuggable = true
            buildConfigField("Boolean", "DEMO_MODE", "true")
            buildConfigField("Boolean", "REPORTS_ENABLED", "false")
            manifestPlaceholders["allowBackup"] = "true"
            manifestPlaceholders["usesCleartextTraffic"] = "true"
        }
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            buildConfigField("Boolean", "DEMO_MODE", "false")
            manifestPlaceholders["allowBackup"] = "false"
            manifestPlaceholders["usesCleartextTraffic"] = "false"
        }
    }

    flavorDimensions += "env"

    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            buildConfigField("String", "ENVIRONMENT", "\"dev\"")
            buildConfigField(
                "String",
                "EVENTS_API_BASE_URL",
                "\"${stringProperty("OCCC_EVENTS_API_BASE_URL_DEV", "https://dev-events.occc.net/includes/rest_v2/")}\""
            )
            buildConfigField(
                "String",
                "API_BASE_URL",
                "\"${stringProperty("OCCC_API_BASE_URL_DEV", "https://dev-api.occc.net/v1/")}\""
            )
            buildConfigField(
                "String",
                "CONCEPT3D_MAP_URL",
                "\"${stringProperty("OCCC_CONCEPT3D_MAP_URL_DEV", "https://map.concept3d.com/?id=771")}\""
            )
            buildConfigField(
                "String",
                "WEB_HOST",
                "\"${stringProperty("OCCC_WEB_HOST_DEV", "occc.net")}\""
            )
            buildConfigField(
                "String",
                "WWW_HOST",
                "\"${stringProperty("OCCC_WWW_HOST_DEV", "www.occc.net")}\""
            )
        }

        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".staging"
            versionNameSuffix = "-staging"
            buildConfigField("String", "ENVIRONMENT", "\"staging\"")
            buildConfigField(
                "String",
                "EVENTS_API_BASE_URL",
                "\"${stringProperty("OCCC_EVENTS_API_BASE_URL_STAGING", "https://staging-events.occc.net/includes/rest_v2/")}\""
            )
            buildConfigField(
                "String",
                "API_BASE_URL",
                "\"${stringProperty("OCCC_API_BASE_URL_STAGING", "https://staging-api.occc.net/v1/")}\""
            )
            buildConfigField(
                "String",
                "CONCEPT3D_MAP_URL",
                "\"${stringProperty("OCCC_CONCEPT3D_MAP_URL_STAGING", "https://map.concept3d.com/?id=771")}\""
            )
            buildConfigField(
                "String",
                "WEB_HOST",
                "\"${stringProperty("OCCC_WEB_HOST_STAGING", "occc.net")}\""
            )
            buildConfigField(
                "String",
                "WWW_HOST",
                "\"${stringProperty("OCCC_WWW_HOST_STAGING", "www.occc.net")}\""
            )
        }

        create("prod") {
            dimension = "env"
            buildConfigField("String", "ENVIRONMENT", "\"prod\"")
            buildConfigField(
                "String",
                "EVENTS_API_BASE_URL",
                "\"${stringProperty("OCCC_EVENTS_API_BASE_URL_PROD", "https://events.occc.net/includes/rest_v2/")}\""
            )
            buildConfigField(
                "String",
                "API_BASE_URL",
                "\"${stringProperty("OCCC_API_BASE_URL_PROD", "https://api.occc.net/v1/")}\""
            )
            buildConfigField(
                "String",
                "CONCEPT3D_MAP_URL",
                "\"${stringProperty("OCCC_CONCEPT3D_MAP_URL_PROD", "https://map.concept3d.com/?id=771")}\""
            )
            buildConfigField(
                "String",
                "WEB_HOST",
                "\"${stringProperty("OCCC_WEB_HOST_PROD", "occc.net")}\""
            )
            buildConfigField(
                "String",
                "WWW_HOST",
                "\"${stringProperty("OCCC_WWW_HOST_PROD", "www.occc.net")}\""
            )
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildFeatures {
        compose = true
        buildConfig = true
    }
}

androidComponents {
    onVariants { variant ->
        if (variant.flavorName != "prod") {
            val capitalized = variant.name.replaceFirstChar { it.uppercase() }
            tasks.matching { it.name == "process${capitalized}GoogleServices" }
                .configureEach { enabled = false }
        }
    }
}

dependencies {
    // AndroidX Core
    implementation(libs.androidx.appcompat)
    implementation(libs.androidx.core.ktx)
    implementation(libs.androidx.lifecycle.runtime.ktx)
    implementation(libs.androidx.lifecycle.runtime.compose)
    implementation(libs.androidx.lifecycle.viewmodel.compose)
    implementation(libs.androidx.activity.compose)
    implementation(libs.androidx.splashscreen)
    implementation(libs.androidx.webkit)

    // Compose
    implementation(platform(libs.androidx.compose.bom))
    implementation(libs.androidx.ui)
    implementation(libs.androidx.ui.graphics)
    implementation(libs.androidx.ui.tooling.preview)
    implementation(libs.androidx.material3)
    implementation(libs.androidx.material.icons.extended)
    debugImplementation(libs.androidx.ui.tooling)
    debugImplementation(libs.androidx.ui.test.manifest)

    // Navigation
    implementation(libs.androidx.navigation.compose)

    // Hilt
    implementation(libs.hilt.android)
    ksp(libs.hilt.android.compiler)
    implementation(libs.hilt.navigation.compose)

    // Networking
    implementation(libs.retrofit)
    implementation(libs.okhttp)
    implementation(libs.okhttp.logging)
    implementation(libs.kotlinx.serialization.json)
    implementation(libs.retrofit.kotlinx.serialization)

    // Room
    implementation(libs.room.runtime)
    implementation(libs.room.ktx)
    ksp(libs.room.compiler)

    // DataStore
    implementation(libs.datastore.preferences)

    // Security
    implementation(libs.security.crypto)

    // Image Loading
    implementation(libs.coil.compose)
    implementation(libs.androidx.exifinterface)

    // Accompanist
    implementation(libs.accompanist.permissions)
    implementation(libs.accompanist.systemuicontroller)

    // CameraX
    implementation(libs.camerax.camera2)
    implementation(libs.camerax.lifecycle)
    implementation(libs.camerax.view)

    // ML Kit Barcode Scanning
    implementation(libs.mlkit.barcode.scanning)

    // Firebase & Google Services
    implementation(libs.firebase.messaging)
    implementation(libs.play.services.auth)
    implementation(libs.credentials)
    implementation(libs.credentials.play.services)
    implementation(libs.googleid)

    // Coroutines
    implementation(libs.kotlinx.coroutines.android)
    implementation(libs.kotlinx.coroutines.play.services)

    // Testing
    testImplementation(libs.junit)
    androidTestImplementation(libs.androidx.junit)
    androidTestImplementation(libs.androidx.espresso.core)
    androidTestImplementation(platform(libs.androidx.compose.bom))
    androidTestImplementation(libs.androidx.ui.test.junit4)
}
