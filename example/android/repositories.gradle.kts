// Copyright 2026 Yandex LLC. All rights reserved.

val projectRepositories by extra(
    { repositoryHandler: org.gradle.api.artifacts.dsl.RepositoryHandler ->
        repositoryHandler.run {
            google()
            mavenCentral()
        }
    },
)
