//
//  AlertSeverity.swift
//  AlertKit
//

import SwiftUI

/// 弹窗语义级别：决定图标与主色。与「呈现形态」（卡片 / Toast / Loading）正交分离，
/// 这是相对参考实现最大的结构调整——原来 `AlertType` 把两者混在一个枚举里。
public enum AlertSeverity: String, CaseIterable, Hashable, Sendable {
    case success
    case failure
    case warning
    case info
    case neutral

    /// 语义中文名，便于调试与日志。
    public var debugName: String {
        switch self {
        case .success: return "成功"
        case .failure: return "失败"
        case .warning: return "警告"
        case .info: return "信息"
        case .neutral: return "中性"
        }
    }
}
