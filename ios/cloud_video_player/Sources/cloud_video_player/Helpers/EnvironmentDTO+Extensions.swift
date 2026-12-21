// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Foundation

extension EnvironmentDTO {
  var asEnvironment: Environment {
    Environment.set(telemetryEndpoint: telemetryEndpoint?.asQuasiEndpoint)
    let from = From(raw: from)
    let provider = AnyClientInfoProvider(id: userId)
    let configuration = Configuration(from: from, clientInfoProvider: provider)
    return Environment(configuration: configuration)
  }
}

extension TelemetryEndpointDTO {
  var asQuasiEndpoint: QuasiEndpoint? {
    guard let endpointURL = URL(string: url) else { 
      return nil 
    }
    return QuasiEndpoint(url: endpointURL, httpMethod: method, httpHeaders: headers)
  }
}

struct AnyClientInfoProvider: ClientInfoProvider {
  private let id: String

  init?(id: String?) {
    guard let id else { return nil }
    self.id = id
  }

  func userId() -> ClientUserId? {
    ClientUserId(raw: id)
  }
}
