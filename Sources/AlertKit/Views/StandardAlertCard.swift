//
//  StandardAlertCard.swift
//  AlertKit
//

import SwiftUI

/// 标准卡片弹窗：图标 + 标题 + 正文 + 按钮区。
///
/// 外观全部来自主题：容器由 `theme.cardStyle` 决定，图标由 `theme.iconView` 决定，
/// 按钮由 `theme.buttonStyle` 决定，排布由 `theme.cardLayout` 决定。
public struct StandardAlertCard: View {
    public let alert: AlertItem
    public let countdownRemaining: Int?
    public let dismiss: () -> Void

    @Environment(\.alertTheme) private var theme

    public init(alert: AlertItem, countdownRemaining: Int? = nil, dismiss: @escaping () -> Void) {
        self.alert = alert
        self.countdownRemaining = countdownRemaining
        self.dismiss = dismiss
    }

    public var body: some View {
        AlertCardContainer(alert: alert) {
            switch theme.cardLayout {
            case .stacked: stacked
            case .leading: leading
            }
        }
    }

    // MARK: 排布

    private var stacked: some View {
        VStack(spacing: 14) {
            icon
            textBlock(alignment: .center)
            buttons
        }
    }

    private var leading: some View {
        HStack(alignment: .top, spacing: 14) {
            icon
            VStack(alignment: .leading, spacing: 12) {
                textBlock(alignment: .leading)
                buttons
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: 组件

    @ViewBuilder
    private var icon: some View {
        if alert.showsIcon, let view = theme.iconView(for: alert.severity) {
            view
        }
    }

    @ViewBuilder
    private func textBlock(alignment: TextAlignment) -> some View {
        VStack(alignment: alignment == .leading ? .leading : .center, spacing: 6) {
            if let title = alert.title, !title.isEmpty {
                Text(title)
                    .font(theme.titleFont)
                    .foregroundStyle(theme.titleColor)
                    .multilineTextAlignment(alignment)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let message = alert.message, !message.isEmpty {
                Text(message)
                    .font(theme.messageFont)
                    .foregroundStyle(theme.messageColor)
                    .multilineTextAlignment(alignment)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: alignment == .leading ? .leading : .center)
    }

    @ViewBuilder
    private var buttons: some View {
        if !alert.buttons.isEmpty {
            AlertButtonRow(buttons: alert.buttons, countdownRemaining: countdownRemaining) { button in
                button.action?()
                if alert.autoDismissOnButtonTap {
                    dismiss()
                }
            }
        }
    }
}
