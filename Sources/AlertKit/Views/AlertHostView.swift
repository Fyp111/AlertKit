//
//  AlertHostView.swift
//  AlertKit
//

import SwiftUI

/// 弹窗宿主视图：渲染 `AlertCenter.current`，负责遮罩、位置、动画与命中测试。
///
/// 使用方式一（SwiftUI 内嵌，随页面层级展示）：
///
///     ContentView().alertHost()
///
/// 使用方式二（独立 UIWindow，全局置顶）：
///
///     AlertWindowPresenter.shared.activate()
public struct AlertHostView: View {
    @ObservedObject private var center: AlertCenter

    public init(center: AlertCenter = .shared) {
        self.center = center
    }

    public var body: some View {
        ZStack {
            // 遮罩不进过渡：灰底在弹窗出现的那一帧直接盖上、关闭的同一帧直接撤掉。
            // 之前它和卡片共用 `.opacity` 过渡，于是整块屏幕会从全亮「慢慢变脏」
            // 0.35 秒，比卡片本身的缩放更抢眼——尤其浅色页面上像卡了一下。
            backdrop
                .transition(.identity)
                .transaction { $0.animation = nil }

            contentLayer
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: center.current?.id)
    }

    @ViewBuilder
    private var backdrop: some View {
        if let item = center.current {
            AlertBackdrop(item: item, center: center)
        }
    }

    @ViewBuilder
    private var contentLayer: some View {
        if let item = center.current {
            AlertContentLayer(item: item, center: center)
                .id(item.id)
                .transition(transition(for: item))
        }
    }

    private func transition(for item: AlertItem) -> AnyTransition {
        switch item.presentation {
        case .toast:
            return .move(edge: item.position == .bottom ? .bottom : .top)
                .combined(with: .opacity)
        case .loading:
            return .opacity
        case .card, .custom:
            return .scale(scale: 0.9).combined(with: .opacity)
        }
    }
}

/// 遮罩层：压暗 + 点击空白关闭。
///
/// 单独成层是为了让它**不参与过渡动画**——灰底属于「屏幕状态」，
/// 不是「弹窗的一部分」，跟着卡片缩放淡入会显得整页在闪。
private struct AlertBackdrop: View {
    let item: AlertItem
    @ObservedObject var center: AlertCenter

    @Environment(\.alertTheme) private var theme

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .allowsHitTesting(item.blocksInteraction)
    }

    @ViewBuilder
    private var content: some View {
        switch item.presentation {
        case .card, .custom:
            theme.scrim.makeView(opacity: theme.scrimOpacity)
                .onTapGesture {
                    if item.dismissOnTapOutside {
                        center.dismiss()
                    }
                }
        case .loading:
            theme.scrim.makeView(opacity: theme.loadingScrimOpacity)
        case .toast:
            // Toast 不遮罩、不拦截，点击穿透到下层页面（参考实现的经验：遮罩一旦
            // 参与命中测试，整个 App 都会点不动）。
            EmptyView()
        }
    }
}

/// 内容层：卡片 / Toast / Loading。过渡动画只发生在这里。
private struct AlertContentLayer: View {
    let item: AlertItem
    @ObservedObject var center: AlertCenter

    @Environment(\.alertTheme) private var theme

    var body: some View {
        ZStack(alignment: item.position.alignment) {
            content
                .padding(.horizontal, 28)
                .padding(edgeInsets)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(item.blocksInteraction)
    }

    @ViewBuilder
    private var content: some View {
        switch item.presentation {
        case .card:
            StandardAlertCard(
                alert: item,
                countdownRemaining: center.countdownRemaining,
                dismiss: { center.dismiss() }
            )
        case .toast:
            ToastView(alert: item)
        case .loading:
            LoadingOverlayView(alert: item)
        case .custom(let anyContent):
            anyContent.render(with: AlertContentContext(
                alert: item,
                theme: theme,
                countdownRemaining: center.countdownRemaining,
                dismiss: { center.dismiss() }
            ))
        }
    }

    private var edgeInsets: EdgeInsets {
        switch item.position {
        case .top: return EdgeInsets(top: 12, leading: 0, bottom: 0, trailing: 0)
        case .center: return EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
        case .bottom: return EdgeInsets(top: 0, leading: 0, bottom: 12, trailing: 0)
        }
    }
}
