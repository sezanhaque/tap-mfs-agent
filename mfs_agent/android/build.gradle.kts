import com.android.build.gradle.BaseExtension
import com.android.build.gradle.LibraryExtension
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

group = "com.trustandpay.agentapp"

allprojects {
    repositories {
        google()
        mavenCentral()
    }

    plugins.withId("org.jetbrains.kotlin.android") {
        extensions.configure<org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension> {
            compilerOptions {
                jvmTarget.set(JvmTarget.JVM_17)
            }
        }
    }
}

val newBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.set(newBuildDir)

subprojects {
    // Skip any Flutter plugin in Pub cache (avoids D:/ vs C:/ root mismatch)
    if (project.projectDir.absolutePath.contains("\\AppData\\Local\\Pub\\Cache\\hosted")) {
        return@subprojects
    }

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

gradle.beforeProject {
    val manifest = project.file("src/main/AndroidManifest.xml")
    if (manifest.exists() &&
        project.projectDir.absolutePath.contains("\\AppData\\Local\\Pub\\Cache\\hosted") &&
        manifest.readText().contains("package=")
    ) {
        println("🧹 Cleaning package attribute in ${project.name} manifest")
        val cleaned = manifest.readText().replace(Regex("""package="[^"]*"""", RegexOption.MULTILINE), "")
        manifest.writeText(cleaned)
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
