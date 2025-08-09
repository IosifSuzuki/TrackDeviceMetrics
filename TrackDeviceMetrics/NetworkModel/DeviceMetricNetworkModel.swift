//
//  DeviceMetric.swift
//  TrackDeviceMetrics
//
//  Created by unixlord on 09.08.2025.
//

// Network model
struct DeviceMetricNetworkModel: Encodable {
  let deivceID: String?
  let name: String?
  let batterLevel: Int?
}
