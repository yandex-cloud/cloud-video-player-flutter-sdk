// Copyright 2026 Yandex LLC. All rights reserved.

import Flutter
import UIKit

final class EmptyView: NSObject, FlutterPlatformView {
  private let container = UIView()

  func view() -> UIView {
    return container
  }
}
