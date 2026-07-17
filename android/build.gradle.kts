import com.android.build.api.dsl.LibraryExtension
import org.gradle.api.file.Directory
import org.gradle.api.tasks.Delete

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

/*
 * Forces every Android library module used by Flutter plugins
 * (including file_picker) to compile with Android API 36.
 *
 * Must run in afterEvaluate: plugins such as file_picker hardcode
 * `compileSdk 34` in their own build script body, which executes after
 * a plugins.withId callback and would overwrite the value again.
 */
subprojects {
    val overrideCompileSdk: (Project) -> Unit = { project ->
        project.extensions.findByType(LibraryExtension::class.java)?.let { android ->
            if ((android.compileSdk ?: 0) < 36) {
                android.compileSdk = 36
            }
        }
    }
    // :app is force-evaluated by the evaluationDependsOn(":app") block above,
    // so afterEvaluate cannot be registered on it; apply directly instead.
    if (state.executed) {
        overrideCompileSdk(this)
    } else {
        afterEvaluate { overrideCompileSdk(this) }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}