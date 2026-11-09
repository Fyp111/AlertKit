//
//  AgreementAlertContent.swift
//  AlertKitExamples
//

import SwiftUI
import AlertKit

/// 协议数据（对应参考工程 `AppAgreementModel.swift` 的 `AgreementModel`）。
public struct AgreementInfo {
    public var terms: [String]
    public var privacyKeyword: String
    public var serviceKeyword: String
    public var privacyLink: String
    public var serviceLink: String

    public init(
        terms: [String],
        privacyKeyword: String,
        serviceKeyword: String,
        privacyLink: String,
        serviceLink: String
    ) {
        self.terms = terms
        self.privacyKeyword = privacyKeyword
        self.serviceKeyword = serviceKeyword
        self.privacyLink = privacyLink
        self.serviceLink = serviceLink
    }
}

/// 「用户协议弹窗」的自定义内容实现——
/// 演示如何用 `AlertContentProvider` 接管弹窗渲染，同时复用
/// AlertKit 的主题、按钮组件、队列管理与窗口呈现。
///
/// 参考工程里这类弹窗靠 `AgreementUIModel` 的 30 多个 init 参数配置；
/// 这里只需要实现一个 `makeBody`，样式从 `theme` 取、按钮直接复用
/// `AlertButtonRow`，弹窗的生命周期（队列/倒计时/关闭）由 AlertKit 托管。
public struct AgreementAlertContent: AlertContentProvider {
    public let info: AgreementInfo
    public let textHeight: CGFloat

    public init(info: AgreementInfo, textHeight: CGFloat = 220) {
        self.info = info
        self.textHeight = textHeight
    }

    public func makeBody(for context: AlertContentContext) -> some View {
        let theme = context.theme

        return AlertCardContainer(alert: context.alert) {
            VStack(spacing: 16) {
                if let title = context.alert.title, !title.isEmpty {
                    Text(title)
                        .font(theme.titleFont)
                        .foregroundStyle(theme.titleColor)
                }

                ScrollView(showsIndicators: false) {
                    Text(attributedTerms(foreground: theme.messageColor, link: theme.infoColor))
                        .font(theme.messageFont)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(height: textHeight)

                AlertButtonRow(buttons: context.alert.buttons, countdownRemaining: context.countdownRemaining) { button in
                    button.action?()
                    context.dismiss()
                }
            }
        }
    }

    /// 生成带可点击链接的富文本条款。
    private func attributedTerms(foreground: Color, link: Color) -> AttributedString {
        var result = AttributedString()
        for (index, term) in info.terms.enumerated() {
            var termString = AttributedString(term)
            termString.foregroundColor = foreground

            if let privacyRange = termString.range(of: info.privacyKeyword) {
                termString[privacyRange].foregroundColor = link
                termString[privacyRange].link = URL(string: info.privacyLink)
                termString[privacyRange].underlineStyle = .single
            }
            if let serviceRange = termString.range(of: info.serviceKeyword) {
                termString[serviceRange].foregroundColor = link
                termString[serviceRange].link = URL(string: info.serviceLink)
                termString[serviceRange].underlineStyle = .single
            }

            result.append(termString)
            if index != info.terms.count - 1 {
                result.append(AttributedString("\n\n"))
            }
        }
        return result
    }
}

public extension AlertItem {
    /// 用协议弹窗内容构建一个 AlertItem。
    static func agreement(
        info: AgreementInfo,
        onAgree: @escaping () -> Void,
        onDecline: @escaping () -> Void
    ) -> AlertItem {
        var item = AlertItem.custom(
            AnyAlertContent(AgreementAlertContent(info: info)),
            dismissOnTapOutside: false
        )
        item.title = "用户隐私保护协议"
        item.buttons = [
            .cancel("拒绝并退出") { onDecline() },
            .confirm("同意并继续") { onAgree() },
        ]
        return item
    }
}
