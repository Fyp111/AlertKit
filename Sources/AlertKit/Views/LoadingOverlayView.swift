//
//  LoadingOverlayView.swift
//  AlertKit
//

import SwiftUI

/// 加载中浮层：转圈 + 可选文案，拦截触摸。
public struct LoadingOverlayView: View {
    public let alert: AlertItem

    @Environment(\.alertTheme) private var theme

    public init(alert: AlertItem) {
        self.alert = alert
    }

    public var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(theme.loadingForeground)
            if let message = alert.message, !message.isEmpty {
                Text(message)
                    .font(theme.loadingFont)
                    .foregroundStyle(theme.loadingForeground)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
            }
        }
        .padding(28)
        .background(
            RoundedRectangle(cornerRadius: theme.loadingCornerRadius, style: .continuous)
                .fill(theme.loadingBackground)
                .shadow(color: theme.cardShadowColor, radius: theme.cardShadowRadius, y: theme.cardShadowY)
        )
    }
}
