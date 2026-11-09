//
//  AlertCenter.swift
//  AlertKit
//

import SwiftUI
import Combine

/// 弹窗调度中心：展示 / 关闭 / 队列 / 自动消失 / 倒计时。
///
/// - 线程安全：所有公开入口可在任意线程调用，内部统一跳回主线程
///   （参考实现中「广告/网络回调在子线程改 @Published 会崩溃」的经验保留了下来）。
/// - 保留参考实现中的「自动消失令牌」设计：每次新提示令牌 +1，旧定时器发现
///   令牌不匹配就不再关闭，避免慢定时器误关新弹窗。
public final class AlertCenter: ObservableObject {
    /// 全局默认实例。
    public static let shared = AlertCenter()

    /// 当前正在展示的弹窗。
    @Published public private(set) var current: AlertItem?
    /// 倒计时按钮的剩余秒数。
    @Published public private(set) var countdownRemaining: Int?

    /// 多条弹窗同时到达时的策略。
    public enum Policy {
        /// 新弹窗直接替换旧弹窗（默认，与参考实现一致）。
        case replace
        /// 新弹窗排队，前一个关闭后依次展示。
        case enqueue
    }

    public var policy: Policy = .replace

    /// Toast 类弹窗未显式指定时长时的默认展示时长。
    public var defaultToastDuration: TimeInterval = 2.0

    private var queue: [AlertItem] = []
    private var autoDismissTask: Task<Void, Never>?
    private var countdownTask: Task<Void, Never>?
    private var token = 0

    public init() {}

    // MARK: - 公开 API（线程安全）

    /// 展示一个弹窗。
    public func present(_ item: AlertItem) {
        runOnMainActor { self._present(item) }
    }

    /// 关闭当前弹窗（会自动展示队列中的下一个）。
    public func dismiss() {
        runOnMainActor { self._dismiss() }
    }

    /// 关闭指定 id 的弹窗（仅当它正在展示时）。
    public func dismiss(id: UUID) {
        runOnMainActor {
            guard self.current?.id == id else { return }
            self._dismiss()
        }
    }

    // MARK: - 便捷 API

    /// Toast 轻提示（不拦截触摸、自动消失）。
    @discardableResult
    public func toast(
        _ message: String,
        severity: AlertSeverity = .neutral,
        position: AlertPosition = .top,
        duration: TimeInterval? = nil
    ) -> UUID {
        let item: AlertItem = .toast(message, severity: severity, position: position, duration: duration)
        present(item)
        return item.id
    }

    @discardableResult
    public func success(_ message: String, duration: TimeInterval? = nil) -> UUID {
        toast(message, severity: .success, duration: duration)
    }

    @discardableResult
    public func failure(_ message: String, duration: TimeInterval? = nil) -> UUID {
        toast(message, severity: .failure, duration: duration)
    }

    @discardableResult
    public func warning(_ message: String, duration: TimeInterval? = nil) -> UUID {
        toast(message, severity: .warning, duration: duration)
    }

    @discardableResult
    public func info(_ message: String, duration: TimeInterval? = nil) -> UUID {
        toast(message, severity: .info, duration: duration)
    }

    /// 加载中弹窗，返回句柄用于关闭。
    @discardableResult
    public func loading(_ message: String? = nil) -> AlertHandle {
        let item: AlertItem = .loading(message)
        present(item)
        return AlertHandle(center: self, id: item.id)
    }

    /// 标准卡片弹窗。
    @discardableResult
    public func alert(
        title: String? = nil,
        message: String? = nil,
        severity: AlertSeverity = .neutral,
        buttons: [AlertButton] = [.confirm()],
        position: AlertPosition = .center
    ) -> UUID {
        let item: AlertItem = .card(
            title: title,
            message: message,
            severity: severity,
            buttons: buttons,
            position: position
        )
        present(item)
        return item.id
    }

    // MARK: - 主线程内部实现

    @MainActor
    private func _present(_ item: AlertItem) {
        // 正在展示的 Loading 永远被新请求替换，Loading 本身不排队。
        if policy == .enqueue, let current, !current.presentation.isLoading {
            queue.append(item)
            return
        }
        show(item)
    }

    @MainActor
    private func show(_ item: AlertItem) {
        autoDismissTask?.cancel()
        token += 1

        withTransaction(Transaction(animation: nil)) {
            current = item
        }

        activateCountdownIfNeeded(for: item)
        scheduleAutoDismissIfNeeded(for: item)
    }

    @MainActor
    private func _dismiss() {
        autoDismissTask?.cancel()
        countdownTask?.cancel()
        countdownRemaining = nil
        token += 1

        if policy == .enqueue, !queue.isEmpty {
            show(queue.removeFirst())
        } else {
            withTransaction(Transaction(animation: nil)) {
                current = nil
            }
        }
    }

    @MainActor
    private func scheduleAutoDismissIfNeeded(for item: AlertItem) {
        var duration: TimeInterval? = item.duration
        if duration == nil, case .toast = item.presentation {
            duration = defaultToastDuration
        }
        guard let duration, duration > 0 else { return }

        let myToken = token
        autoDismissTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            guard let self, !Task.isCancelled, self.token == myToken else { return }
            guard self.current?.id == item.id else { return }
            self._dismiss()
        }
    }

    @MainActor
    private func activateCountdownIfNeeded(for item: AlertItem) {
        countdownTask?.cancel()
        guard let seconds = item.buttons.compactMap(\.countdown).max(), seconds > 0 else {
            countdownRemaining = nil
            return
        }

        // 首值同步设置，present 返回后立即可读。
        countdownRemaining = seconds
        countdownTask = Task { @MainActor [weak self] in
            guard let self else { return }
            var remaining = seconds
            while remaining > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
                remaining -= 1
                self.countdownRemaining = remaining
            }
        }
    }
}

// MARK: - 线程跳转辅助

private extension AlertCenter {
    func runOnMainActor(_ body: @escaping @MainActor () -> Void) {
        if Thread.isMainThread {
            MainActor.assumeIsolated(body)
        } else {
            Task { @MainActor in body() }
        }
    }
}

// MARK: - Loading 句柄

/// `loading(_:)` 返回的句柄，用于精确关闭对应的加载弹窗。
public struct AlertHandle {
    private weak var center: AlertCenter?
    private let id: UUID

    init(center: AlertCenter, id: UUID) {
        self.center = center
        self.id = id
    }

    /// 关闭该加载弹窗。
    public func dismiss() {
        center?.dismiss(id: id)
    }
}
