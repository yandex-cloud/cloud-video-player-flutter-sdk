// swift-tools-version: 5.10
// The swift-tools-version declares the minimum version of Swift required to build this package.

// Copyright 2026 Yandex LLC. All rights reserved.

import PackageDescription

let package = Package(
  name: "cloud_video_player",
  platforms: [
    .iOS("15.0")
  ],
  products: [
    .library(name: "cloud-video-player", targets: ["cloud_video_player"])
  ],
  dependencies: [
    .package(url: "https://github.com/yandex-cloud/cloud-video-player-ios-sdk", exact: "0.1.7")
  ],
  targets: [
    .target(
      name: "cloud_video_player",
      dependencies: [
        .product(name: "CloudVideoPlayer", package: "cloud-video-player-ios-sdk"),
        .product(name: "CloudVideoPlayerUI", package: "cloud-video-player-ios-sdk")
      ])
  ]
)
