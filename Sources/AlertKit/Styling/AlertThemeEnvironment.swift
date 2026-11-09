//
//  AlertThemeEnvironment.swift
//  AlertKit
//

import SwiftUI

private struct AlertThemeKey: EnvironmentKey {
    static let defaultValue: AlertTheme = .standard
}

public extension EnvironmentValues {
    /// 当前弹窗主题，可通过 `.alertTheme(_:)` 在任意子树覆盖。
    var alertTheme: AlertTheme {
        get { self[AlertThemeKey.self] }
        set { self[AlertThemeKey.self] = newValue }
    }
}

public extension View {
    /// 为子树注入弹窗主题。例如：
    ///
    ///     WindowGroup { ContentView() }.alertTheme(myBrandTheme)
    func alertTheme(_ theme: AlertTheme) -> some View {
        environment(\.alertTheme, theme)
    }
}
