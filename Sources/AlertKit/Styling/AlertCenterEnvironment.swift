//
//  AlertCenterEnvironment.swift
//  AlertKit
//

import SwiftUI

private struct AlertCenterKey: EnvironmentKey {
    static let defaultValue: AlertCenter = .shared
}

public extension EnvironmentValues {
    /// 当前子树使用的调度中心。多数场景用默认的 `.shared`；
    /// 多实例（预览、独立模块）时用 `.alertCenter(_:)` 覆盖。
    var alertCenter: AlertCenter {
        get { self[AlertCenterKey.self] }
        set { self[AlertCenterKey.self] = newValue }
    }
}

public extension View {
    /// 为子树注入独立的调度中心。
    func alertCenter(_ center: AlertCenter) -> some View {
        environment(\.alertCenter, center)
    }
}
