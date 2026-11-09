//
//  AlertButtonRow.swift
//  AlertKit
//

import SwiftUI

/// 按钮区渲染：按 `theme.buttonLayout` 决定横排 / 竖排，按 `theme.buttonStyle`
/// 渲染每个按钮，并处理倒计时禁用逻辑。
/// 公开为组件，自定义内容弹窗（`AlertContentProvider`）也可以直接复用。
public struct AlertButtonRow: View {
    public let buttons: [AlertButton]
    public let countdownRemaining: Int?
    /// 点击回调（是否自动关闭由调用方决定）。
    public let onTap: (AlertButton) -> Void

    @Environment(\.alertTheme) private var theme

    public init(
        buttons: [AlertButton],
        countdownRemaining: Int? = nil,
        onTap: @escaping (AlertButton) -> Void
    ) {
        self.buttons = buttons
        self.countdownRemaining = countdownRemaining
        self.onTap = onTap
    }

    public var body: some View {
        switch theme.buttonLayout.resolve(count: buttons.count) {
        case .horizontal:
            // 取消在左、主操作在右：规则见 `AlertButton.horizontalOrder`。
            HStack(spacing: theme.buttonSpacing) { list(AlertButton.horizontalOrder(buttons)) }
        case .vertical:
            VStack(spacing: theme.buttonSpacing) { list(buttons) }
        }
    }

    private func list(_ items: [AlertButton]) -> some View {
        ForEach(items) { item in
            theme.buttonStyle.makeBody(
                configuration: AlertButtonConfiguration(
                    button: item,
                    title: item.displayTitle(remaining: countdownRemaining),
                    role: item.role,
                    isEnabled: !isDisabled(item),
                    theme: theme,
                    action: { onTap(item) }
                )
            )
        }
    }

    private func isDisabled(_ button: AlertButton) -> Bool {
        guard let countdown = button.countdown, countdown > 0, !button.enabledDuringCountdown else {
            return false
        }
        guard let remaining = countdownRemaining else { return false }
        return remaining > 0
    }
}
