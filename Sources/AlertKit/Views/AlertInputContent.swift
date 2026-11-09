//
//  AlertInputContent.swift
//  AlertKit
//

import SwiftUI

/// 输入框弹窗内容：标题 + 正文 + 一个或多个输入字段 + 按钮区。
///
/// - 第一个字段自动聚焦；
/// - 键盘回车等同点击主要按钮（第一个 `.primary` 按钮，没有则取第一个按钮）；
/// - 容器随键盘收起自动上移（SwiftUI 安全区域默认处理，无需额外代码）。
public struct AlertInputContent: AlertContentProvider {
    public let fields: [AlertInputField]

    public init(fields: [AlertInputField]) {
        self.fields = fields
    }

    public func makeBody(for context: AlertContentContext) -> some View {
        InputAlertBody(fields: fields, context: context)
    }
}

private struct InputAlertBody: View {
    let fields: [AlertInputField]
    let context: AlertContentContext

    @Environment(\.alertTheme) private var theme
    @FocusState private var focusedFieldID: UUID?

    var body: some View {
        AlertCardContainer(alert: context.alert) {
            VStack(spacing: 14) {
                if let title = context.alert.title, !title.isEmpty {
                    Text(title)
                        .font(theme.titleFont)
                        .foregroundStyle(theme.titleColor)
                        .multilineTextAlignment(.center)
                }

                if let message = context.alert.message, !message.isEmpty {
                    Text(message)
                        .font(theme.messageFont)
                        .foregroundStyle(theme.messageColor)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 10) {
                    ForEach(fields) { fieldRow($0) }
                }

                AlertButtonRow(buttons: context.alert.buttons, countdownRemaining: context.countdownRemaining) { button in
                    button.action?()
                    if context.alert.autoDismissOnButtonTap {
                        context.dismiss()
                    }
                }
            }
        }
        .onAppear {
            focusedFieldID = fields.first?.id
        }
    }

    /// 回车提交 = 点击主要按钮。
    private var confirmHandler: (() -> Void)? {
        let target = context.alert.buttons.first { $0.role == .primary } ?? context.alert.buttons.first
        guard let target else { return nil }
        return { [dismiss = context.dismiss] in
            target.action?()
            if context.alert.autoDismissOnButtonTap {
                dismiss()
            }
        }
    }

    @ViewBuilder
    private func fieldRow(_ field: AlertInputField) -> some View {
        Group {
            fieldInput(field)
        }
        .font(theme.inputFieldFont)
        .foregroundStyle(theme.titleColor)
        .padding(.horizontal, 12)
        .frame(minHeight: theme.inputFieldHeight)
        .background(
            RoundedRectangle(cornerRadius: theme.inputFieldCornerRadius, style: .continuous)
                .fill(theme.inputFieldFill)
        )
        .autocorrectionDisabled(field.disablesAutocorrection)
        .submitLabel(.done)
        .onSubmit { confirmHandler?() }
        .modifier(InputCapitalizeModifier(never: field.autocapitalizationNever))
    }

    @ViewBuilder
    private func fieldInput(_ field: AlertInputField) -> some View {
        if field.isSecure {
            SecureField(field.placeholder, text: field.text)
                .focused($focusedFieldID, equals: field.id)
        } else if let selection = field.initialSelection {
            selectableInput(field, selection: selection)
        } else {
            TextField(field.placeholder, text: field.text)
                .focused($focusedFieldID, equals: field.id)
        }
    }

    /// 需要「打开即选中某段文字」时走 UIKit 实现（SwiftUI 给不了选中区间）。
    @ViewBuilder
    private func selectableInput(_ field: AlertInputField, selection: Range<Int>) -> some View {
        #if canImport(UIKit) && !os(watchOS)
        AlertSelectableTextField(
            placeholder: field.placeholder,
            text: field.text,
            selection: selection,
            fontSize: theme.inputFieldFontSize,
            textColor: theme.titleColor,
            autocapitalizationNever: field.autocapitalizationNever,
            disablesAutocorrection: field.disablesAutocorrection,
            onSubmit: { confirmHandler?() }
        )
        #else
        TextField(field.placeholder, text: field.text)
            .focused($focusedFieldID, equals: field.id)
        #endif
    }
}

/// 自动大写开关是 iOS/tvOS 专属 API，单独拆出小 modifier 以便跨平台编译。
private struct InputCapitalizeModifier: ViewModifier {
    let never: Bool

    func body(content: Content) -> some View {
        #if canImport(UIKit) && !os(watchOS)
        content.textInputAutocapitalization(never ? .never : nil)
        #else
        content
        #endif
    }
}
