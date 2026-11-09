//
//  AlertCardStyle.swift
//  AlertKit
//
//  卡片容器外观的扩展点。
//

import SwiftUI

/// 卡片外观的输入参数。
///
/// `content` 是已经排好版的「图标 + 文案 + 按钮」或自定义内容（不含内外边距），
/// 样式实现负责给它套上背景、圆角、描边、阴影、内边距和最大宽度。
public struct AlertCardConfiguration {
    /// 待包裹的内容。
    public let content: AnyView
    /// 当前弹窗（自定义内容里可能为 nil）。
    public let alert: AlertItem?
    /// 正在使用的主题（读取颜色、字号、内边距等）。
    public let theme: AlertTheme

    public init(content: AnyView, alert: AlertItem?, theme: AlertTheme) {
        self.content = content
        self.alert = alert
        self.theme = theme
    }
}

/// 卡片容器外观。
///
/// 默认实现是 `PlainAlertCardStyle`（圆角矩形 + 阴影）。
/// 需要品牌化时实现这个协议即可接管全部外观：渐变卡、毛玻璃、异形背景、
/// 带顶部色条 / 角标 / 插画的卡片……内容布局与交互仍由 AlertKit 负责。
///
///     struct GlassCard: AlertCardStyle {
///         func makeBody(configuration: AlertCardConfiguration) -> some View {
///             configuration.content
///                 .padding(24)
///                 .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
///         }
///     }
public protocol AlertCardStyle {
    associatedtype Body: View
    @ViewBuilder func makeBody(configuration: AlertCardConfiguration) -> Body
}

/// 类型擦除后的卡片样式，用于放进 `AlertTheme`。
public struct AnyAlertCardStyle: AlertCardStyle {
    private let render: (AlertCardConfiguration) -> AnyView

    public init<S: AlertCardStyle>(_ style: S) {
        render = { AnyView(style.makeBody(configuration: $0)) }
    }

    /// 用闭包直接定义样式（不需要为一次性外观新建类型）。
    public init<V: View>(@ViewBuilder _ build: @escaping (AlertCardConfiguration) -> V) {
        render = { AnyView(build($0)) }
    }

    public func makeBody(configuration: AlertCardConfiguration) -> some View {
        render(configuration)
    }
}

/// 默认卡片：主题色背景 + 连续圆角 + 柔和阴影。
public struct PlainAlertCardStyle: AlertCardStyle {
    public init() {}

    public func makeBody(configuration: AlertCardConfiguration) -> some View {
        let theme = configuration.theme
        let shape = RoundedRectangle(
            cornerRadius: theme.cardCornerRadius,
            style: theme.cardCornerStyle
        )

        return configuration.content
            .padding(theme.cardPadding)
            .frame(maxWidth: theme.cardMaxWidth)
            .background(
                shape
                    .fill(theme.cardBackground)
                    .shadow(
                        color: theme.cardShadowColor,
                        radius: theme.cardShadowRadius,
                        x: 0,
                        y: theme.cardShadowY
                    )
            )
    }
}

/// 把内容包进当前主题的卡片样式里。
///
/// 自定义内容（`AlertContentProvider`）复用它即可自动跟随宿主的卡片外观：
///
///     AlertCardContainer(alert: context.alert) { MyContent() }
public struct AlertCardContainer<Content: View>: View {
    private let alert: AlertItem?
    private let content: Content

    @Environment(\.alertTheme) private var theme

    public init(alert: AlertItem? = nil, @ViewBuilder content: () -> Content) {
        self.alert = alert
        self.content = content()
    }

    public var body: some View {
        theme.cardStyle.makeBody(
            configuration: AlertCardConfiguration(
                content: AnyView(content),
                alert: alert,
                theme: theme
            )
        )
    }
}
