//
//  AlertButton.swift
//  AlertKit
//

import SwiftUI

/// 弹窗按钮模型。
///
/// 相对参考实现的变化：
/// - 用 struct + `role` 替代带关联值的 `AlertButtonRole` 枚举，任意组合不再受
///   `single/double` 两种布局限制（三个及以上按钮自动横向均分）。
/// - 倒计时是按钮的一个可选属性，而不是一种角色。
public struct AlertButton: Identifiable {
    public enum Role: String, CaseIterable, Hashable, Sendable {
        /// 主要操作：主题强调色填充。
        case primary
        /// 次要操作：描边样式。
        case secondary
        /// 危险操作：红色填充。
        case destructive
    }

    public var id = UUID()
    public var title: String
    public var role: Role

    /// 是否是「取消 / 稍后」这类**退出**按钮。
    /// 横排时渲染层会把它固定在最左（见 `AlertButton.horizontalOrder`），
    /// 调用点只管按「先写主操作、最后写取消」声明，不用操心左右。
    public var isCancel: Bool

    /// 倒计时秒数。`nil` 表示普通按钮；`> 0` 时按钮先禁用，倒数到 0 后可点。
    public var countdown: Int?

    /// 倒计时期间的标题格式，`%d` 会被替换为剩余秒数，如 "跳过 (%ds)"。
    public var countdownFormat: String

    /// 倒计时期间是否仍然允许点击（默认禁用）。
    public var enabledDuringCountdown: Bool

    public var action: (() -> Void)?

    public init(
        title: String,
        role: Role = .primary,
        countdown: Int? = nil,
        countdownFormat: String = "%ds",
        enabledDuringCountdown: Bool = false,
        isCancel: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.role = role
        self.countdown = countdown
        self.countdownFormat = countdownFormat
        self.enabledDuringCountdown = enabledDuringCountdown
        self.isCancel = isCancel
        self.action = action
    }

    // MARK: - 便捷工厂

    /// 确认按钮（主要角色）。
    public static func confirm(_ title: String = "确定", action: (() -> Void)? = nil) -> AlertButton {
        AlertButton(title: title, role: .primary, action: action)
    }

    /// 取消按钮（次要角色）。横排时渲染在最左。
    public static func cancel(_ title: String = "取消", action: (() -> Void)? = nil) -> AlertButton {
        AlertButton(title: title, role: .secondary, isCancel: true, action: action)
    }

    /// 危险操作按钮。
    public static func destructive(_ title: String, action: (() -> Void)? = nil) -> AlertButton {
        AlertButton(title: title, role: .destructive, action: action)
    }

    /// 倒计时按钮：倒数 `seconds` 秒后才能点击。
    public static func countdown(
        seconds: Int,
        title: String = "确定",
        format: String = "%ds 后可用",
        action: (() -> Void)? = nil
    ) -> AlertButton {
        AlertButton(title: title, role: .primary, countdown: seconds, countdownFormat: format, action: action)
    }

    /// 当前剩余秒数下的展示标题。
    public func displayTitle(remaining: Int?) -> String {
        guard let countdown, countdown > 0, let remaining, remaining > 0 else { return title }
        return String(format: countdownFormat, remaining)
    }

    // MARK: - 排布

    /// 横排时的实际顺序：**取消固定在最左，主操作在最右**。
    ///
    /// 调用点统一按「先写主操作、最后写取消」声明（读起来像一句话），左右位置
    /// 由这里统一决定——「左边退出、右边执行」是 iOS 上的肌肉记忆，每个弹窗
    /// 各写一遍顺序，迟早会写反，写反的代价就是误触删除。
    ///
    /// - 竖排（3 个及以上按钮）不走这里：保持声明顺序，取消自然落在最下面。
    /// - 没有取消按钮，或取消已经在最左时，原样返回。
    public static func horizontalOrder(_ buttons: [AlertButton]) -> [AlertButton] {
        guard let cancel = buttons.first(where: \.isCancel),
              buttons.first?.isCancel != true
        else { return buttons }
        return [cancel] + buttons.filter { $0.id != cancel.id }
    }
}
