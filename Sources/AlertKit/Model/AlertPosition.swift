//
//  AlertPosition.swift
//  AlertKit
//

import SwiftUI

/// 弹窗在宿主容器中的停靠位置。
public enum AlertPosition: String, CaseIterable, Hashable, Sendable {
    case top
    case center
    case bottom

    var alignment: Alignment {
        switch self {
        case .top: return .top
        case .center: return .center
        case .bottom: return .bottom
        }
    }
}
