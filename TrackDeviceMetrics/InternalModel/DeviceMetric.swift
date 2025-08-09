//
//  DeviceMetric.swift
//  TrackDeviceMetrics
//
//  Created by unixlord on 09.08.2025.
//
import Foundation

// Internal model
struct DeviceMetric {
  let id: UUID?
  let name: String
  let batteryLevel: Float
  
  var batteryLevelString: String {
    String(format: "%.1f%%", batteryLevel * 100)
  }
}
