// Copyright 2026 Yandex LLC. All rights reserved.

apply(from = "repositories.gradle.kts")
val projectRepositories: (RepositoryHandler) -> Unit by extra

allprojects {
    repositories {
        projectRepositories(this)
    }
}


val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
