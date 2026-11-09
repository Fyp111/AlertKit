//
//  AlertContent.swift
//  AlertKit
//

import SwiftUI

/// 自定义内容提供协议——AlertKit 的核心扩展点。
///
/// 实现该协议即可完全接管某个弹窗的内容渲染（例如参考工程里的
/// 「用户协议弹窗」：富文本条款 + 可点击链接 + 双按钮），同时仍然复用
/// AlertKit 的队列管理、主题、窗口呈现与生命周期。
public protocol AlertContentProvider {
    associatedtype Content: View
    func makeBody(for context: AlertContentContext) -> Content
}

/// 传给自定义内容渲染器的上下文。
public struct AlertContentContext {
    /// 正在展示的弹窗模型（标题、按钮等元数据仍可用）。
    public let alert: AlertItem
    /// 当前主题。
    public let theme: AlertTheme
    /// 剩余倒计时秒数（含倒计时按钮时才有值）。
    public let countdownRemaining: Int?
    /// 关闭当前弹窗。
    public let dismiss: () -> Void
}

/// `AlertContentProvider` 的类型擦除包装，使 `AlertPresentation.custom` 可以存任意实现。
public struct AnyAlertContent: View {
    private let makeView: (AlertContentContext) -> AnyView

    public init<P: AlertContentProvider>(_ provider: P) {
        self.makeView = { context in AnyView(provider.makeBody(for: context)) }
    }

    public init(_ view: @escaping (AlertContentContext) -> some View) {
        self.makeView = { AnyView(view($0)) }
    }

    public var body: some View {
        // 真正的内容在 AlertHostView 中按 context 渲染，这里只是占位类型。
        EmptyView()
    }

    internal func render(with context: AlertContentContext) -> some View {
        makeView(context)
    }
}

/// 弹窗呈现形态。
public enum AlertPresentation {
    /// 标准卡片弹窗：图标 + 标题 + 正文 + 按钮区（对应参考工程的中心弹窗与协议弹窗）。
    case card
    /// 轻提示：胶囊浮层、不拦截触摸、自动消失（对应参考工程的 `tip`）。
    case toast
    /// 加载中：转圈 + 文案，拦截触摸。
    case loading
    /// 完全自定义内容（如协议弹窗、带输入框的弹窗等）。
    case custom(AnyAlertContent)

    /// 是否为 Loading 形态（带关联值的枚举无法直接比较）。
    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }
}
