//
//  FancyTextModifier.swift
//  TrackDeviceMetrics
//
//  Created by unixlord on 09.08.2025.
//

import SwiftUI

struct FancyTextModifier: ViewModifier {
  let size: CGFloat
  let weight: Font.Weight
  func body(content: Content) -> some View {
    content
      .font(
        .system(size: size, weight: weight, design: .rounded)
      )
  }
}

extension View {
  func fancyTextStyle(size: CGFloat, weight: Font.Weight) -> some View {
    modifier(
      FancyTextModifier(size: size, weight: weight)
    )
  }
}
