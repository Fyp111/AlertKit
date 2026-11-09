//
//  AlertScrim.swift
//  AlertKit
//
//  遮罩外观的扩展点。
//

import SwiftUI

/// 卡片 / Loading 背后的遮罩样式。
public enum AlertScrim {
    /// 纯色压暗（透明度取主题的 `scrimOpacity` / `loadingScrimOpacity`）。
    case dim
    /// 毛玻璃。
    case material(Material)
    /// 完全透明（仍会拦截触摸，视 `AlertItem.blocksInteraction` 而定）。
    case none
    /// 自定义遮罩视图（渐变、模糊图片……）。
    case custom(AnyView)

    @ViewBuilder
    public func makeView(opacity: Double) -> some View {
        switch self {
        case .dim:
            Color.black.opacity(opacity).ignoresSafeArea()
        case .material(let material):
            Rectangle().fill(material).ignoresSafeArea()
        case .none:
            Color.clear.ignoresSafeArea()
        case .custom(let view):
            view.ignoresSafeArea()
        }
    }
}

/// 卡片内容的排布方式。
public enum AlertCardLayout {
    /// 纵向居中：图标在上，标题 / 正文 / 按钮依次向下（默认）。
    case stacked
    /// 图标左置：图标与文字并排，适合信息量偏大的弹窗。
    case leading
}

/// 按钮排布规则。
public enum AlertButtonLayout {
    /// 1 个按钮占满整行；2 个横排；3 个以上竖排。
    case automatic
    case horizontal
    case vertical

    /// 按按钮数量解析出实际排布。
    public func resolve(count: Int) -> Resolved {
        switch self {
        case .horizontal: return .horizontal
        case .vertical: return .vertical
        case .automatic: return count >= 3 ? .vertical : .horizontal
        }
    }

    public enum Resolved {
        case horizontal
        case vertical
    }
}
