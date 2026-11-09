//
//  AlertWindowPresenter.swift
//  AlertKit
//
//  iOS 专属：独立 UIWindow 承载弹窗，保证永远盖在所有页面（包括全屏
//  sheet / 相机预览 / 第三方 SDK 页面）之上。可在任意代码位置调用，
//  不依赖视图层级（对应参考实现的 AlertManager 窗口方案）。
//

#if canImport(UIKit) && !os(watchOS)

import SwiftUI
import UIKit
import Combine

/// 窗口根视图：持有 presenter，主题变化时经 ObservableObject 响应式刷新。
private struct AlertWindowRootView: View {
    @ObservedObject var presenter: AlertWindowPresenter
    let center: AlertCenter

    var body: some View {
        AlertHostView(center: center)
            .environment(\.alertTheme, presenter.theme)
    }
}

public final class AlertWindowPresenter: NSObject, ObservableObject {
    /// 全局默认实例（使用 AlertCenter.shared）。
    public static let shared = AlertWindowPresenter()

    private let center: AlertCenter
    private var window: UIWindow?
    private var cancellable: AnyCancellable?
    /// 弹窗抢走 key window 之前的那个窗口，收起时还回去。
    private var previousKeyWindow: UIWindow?

    /// 弹窗主题。变更即时生效（响应式刷新已存在的窗口）。
    @Published public var theme: AlertTheme = .standard

    /// - Parameter center: 绑定的调度中心。默认全局单例；
    ///   传入独立实例可实现多窗口/多场景各自的弹窗通道。
    public init(center: AlertCenter = .shared) {
        self.center = center
        super.init()

        // 当前弹窗变化时：同步窗口可见性 + 命中测试开关。
        // Toast 类不拦截触摸（blocksInteraction == false），整个窗口不参与命中，
        // 触摸会落到下层业务窗口——这是参考实现里「tip 弹窗导致全屏点不动」的修复。
        cancellable = center.$current
            .receive(on: DispatchQueue.main)
            .sink { [weak self] item in
                guard let self else { return }
                if let item {
                    // 会拦住用户的弹窗才抢 key window：键盘只服务 key window 的
                    // 第一响应者，光把窗口显示出来（`isHidden = false`）能让按钮
                    // 可点、输入框拿到光标，但系统键盘不会出现。Toast 不抢，否则
                    // 会把下层正在输入的键盘顶掉。
                    self.activate(takesKeyWindow: item.blocksInteraction)
                }
                self.window?.isHidden = (item == nil)
                self.window?.isUserInteractionEnabled = item?.blocksInteraction ?? true
                if item == nil {
                    self.restoreKeyWindow()
                }
            }
    }

    deinit {
        cancellable?.cancel()
    }

    /// 创建（或复用）弹窗窗口。多数情况下无需手动调用，
    /// presenter 会在第一个弹窗到来时自动创建。
    ///
    /// - Parameter takesKeyWindow: 是否把自己变成 key window（输入框弹窗必须要，
    ///   否则键盘不出现）。弹窗收起时会自动还给原来的窗口。
    @discardableResult
    public func activate(takesKeyWindow: Bool = false) -> UIWindow? {
        if let window {
            if takesKeyWindow {
                claimKeyWindow(window)
            }
            return window
        }

        let scenes = UIApplication.shared.connectedScenes
        let windowScene = scenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
            ?? scenes.compactMap { $0 as? UIWindowScene }.first

        guard let windowScene else { return nil }

        let window = UIWindow(windowScene: windowScene)
        window.windowLevel = .alert + 1
        window.backgroundColor = .clear
        let host = UIHostingController(rootView: AlertWindowRootView(presenter: self, center: center))
        host.view.backgroundColor = .clear
        window.rootViewController = host

        self.window = window
        window.isHidden = false
        if takesKeyWindow {
            claimKeyWindow(window)
        }
        return window
    }

    // MARK: - key window

    /// 把弹窗窗口变成 key window。
    ///
    /// 记下原来那个（通常是 App 主窗口）以便收起时还回去——不还的话，弹窗消失
    /// 之后主窗口仍不是 key，页面里的输入框、键盘快捷键都会失灵。
    private func claimKeyWindow(_ window: UIWindow) {
        guard !window.isKeyWindow else { return }
        if previousKeyWindow == nil {
            previousKeyWindow = Self.keyWindow(excluding: window)
        }
        window.makeKey()
    }

    private func restoreKeyWindow() {
        guard let previous = previousKeyWindow else { return }
        previousKeyWindow = nil
        if !previous.isHidden {
            previous.makeKey()
        }
    }

    private static func keyWindow(excluding excluded: UIWindow?) -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first { $0 !== excluded && $0.isKeyWindow }
    }
}

#endif
