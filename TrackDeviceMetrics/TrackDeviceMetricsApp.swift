//
//  TrackDeviceMetricsApp.swift
//  TrackDeviceMetrics
//
//  Created by unixlord on 09.08.2025.
//

import SwiftUI

@main
struct TrackDeviceMetricsApp: App {
  let deviceMetricService: DeviceMetricsService
  @StateObject var contentViewModel: ContentViewModel
  
  init() {
    let service = DeviceMetricsService()
    service.configure()
    deviceMetricService = service
    _contentViewModel = StateObject(wrappedValue: ContentViewModel(deviceMetricsService: service))
  }
  
  var body: some Scene {
    WindowGroup {
      ContentView(viewModel: contentViewModel)
    }
  }
}
