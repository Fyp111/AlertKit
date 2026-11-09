//
//  AlertButtonStyle.swift
//  AlertKit
//
//  按钮外观的扩展点。
//

import SwiftUI

/// 按钮渲染的输入参数。
public struct AlertButtonConfiguration {
    /// 原始按钮模型。
    public let button: AlertButton
    /// 已处理倒计时的显示文案。
    public let title: String
    public let role: AlertButton.Role
    /// 倒计时未结束时为 false。
    public let isEnabled: Bool
    public let theme: AlertTheme
    public let action: () -> Void

    public init(
        button: AlertButton,
        title: String,
        role: AlertButton.Role,
        isEnabled: Bool,
        theme: AlertTheme,
        action: @escaping () -> Void
    ) {
        self.button = button
        self.title = title
        self.role = role
        self.isEnabled = isEnabled
        self.theme = theme
        self.action = action
    }
}

/// 按钮外观。默认 `DefaultAlertButtonStyle`：实心 / 描边圆角按钮。
///
/// 需要「纯文字按钮」「胶囊按钮」「渐变按钮」「带图标的按钮」时，
/// 实现这个协议整体替换即可：
///
///     struct PillButtons: AlertButtonStyle {
///         func makeBody(configuration c: AlertButtonConfiguration) -> some View {
///             Button(c.title) { c.action() }
///                 .buttonStyle(.borderedProminent)
///         }
///     }
public protocol AlertButtonStyle {
    associatedtype Body: View
    @ViewBuilder func makeBody(configuration: AlertButtonConfiguration) -> Body
}

/// 类型擦除后的按钮样式，用于放进 `AlertTheme`。
public struct AnyAlertButtonStyle: AlertButtonStyle {
    private let render: (AlertButtonConfiguration) -> AnyView

    public init<S: AlertButtonStyle>(_ style: S) {
        render = { AnyView(style.makeBody(configuration: $0)) }
    }

    public init<V: View>(@ViewBuilder _ build: @escaping (AlertButtonConfiguration) -> V) {
        render = { AnyView(build($0)) }
    }

    public func makeBody(configuration: AlertButtonConfiguration) -> some View {
        render(configuration)
    }
}

/// 默认按钮：按 role 取填充 / 前景 / 描边，支持渐变填充与倒计时禁用态。
public struct DefaultAlertButtonStyle: AlertButtonStyle {
    public init() {}

    public func makeBody(configuration c: AlertButtonConfiguration) -> some View {
        let theme = c.theme
        let shape = RoundedRectangle(cornerRadius: theme.buttonCornerRadius, style: .continuous)
        let border = theme.buttonRoleBorder(c.role)

        return Button(action: c.action) {
            Text(c.title)
                .font(theme.buttonFont)
                .foregroundStyle(theme.buttonRoleForeground(c.role))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: theme.buttonHeight)
                .background {
                    if let gradient = theme.buttonRoleFillGradient(c.role) {
                        shape.fill(gradient)
                    } else {
                        shape.fill(theme.buttonRoleFill(c.role))
                    }
                }
                .overlay {
                    if border.width > 0 {
                        shape.stroke(border.color, lineWidth: border.width)
                    }
                }
                .contentShape(shape)
        }
        .buttonStyle(AlertScaleButtonStyle())
        .disabled(!c.isEnabled)
        .opacity(c.isEnabled ? 1 : 0.45)
    }
}
