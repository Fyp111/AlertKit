//
//  ToastView.swift
//  AlertKit
//

import SwiftUI

/// 轻提示：胶囊浮层，不拦截触摸（对应参考实现的 `tip` 类型）。
public struct ToastView: View {
    public let alert: AlertItem

    @Environment(\.alertTheme) private var theme

    public init(alert: AlertItem) {
        self.alert = alert
    }

    public var body: some View {
        HStack(spacing: 8) {
            if alert.showsIcon, let view = theme.toastIcon(for: alert.severity) {
                view
            }
            if let message = alert.message, !message.isEmpty {
                Text(message)
                    .font(theme.toastFont)
                    .foregroundStyle(theme.toastForeground)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
            }
        }
        .padding(theme.toastPadding)
        .background(theme.toastBackground)
        .clipShape(RoundedRectangle(cornerRadius: theme.toastCornerRadius, style: .continuous))
        .shadow(
            color: theme.toastShadowColor,
            radius: theme.toastShadowRadius,
            x: 0,
            y: theme.toastShadowY
        )
    }
}
