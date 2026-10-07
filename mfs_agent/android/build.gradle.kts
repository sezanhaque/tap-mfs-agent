import com.android.build.gradle.BaseExtension
import com.android.build.gradle.LibraryExtension
import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.tasks.KotlinJvmCompile

group = "com.trustandpay.agentapp"

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.set(newBuildDir)

subprojects {
    // Skip any Flutter plugin in Pub cache (avoids D:/ vs C:/ root mismatch)
//    if (project.projectDir.absolutePath.contains("\\AppData\\Local\\Pub\\Cache\\hosted")) {
//        return@subprojects
//    }

    afterEvaluate {
        // Fix missing namespace in libraries
        if (plugins.hasPlugin("com.android.library")) {
            extensions.configure<LibraryExtension>("android") {
                if (namespace == null) {
                    namespace = group.toString()
                }
            }
        }

        // Android/Kotlin setup
        if (extensions.findByName("android") is BaseExtension) {
            extensions.configure<BaseExtension>("android") {
                compileSdkVersion(36)

                compileOptions {
                    sourceCompatibility = JavaVersion.VERSION_17
                    targetCompatibility = JavaVersion.VERSION_17
                }
            }
        }
    }

    // Kotlin half of the pair above. Registered lazily via configureEach so it is
    // applied when the compile tasks are realized - after every plugin build script
    // and every plugin afterEvaluate block. Plugins that pin themselves to an older
    // target (camera_android_camerax pins 11) cannot overwrite it back.
    tasks.withType<KotlinJvmCompile>().configureEach {
        compilerOptions {
            jvmTarget.set(JvmTarget.JVM_17)
        }
    }
}

// Force Kotlin version
configurations.configureEach {
    resolutionStrategy.eachDependency {
        if (requested.group == "org.jetbrains.kotlin") {
            useVersion("2.2.20")
        }
    }
}

// Redirect subproject build dirs
subprojects {
    val newSubprojectBuildDir = newBuildDir.dir(name)
    layout.buildDirectory.set(newSubprojectBuildDir)
}

subprojects {
    evaluationDependsOn(":app")
}

//gradle.beforeProject {
//    val manifest = project.file("src/main/AndroidManifest.xml")
//    if (manifest.exists() &&
//        project.projectDir.absolutePath.contains("\\AppData\\Local\\Pub\\Cache\\hosted") &&
//        manifest.readText().contains("package=")
//    ) {
//        println("🧹 Cleaning package attribute in ${project.name} manifest")
//        val cleaned = manifest.readText().replace(Regex("""package="[^"]*"""", RegexOption.MULTILINE), "")
//        manifest.writeText(cleaned)
//    }
//}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
