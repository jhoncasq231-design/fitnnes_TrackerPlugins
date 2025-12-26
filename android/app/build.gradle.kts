plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.tuinstituto.fitness_tracker"
    
    // ═══════════════════════════════════════════════════════════
    // CONFIGURACIÓN DE SDK
    // ═══════════════════════════════════════════════════════════
    // IMPORTANTE: NO uses flutter.minSdkVersion ni flutter.targetSdkVersion
    // porque no existen en Flutter moderno y causan errores
    compileSdk = 36     // Android 15 - Requerido por los plugins
    ndkVersion = "27.0.12077973"

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.tuinstituto.fitness_tracker"
        
        // SDK versions explícitas (corregidas)
        minSdk = 24       // Android 7.0 - Necesario para BiometricPrompt
        targetSdk = 36    // Android 15 - Requerido por los plugins
        
        versionCode = 1
        versionName = "1.0.0"
        
        // Habilitar multidex (para apps con muchas dependencias)
        multiDexEnabled = true
    }

    buildTypes {
        getByName("release") {
            // Usar debug signing para desarrollo
            // En producción, necesitarías configurar un keystore real
            signingConfig = signingConfigs.getByName("debug")
            
            // Deshabilitado para evitar problemas
            isMinifyEnabled = false
            isShrinkResources = false
        }
        
        getByName("debug") {
            isDebuggable = true
            applicationIdSuffix = ".debug"
        }
    }

    // ═══════════════════════════════════════════════════════════
    // CONFIGURACIÓN DE LINT
    // ═══════════════════════════════════════════════════════════
    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }

    // ═══════════════════════════════════════════════════════════
    // PACKAGING OPTIONS
    // ═══════════════════════════════════════════════════════════
    packaging {
        resources {
            excludes += setOf(
                "META-INF/DEPENDENCIES",
                "META-INF/LICENSE",
                "META-INF/LICENSE.txt",
                "META-INF/NOTICE",
                "META-INF/NOTICE.txt",
                "META-INF/*.kotlin_module"
            )
        }
    }
}

// ═══════════════════════════════════════════════════════════
// DEPENDENCIAS
// ═══════════════════════════════════════════════════════════
dependencies {
    // ✅ Biometría - Autenticación por huella dactilar
    implementation("androidx.biometric:biometric:1.1.0")
    
    // ✅ Core de AndroidX - Necesario para compatibilidad
    implementation("androidx.core:core-ktx:1.12.0")
    implementation("androidx.appcompat:appcompat:1.6.1")
    
    // ✅ Location Services - Necesario para GPS (RETO 2)
    implementation("com.google.android.gms:play-services-location:21.0.1")
    
    // ✅ MultiDex - Para apps grandes
    implementation("androidx.multidex:multidex:2.0.1")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}

flutter {
    source = "../.."
}