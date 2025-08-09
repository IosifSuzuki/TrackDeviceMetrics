//
//  ContentViewModel.swift
//  TrackDeviceMetrics
//
//  Created by unixlord on 09.08.2025.
//

import Combine
import Foundation
import UIKit

class ContentViewModel: ObservableObject {
  @Published var batteryLevel: CGFloat = 0
  @Published var batteryState = ""
  @Published var deviceInternalID: String?
  @Published var deviceName = ""
  
  private let deviceMetricsService: IDeviceMetricsService
  private var cancellable: Set<AnyCancellable> = []
  
  init(deviceMetricsService: IDeviceMetricsService) {
    self.deviceMetricsService = deviceMetricsService
    
    updateDeviceMetric()
  }
  
  func trackDeviceMetrics() {
    // Timer that fires every 2 minutes while the app is in the foreground
    Timer
      .publish(every: 2 * 60, on: .main, in: .common)
      .autoconnect()
      .sink { [weak self] value in
        guard UIApplication.shared.applicationState == .active else { return }
        
        self?.deviceMetricsService.track()
        self?.updateDeviceMetric()
      }
      .store(in: &cancellable)
  }
  
  func updateDeviceMetric() {
    let deviceMetric = self.deviceMetricsService.generateDeviceMetric()
    
    batteryLevel = CGFloat(deviceMetric.batteryLevel)
    batteryState = deviceMetric.batteryLevelString
    deviceInternalID = deviceMetric.id?.uuidString
    deviceName = deviceMetric.name
  }
}
