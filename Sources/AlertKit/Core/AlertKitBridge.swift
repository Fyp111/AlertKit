//
//  AlertKitBridge.swift
//  AlertKit
//

import SwiftUI
import Combine

/// 系统式绑定桥接：让存量 `.alert(isPresented:)` 调用点以最小改动迁到 AlertKit。
///
/// 语义与系统 `.alert` 一致：
/// - `isPresented == true` → 经 `AlertCenter` 展示 `makeItem()` 产出的弹窗；
/// - 用户通过按钮 / 遮罩 / 自动消失关闭弹窗 → `isPresented` 被同步置回
///   `false`（触发绑定的 set，调用方借此清空 `pending*` 状态）；
/// - 调用方在外部把 `isPresented` 置 false → 正在展示的对应弹窗被关闭。
///
///     .alertKitItem(isPresented: Binding(
///         get: { model.pendingDelete != nil },
///         set: { if !$0 { model.pendingDelete = nil } }
///     )) {
///         AlertItem.card(
///             title: L10n.tr("删除这个文件？"),
///             message: model.pendingDelete?.displayName ?? "",
///             buttons: [.destructive(L10n.tr("删除")) { model.confirmDelete() },
///                       .cancel(L10n.tr("取消"))]
///         )
///     }
public struct AlertKitBridge: ViewModifier {
    @Environment(\.alertCenter) private var center
    @Binding var isPresented: Bool
    let makeItem: () -> AlertItem

    @State private var presentedID: UUID?

    public func body(content: Content) -> some View {
        content
            .onAppear {
                // 系统式语义：视图出现时 isPresented 已为 true（如调试钩子在
                // init 里预置状态）也要弹——onChange 只响应「变化」，补齐初始值。
                guard isPresented, presentedID == nil else { return }
                let item = makeItem()
                presentedID = item.id
                center.present(item)
            }
            .compatOnChange(of: isPresented) { _, shown in
                if shown {
                    let item = makeItem()
                    presentedID = item.id
                    center.present(item)
                } else if let id = presentedID {
                    presentedID = nil
                    if center.current?.id == id {
                        center.dismiss()
                    }
                }
            }
            .onReceive(center.$current) { current in
                // 弹窗被「弹窗侧」关闭（按钮自动关闭 / 遮罩 / 自动消失）时同步回绑定。
                guard let id = presentedID, isPresented else { return }
                if current?.id != id {
                    presentedID = nil
                    isPresented = false
                }
            }
    }
}

/// 双参 `onChange` 是 iOS 17 / macOS 14 起的 API；低版本回退旧签名。
extension View {
    @ViewBuilder
    func compatOnChange<V: Equatable>(
        of value: V,
        action: @escaping (V, V) -> Void
    ) -> some View {
        if #available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *) {
            onChange(of: value) { old, new in action(old, new) }
        } else {
            onChange(of: value) { newValue in action(newValue, newValue) }
        }
    }
}

public extension View {
    /// 绑定式弹窗桥接（见 `AlertKitBridge` 文档）。
    ///
    /// `item` 闭包在每次 `isPresented` 变为 true 时求值，
    /// 因此标题/正文可以读取当下状态（如「删除所选 %lld 项？」）。
    func alertKitItem(
        isPresented: Binding<Bool>,
        item makeItem: @escaping () -> AlertItem
    ) -> some View {
        modifier(AlertKitBridge(isPresented: isPresented, makeItem: makeItem))
    }

    /// 可选值绑定式弹窗桥接：`item` 非 nil 即展示，弹窗被关闭（按钮 / 遮罩 /
    /// 外部置 nil）后自动置回 nil，省掉每个调用点的 `Binding(get:set:)` 样板。
    ///
    ///     .alertKitItem(item: $model.pendingDelete) { target in
    ///         AlertItem.card(
    ///             title: L10n.tr("删除这个压缩包？"),
    ///             message: target.displayName,
    ///             buttons: [.destructive(L10n.tr("删除")) { model.confirmDelete() },
    ///                       .cancel(L10n.tr("取消"))]
    ///         )
    ///     }
    ///
    /// - Parameters:
    ///   - item: 待展示的目标；置 nil 即关闭。内容闭包拿到的是**拆包后的值**，
    ///     回调里不必再防御性可选（弹窗收起会清状态的老坑就此消失）。
    ///   - onDismiss: 绑定被置回 false 时追加的收尾（如清空输入草稿）。
    func alertKitItem<Item: Identifiable>(
        item: Binding<Item?>,
        onDismiss: (() -> Void)? = nil,
        content: @escaping (Item) -> AlertItem
    ) -> some View {
        alertKitItem(isPresented: Binding(
            get: { item.wrappedValue != nil },
            set: { shown in
                if !shown {
                    item.wrappedValue = nil
                    onDismiss?()
                }
            }
        )) {
            item.wrappedValue.map(content)
                ?? AlertItem(title: nil, message: nil) // 理论不可达：展示前提是 item 非 nil
        }
    }
}
