// Copyright 2026 Yandex LLC. All rights reserved.

rootProject.name = "cloud_video_player"
dependencyResolutionManagement {
    repositories {
        apply(from = "repositories.gradle.kts")
        val projectRepositories: (RepositoryHandler) -> Unit by extra
        projectRepositories(this)
    }
}

pluginManagement {
    repositories {
        apply(from = "repositories.gradle.kts")
        val projectRepositories: (RepositoryHandler) -> Unit by extra
        projectRepositories(this)
    }
}
