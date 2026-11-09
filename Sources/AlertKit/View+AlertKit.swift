//
//  View+AlertKit.swift
//  AlertKit
//

import SwiftUI

public extension View {
    /// 在视图层级内挂载弹窗宿主（纯 SwiftUI 方式，不依赖 UIWindow）。
    ///
    ///     ContentView().alertHost()
    ///     // 自定义实例：
    ///     SettingsView().alertHost(myCenter)
    func alertHost(_ center: AlertCenter = .shared) -> some View {
        overlay(AlertHostView(center: center))
    }
}
