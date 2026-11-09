//
//  AlertTheme.swift
//  AlertKit
//

import SwiftUI

/// 主题：所有视觉参数集中于此，宿主 App 一处配置全局生效。
///
/// 相对参考实现的变化：颜色不再硬编码为 App 私有的 `Color.greenColor` 等扩展，
/// 也不需要 `alert_bg` 等图片资源，移植到任何工程都不用改一行样式代码；
/// 需要 App 专属视觉时，换一个 `AlertTheme` 实例即可。
public struct AlertTheme {
    // MARK: 语义色

    public var successColor: Color
    public var failureColor: Color
    public var warningColor: Color
    public var infoColor: Color
    public var neutralColor: Color

    /// 各语义级别的强调色（可整体替换映射）。
    public var severityColorProvider: (AlertSeverity) -> Color

    /// 各语义级别的 SF Symbol 图标名；返回 nil 则不显示图标。
    public var iconProvider: (AlertSeverity) -> String?

    // MARK: 卡片弹窗

    public var cardBackground: Color
    public var cardCornerRadius: CGFloat
    public var cardPadding: CGFloat
    public var cardMaxWidth: CGFloat
    public var cardShadowColor: Color
    public var cardShadowRadius: CGFloat
    public var scrimOpacity: Double

    public var titleFont: Font
    public var titleColor: Color
    public var messageFont: Font
    public var messageColor: Color

    // MARK: 按钮

    public var buttonFont: Font
    public var buttonHeight: CGFloat
    public var buttonCornerRadius: CGFloat
    public var buttonSpacing: CGFloat
    public var buttonRoleFill: (AlertButton.Role) -> Color
    public var buttonRoleForeground: (AlertButton.Role) -> Color
    public var buttonRoleBorder: (AlertButton.Role) -> (color: Color, width: CGFloat)

    // MARK: 输入框

    public var inputFieldFill: Color
    public var inputFieldHeight: CGFloat
    public var inputFieldCornerRadius: CGFloat

    // MARK: Toast

    public var toastBackground: Color
    public var toastForeground: Color
    public var toastFont: Font
    public var toastCornerRadius: CGFloat
    public var toastPadding: EdgeInsets

    // MARK: Loading

    public var loadingBackground: Color
    public var loadingForeground: Color
    public var loadingFont: Font
    public var loadingCornerRadius: CGFloat

    // MARK: 形状与阴影细节

    /// 卡片圆角风格：`.continuous`（推荐，iOS 风格）或 `.circular`。
    public var cardCornerStyle: RoundedCornerStyle = .continuous
    /// 卡片阴影纵向偏移。
    public var cardShadowY: CGFloat = 6
    /// 图标尺寸（默认图标视图使用；自定义 `iconView` 可忽略）。
    public var iconSize: CGFloat = 36
    /// Loading 遮罩透明度。
    public var loadingScrimOpacity: Double = 0.15
    /// Toast 阴影。
    public var toastShadowColor: Color = .black.opacity(0.12)
    public var toastShadowRadius: CGFloat = 10
    public var toastShadowY: CGFloat = 4
    /// 输入框文字字体。
    public var inputFieldFont: Font = .body
    /// 同一字体的 UIKit 字号。
    ///
    /// SwiftUI 的 `Font` 取不回 `UIFont`，而「打开即选中某段文字」需要
    /// UIKit 的 `selectedTextRange`（`TextField(text:selection:)` 要 iOS 18），
    /// 所以那条路径单独要一个字号。改 `inputFieldFont` 时请一并改这里。
    public var inputFieldFontSize: CGFloat = 17

    // MARK: 外观扩展点（整块可替换）

    /// 卡片容器外观：背景 / 圆角 / 描边 / 阴影 / 内边距全部由它决定。
    public var cardStyle: AnyAlertCardStyle = AnyAlertCardStyle(PlainAlertCardStyle())

    /// 按钮外观。
    public var buttonStyle: AnyAlertButtonStyle = AnyAlertButtonStyle(DefaultAlertButtonStyle())

    /// 语义图标的完整视图。返回 nil 表示该级别不显示图标。
    /// 默认按 `iconProvider` 的 SF Symbol 渲染；换成渐变徽标 / 插图 / 图片都可以。
    public var iconView: (AlertSeverity, AlertTheme) -> AnyView? = AlertTheme.defaultIconView

    /// Toast 专用的图标视图；nil 时回退到 `iconView`。
    /// 卡片里的大徽标放进胶囊会过大，可用它单独给小号图标。
    public var toastIconView: ((AlertSeverity, AlertTheme) -> AnyView?)? = nil

    /// 卡片内容排布。
    public var cardLayout: AlertCardLayout = .stacked

    /// 按钮排布规则。
    public var buttonLayout: AlertButtonLayout = .automatic

    /// 遮罩样式。
    public var scrim: AlertScrim = .dim

    /// 按钮的渐变填充；返回 nil 时使用 `buttonRoleFill` 的纯色。
    public var buttonRoleFillGradient: (AlertButton.Role) -> LinearGradient? = { _ in nil }

    public init(
        successColor: Color = .green,
        failureColor: Color = .red,
        warningColor: Color = .orange,
        infoColor: Color = .blue,
        neutralColor: Color = .gray,
        severityColorProvider: ((AlertSeverity) -> Color)? = nil,
        iconProvider: ((AlertSeverity) -> String?)? = nil,
        cardBackground: Color = AlertTheme.systemBackground,
        cardCornerRadius: CGFloat = 16,
        cardPadding: CGFloat = 24,
        cardMaxWidth: CGFloat = 320,
        cardShadowColor: Color = .black.opacity(0.15),
        cardShadowRadius: CGFloat = 16,
        scrimOpacity: Double = 0.25,
        titleFont: Font = .system(size: 17, weight: .semibold),
        titleColor: Color = .primary,
        messageFont: Font = .subheadline,
        messageColor: Color = .secondary,
        buttonFont: Font = .system(size: 16, weight: .medium),
        buttonHeight: CGFloat = 44,
        buttonCornerRadius: CGFloat = 22,
        buttonSpacing: CGFloat = 12,
        buttonRoleFill: ((AlertButton.Role) -> Color)? = nil,
        buttonRoleForeground: ((AlertButton.Role) -> Color)? = nil,
        buttonRoleBorder: ((AlertButton.Role) -> (color: Color, width: CGFloat))? = nil,
        toastBackground: Color = Color.black.opacity(0.78),
        toastForeground: Color = .white,
        toastFont: Font = .subheadline,
        toastCornerRadius: CGFloat = 20,
        toastPadding: EdgeInsets = EdgeInsets(top: 10, leading: 18, bottom: 10, trailing: 18),
        inputFieldFill: Color = Color.primary.opacity(0.06),
        inputFieldHeight: CGFloat = 40,
        inputFieldCornerRadius: CGFloat = 10,
        loadingBackground: Color = Color.black.opacity(0.78),
        loadingForeground: Color = .white,
        loadingFont: Font = .subheadline,
        loadingCornerRadius: CGFloat = 14
    ) {
        self.successColor = successColor
        self.failureColor = failureColor
        self.warningColor = warningColor
        self.infoColor = infoColor
        self.neutralColor = neutralColor
        self.severityColorProvider = severityColorProvider ?? { severity in
            switch severity {
            case .success: return successColor
            case .failure: return failureColor
            case .warning: return warningColor
            case .info: return infoColor
            case .neutral: return neutralColor
            }
        }
        self.iconProvider = iconProvider ?? { severity in
            switch severity {
            case .success: return "checkmark.circle.fill"
            case .failure: return "xmark.circle.fill"
            case .warning: return "exclamationmark.triangle.fill"
            case .info: return "info.circle.fill"
            case .neutral: return nil
            }
        }
        self.cardBackground = cardBackground
        self.cardCornerRadius = cardCornerRadius
        self.cardPadding = cardPadding
        self.cardMaxWidth = cardMaxWidth
        self.cardShadowColor = cardShadowColor
        self.cardShadowRadius = cardShadowRadius
        self.scrimOpacity = scrimOpacity
        self.titleFont = titleFont
        self.titleColor = titleColor
        self.messageFont = messageFont
        self.messageColor = messageColor
        self.buttonFont = buttonFont
        self.buttonHeight = buttonHeight
        self.buttonCornerRadius = buttonCornerRadius
        self.buttonSpacing = buttonSpacing
        self.buttonRoleFill = buttonRoleFill ?? { role in
            switch role {
            case .primary: return infoColor
            case .secondary: return cardBackground
            case .destructive: return failureColor
            }
        }
        self.buttonRoleForeground = buttonRoleForeground ?? { role in
            switch role {
            case .primary, .destructive: return .white
            case .secondary: return infoColor
            }
        }
        self.buttonRoleBorder = buttonRoleBorder ?? { role in
            switch role {
            case .secondary: return (infoColor.opacity(0.4), 1)
            default: return (.clear, 0)
            }
        }
        self.toastBackground = toastBackground
        self.toastForeground = toastForeground
        self.toastFont = toastFont
        self.toastCornerRadius = toastCornerRadius
        self.toastPadding = toastPadding
        self.inputFieldFill = inputFieldFill
        self.inputFieldHeight = inputFieldHeight
        self.inputFieldCornerRadius = inputFieldCornerRadius
        self.loadingBackground = loadingBackground
        self.loadingForeground = loadingForeground
        self.loadingFont = loadingFont
        self.loadingCornerRadius = loadingCornerRadius
    }

    /// 标准主题。
    public static let standard = AlertTheme()

    // MARK: - 便捷查询

    public func color(for severity: AlertSeverity) -> Color {
        severityColorProvider(severity)
    }

    public func icon(for severity: AlertSeverity) -> String? {
        iconProvider(severity)
    }

    /// 语义图标的实际视图（自定义 `iconView` 优先）。
    public func iconView(for severity: AlertSeverity) -> AnyView? {
        iconView(severity, self)
    }

    /// Toast 使用的图标视图（`toastIconView` 优先，否则回退 `iconView`）。
    public func toastIcon(for severity: AlertSeverity) -> AnyView? {
        if let toastIconView {
            return toastIconView(severity, self)
        }
        return iconView(for: severity)
    }

    /// 默认图标：按 `iconProvider` 的 SF Symbol 渲染，颜色取语义色。
    public static let defaultIconView: (AlertSeverity, AlertTheme) -> AnyView? = { severity, theme in
        guard let symbol = theme.icon(for: severity) else { return nil }
        return AnyView(
            Image(systemName: symbol)
                .font(.system(size: theme.iconSize, weight: .regular))
                .foregroundStyle(theme.color(for: severity))
        )
    }

    /// 链式改写：`AlertTheme.standard.with { $0.cardCornerRadius = 12 }`。
    /// 用它拼品牌主题比逐个 init 参数可读得多，也不会被 init 签名变化影响。
    public func with(_ configure: (inout AlertTheme) -> Void) -> AlertTheme {
        var copy = self
        configure(&copy)
        return copy
    }

    /// 跨平台系统底色（浅色/深色模式自适应）。
    public static var systemBackground: Color {
        #if canImport(UIKit)
        return Color(UIColor.systemBackground)
        #elseif canImport(AppKit)
        return Color(NSColor.windowBackgroundColor)
        #else
        return Color.white
        #endif
    }
}
