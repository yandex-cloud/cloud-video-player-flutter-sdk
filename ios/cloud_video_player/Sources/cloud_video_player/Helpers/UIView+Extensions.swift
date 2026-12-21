// Copyright 2026 Yandex LLC. All rights reserved.

import UIKit

extension UIView {
  func fill(_ superView: UIView) {
    guard superview == nil else { return }
    superView.addSubview(self)
    NSLayoutConstraint.activate([
      topAnchor.constraint(equalTo: superView.topAnchor),
      leadingAnchor.constraint(equalTo: superView.leadingAnchor),
      bottomAnchor.constraint(equalTo: superView.bottomAnchor),
      trailingAnchor.constraint(equalTo: superView.trailingAnchor)
    ])
  }
}
