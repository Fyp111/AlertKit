//
//  AlertInputField.swift
//  AlertKit
//

import SwiftUI

/// 输入框弹窗的单个输入字段。
///
/// `text` 持有活绑定：弹窗展示期间外部状态与输入框双向同步，
/// 因此可以预填默认值（如「新建目录」预填默认名）、也可以在确定回调里直接读取。
public struct AlertInputField: Identifiable {
    public var id = UUID()
    /// 占位文案。
    public var placeholder: String
    /// 输入内容（活绑定）。
    public var text: Binding<String>
    /// 密码输入（圆点遮蔽）。
    public var isSecure: Bool
    /// 关闭自动纠错（默认关闭，适合文件名/账号类输入）。
    public var disablesAutocorrection: Bool
    /// 禁用自动大写（iOS）。
    public var autocapitalizationNever: Bool
    /// 打开即选中的字符区间（**UTF-16 偏移**，与 `UITextField` 同口径）。
    ///
    /// 用于「重命名」这类场景：选中主文件名，未选中的后缀不会被手滑删掉，
    /// 用户直接输入就等于替换主名。`nil` 表示不预选，沿用系统默认行为。
    public var initialSelection: Range<Int>?

    public init(
        placeholder: String = "",
        text: Binding<String>,
        isSecure: Bool = false,
        disablesAutocorrection: Bool = true,
        autocapitalizationNever: Bool = false,
        initialSelection: Range<Int>? = nil
    ) {
        self.placeholder = placeholder
        self.text = text
        self.isSecure = isSecure
        self.disablesAutocorrection = disablesAutocorrection
        self.autocapitalizationNever = autocapitalizationNever
        self.initialSelection = initialSelection
    }
}
