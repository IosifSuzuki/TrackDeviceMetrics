//
//  ContentView.swift
//  TrackDeviceMetrics
//
//  Created by unixlord on 09.08.2025.
//

import SwiftUI

struct ContentView: View {
  @ObservedObject var viewModel: ContentViewModel
  
  var body: some View {
    GeometryReader { geometry in
      let halfSize = min(geometry.size.width, geometry.size.height) / 2
      let spacing: CGFloat = 10
      VStack {
        HStack(alignment: .center, spacing: spacing) {
          ZStack {
            ArcShape(
              startAngle: .degrees(0),
              endAngle: .degrees(360)
            )
            .trim(from: 0, to: viewModel.batteryLevel)
            .stroke(
              style: StrokeStyle(
                lineWidth: 10,
                lineCap: .round
              )
            )
            .foregroundStyle(
              batteryLevelColor(for: viewModel.batteryLevel)
            )
            .animation(
              .easeInOut(duration: 0.7),
              value: viewModel.batteryLevel
            )
            .frame(
              width: halfSize - spacing / 2,
              height: halfSize - spacing / 2
            )
            .padding(5)
            Text(viewModel.batteryState)
              .fancyTextStyle(size: 20, weight: .bold)
          }
          VStack(alignment: .leading, spacing: 10) {
            Text(viewModel.deviceName)
              .fancyTextStyle(size: 16, weight: .bold)
            if let deviceInternalID = viewModel.deviceInternalID {
              Text(deviceInternalID)
                .fancyTextStyle(size: 12, weight: .regular)
            }
          }
        }
      }
      .padding()
      .background(
        RoundedRectangle(cornerRadius: 12, style: .continuous)
          .fill(.regularMaterial)
          .shadow(
            color: Color.black.opacity(0.1),
            radius: 4,
            x: 0,
            y: 2
          )
          .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                  .stroke(
                    Color.gray.opacity(0.3),
                    lineWidth: 1
                  )
              )
      )
    }
    .onAppear(perform: {
      viewModel.trackDeviceMetrics()
    })
    .padding()
  }
  
  private func batteryLevelColor(for level: CGFloat) -> Color {
    switch level {
    case 0.8...1.0:
      return .green
    case 0.3..<0.8:
      return .yellow
    case 0..<0.3:
      return .red
    default:
      return .gray
    }
  }
}

#Preview {
  class MockDeviceMetricsService: IDeviceMetricsService {
    func configure() {
      
    }
    
    func track() {
      
    }
    
    func generateDeviceMetric() -> DeviceMetric {
      return DeviceMetric(
        id: UUID(),
        name: "Petkanych's iPhone",
        batteryLevel: 0.9
      )
    }
  }
  
  let viewModel = ContentViewModel(
    deviceMetricsService: MockDeviceMetricsService()
  )
  return ContentView(viewModel: viewModel)
}
