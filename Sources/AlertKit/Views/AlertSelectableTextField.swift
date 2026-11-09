//
//  AlertSelectableTextField.swift
//  AlertKit
//

#if canImport(UIKit) && !os(watchOS)

import SwiftUI
import UIKit

/// 打开即选中一段文字的输入框（UIKit 承载）。
///
/// 为什么要单独一个实现：SwiftUI 的 `TextField` 不能设置初始选中区间
/// （`TextField(text:selection:)` 要 iOS 18），而「重命名时只选中主文件名、
/// 不选中 `.jpg`」正是靠选中区间实现的——选中扩展名的结果是用户一输入就把
/// 后缀删掉，文件当场变成「未知文件」。
///
/// 视觉与 `AlertInputContent` 里那个 SwiftUI `TextField` 对齐：字体、字色、
/// 自动纠错/大写开关全部由调用方传进来，容器与背景仍由 SwiftUI 修饰器负责。
struct AlertSelectableTextField: UIViewRepresentable {
    let placeholder: String
    @Binding var text: String
    /// 初始选中区间（UTF-16 偏移）。
    let selection: Range<Int>
    let fontSize: CGFloat
    let textColor: Color
    let autocapitalizationNever: Bool
    let disablesAutocorrection: Bool
    let onSubmit: () -> Void

    func makeUIView(context: Context) -> AlertSelectableUITextField {
        let field = AlertSelectableUITextField()
        field.borderStyle = .none
        field.backgroundColor = .clear
        field.placeholder = placeholder
        field.adjustsFontForContentSizeCategory = true
        field.returnKeyType = .done
        // 文件名不是人名/地址，别让系统在上面插建议条。
        field.textContentType = nil
        field.autocorrectionType = disablesAutocorrection ? .no : .default
        field.spellCheckingType = .no
        field.autocapitalizationType = autocapitalizationNever ? .none : .sentences
        field.delegate = context.coordinator
        field.addTarget(
            context.coordinator,
            action: #selector(Coordinator.editingChanged(_:)),
            for: .editingChanged
        )
        field.onAttachedToWindow = { [weak field] in
            guard let field else { return }
            context.coordinator.attach(to: field)
        }
        return field
    }

    func updateUIView(_ field: AlertSelectableUITextField, context: Context) {
        context.coordinator.onSubmit = onSubmit
        field.font = UIFontMetrics(forTextStyle: .body)
            .scaledFont(for: .systemFont(ofSize: fontSize))
        field.textColor = UIColor(textColor)
        if field.text != text {
            field.text = text
        }
    }

    /// 不给固有高度的话，SwiftUI 会把这个 UIView 撑满整张卡片。
    /// （协议要求本身要 iOS 16，包最低支持 iOS 15，故加可用性标注。）
    @available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, *)
    func sizeThatFits(
        _ proposal: ProposedViewSize,
        uiView: AlertSelectableUITextField,
        context: Context
    ) -> CGSize? {
        guard let width = proposal.width else { return nil }
        let height = uiView.sizeThatFits(
            CGSize(width: width, height: .greatestFiniteMagnitude)
        ).height
        return CGSize(width: width, height: height)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, selection: selection)
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var onSubmit: () -> Void = {}

        private let text: Binding<String>
        private let selection: Range<Int>
        private var didSelectInitialRange = false

        init(text: Binding<String>, selection: Range<Int>) {
            self.text = text
            self.selection = selection
        }

        /// 抢焦点并设置选区。弹窗刚进窗口时窗口可能还不是 key window，
        /// `becomeFirstResponder` 会返回 false，隔一拍重试。
        func attach(to field: UITextField, attempt: Int = 0) {
            if field.becomeFirstResponder() {
                selectInitialRangeIfNeeded(in: field)
            } else if attempt < 3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self, weak field] in
                    guard let self, let field else { return }
                    self.attach(to: field, attempt: attempt + 1)
                }
            }
        }

        /// 只在第一次进窗口时选中一次：之后每次按键都会触发 `updateUIView`，
        /// 若跟着重设选区，光标会被反复拽回开头。
        func selectInitialRangeIfNeeded(in field: UITextField) {
            guard !didSelectInitialRange else { return }
            didSelectInitialRange = true
            let length = (field.text ?? "").utf16.count
            let lower = min(selection.lowerBound, length)
            let upper = min(selection.upperBound, length)
            guard lower < upper,
                  let start = field.position(from: field.beginningOfDocument, offset: lower),
                  let end = field.position(from: field.beginningOfDocument, offset: upper),
                  let range = field.textRange(from: start, to: end) else { return }
            field.selectedTextRange = range
        }

        @objc func editingChanged(_ field: UITextField) {
            text.wrappedValue = field.text ?? ""
        }

        func textFieldShouldReturn(_ field: UITextField) -> Bool {
            onSubmit()
            return true
        }
    }
}

/// 进窗口后回调一次：`becomeFirstResponder` 与设置选区都必须在视图进入
/// 窗口之后才生效，直接放在 `updateUIView` 里会被系统忽略。
final class AlertSelectableUITextField: UITextField {
    var onAttachedToWindow: (() -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil, let onAttachedToWindow else { return }
        self.onAttachedToWindow = nil
        // 同一帧里窗口可能还没成为 key window，延后一拍再抢焦点。
        DispatchQueue.main.async {
            onAttachedToWindow()
        }
    }
}

#endif
