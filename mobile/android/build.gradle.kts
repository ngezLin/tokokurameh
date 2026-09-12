allprojects {
    repositories {
        google()
        mavenCentral()
    }
    repositories.whenObjectAdded {
        if (this is org.gradle.api.artifacts.repositories.MavenArtifactRepository &&
            url.toString().contains("jcenter")
        ) {
            repositories.remove(this)
        }
    }
    configurations.all {
        resolutionStrategy {
            force("androidx.test:runner:1.5.2")
            force("androidx.test:rules:1.5.0")
            force("androidx.test:core:1.5.0")
        }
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
