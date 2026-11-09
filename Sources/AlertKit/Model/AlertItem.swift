//
//  AlertItem.swift
//  AlertKit
//

import SwiftUI

/// 一次弹窗请求的完整描述。
public struct AlertItem: Identifiable {
    public let id = UUID()

    /// 标题（Toast 通常为 nil）。
    public var title: String?
    /// 正文。
    public var message: String?
    /// 语义级别（决定默认图标与强调色）。
    public var severity: AlertSeverity
    /// 呈现形态。
    public var presentation: AlertPresentation
    /// 按钮组（Toast / Loading 通常为空）。
    public var buttons: [AlertButton]
    /// 停靠位置。
    public var position: AlertPosition
    /// 自动关闭时长；`nil` 表示不自动关闭（Toast 会使用 AlertCenter 的默认时长）。
    public var duration: TimeInterval?
    /// 点击遮罩是否可关闭（卡片弹窗生效）。
    public var dismissOnTapOutside: Bool
    /// 是否拦截触摸（Toast 为 false，点击穿透到下层页面）。
    public var blocksInteraction: Bool
    /// 是否显示语义图标。
    public var showsIcon: Bool
    /// 点击任意按钮后是否自动关闭。
    public var autoDismissOnButtonTap: Bool

    public init(
        title: String? = nil,
        message: String? = nil,
        severity: AlertSeverity = .neutral,
        presentation: AlertPresentation = .card,
        buttons: [AlertButton] = [],
        position: AlertPosition = .center,
        duration: TimeInterval? = nil,
        dismissOnTapOutside: Bool = true,
        blocksInteraction: Bool = true,
        showsIcon: Bool = true,
        autoDismissOnButtonTap: Bool = true
    ) {
        self.title = title
        self.message = message
        self.severity = severity
        self.presentation = presentation
        self.buttons = buttons
        self.position = position
        self.duration = duration
        self.dismissOnTapOutside = dismissOnTapOutside
        self.blocksInteraction = blocksInteraction
        self.showsIcon = showsIcon
        self.autoDismissOnButtonTap = autoDismissOnButtonTap
    }
}

// MARK: - 便捷构造

public extension AlertItem {
    /// Toast 轻提示（不拦截触摸、自动消失）。
    static func toast(
        _ message: String,
        severity: AlertSeverity = .neutral,
        position: AlertPosition = .top,
        duration: TimeInterval? = nil
    ) -> AlertItem {
        AlertItem(
            message: message,
            severity: severity,
            presentation: .toast,
            position: position,
            duration: duration,
            dismissOnTapOutside: false,
            blocksInteraction: false,
            showsIcon: severity != .neutral
        )
    }

    /// 加载中弹窗（拦截触摸，需手动关闭）。
    static func loading(_ message: String? = nil) -> AlertItem {
        AlertItem(
            message: message,
            severity: .neutral,
            presentation: .loading,
            dismissOnTapOutside: false,
            showsIcon: false
        )
    }

    /// 标准卡片弹窗。
    static func card(
        title: String? = nil,
        message: String? = nil,
        severity: AlertSeverity = .neutral,
        buttons: [AlertButton] = [.confirm()],
        position: AlertPosition = .center
    ) -> AlertItem {
        AlertItem(
            title: title,
            message: message,
            severity: severity,
            presentation: .card,
            buttons: buttons
        )
    }

    /// 完全自定义内容的弹窗。
    static func custom(
        _ content: AnyAlertContent,
        position: AlertPosition = .center,
        duration: TimeInterval? = nil,
        dismissOnTapOutside: Bool = true,
        blocksInteraction: Bool = true
    ) -> AlertItem {
        AlertItem(
            presentation: .custom(content),
            position: position,
            duration: duration,
            dismissOnTapOutside: dismissOnTapOutside,
            blocksInteraction: blocksInteraction,
            showsIcon: false
        )
    }

    /// 输入框弹窗（重命名 / 新建命名 / 密码输入等）。
    ///
    /// - Parameters:
    ///   - fields: 输入字段（第一个自动聚焦，回车等同点主要按钮）。
    ///   - buttons: 默认「确定（primary）+ 取消（secondary）」。
    ///   - dismissOnTapOutside: 默认 false——与系统输入弹窗一致，
    ///     避免输入到一半误触遮罩丢内容。
    static func input(
        title: String? = nil,
        message: String? = nil,
        fields: [AlertInputField],
        buttons: [AlertButton] = [.confirm(), .cancel()],
        position: AlertPosition = .center,
        duration: TimeInterval? = nil,
        dismissOnTapOutside: Bool = false
    ) -> AlertItem {
        AlertItem(
            title: title,
            message: message,
            severity: .neutral,
            presentation: .custom(AnyAlertContent(AlertInputContent(fields: fields))),
            buttons: buttons,
            position: position,
            duration: duration,
            dismissOnTapOutside: dismissOnTapOutside,
            showsIcon: false
        )
    }
}
