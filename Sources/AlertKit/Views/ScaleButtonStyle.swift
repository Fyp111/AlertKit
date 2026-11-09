//
//  ScaleButtonStyle.swift
//  AlertKit
//

import SwiftUI

/// 按压缩放效果（沿用参考实现的交互手感）。
public struct AlertScaleButtonStyle: ButtonStyle {
    public var pressedScale: CGFloat = 0.95

    public init(pressedScale: CGFloat = 0.95) {
        self.pressedScale = pressedScale
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}
