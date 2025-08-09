//
//  ArcShape.swift
//  TrackDeviceMetrics
//
//  Created by unixlord on 09.08.2025.
//

import SwiftUI

struct ArcShape: Shape {
    var startAngle: Angle
    var endAngle: Angle
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: min(rect.width, rect.height) / 2,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false 
        )
        return path
    }
}

#Preview {
  ArcShape(
    startAngle: .degrees(180),
    endAngle: .degrees(0)
  )
  .trim(from: 0, to: 0.5)
  .stroke(
    style: StrokeStyle(
      lineWidth: 10,
      lineCap: .round
    )
  )
  .padding(5)
  .foregroundColor(.red)
  .animation(.easeInOut(duration: 0.7), value: 0.5)
  .padding()
}
