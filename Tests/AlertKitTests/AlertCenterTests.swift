//
//  AlertCenterTests.swift
//  AlertKitTests
//

import XCTest
import SwiftUI
@testable import AlertKit

@MainActor
final class AlertCenterTests: XCTestCase {
    private var center: AlertCenter!

    override func setUp() {
        super.setUp()
        center = AlertCenter()
    }

    func testPresentShowsCurrent() {
        let item: AlertItem = .toast("hello", duration: 0)
        center.present(item)
        XCTAssertEqual(center.current?.id, item.id)
        XCTAssertEqual(center.current?.message, "hello")
    }

    func testReplacePolicyShowsLatest() {
        let first: AlertItem = .toast("first", duration: 0)
        let second: AlertItem = .toast("second", duration: 0)
        center.present(first)
        center.present(second)
        XCTAssertEqual(center.current?.message, "second")
    }

    func testEnqueuePolicyShowsSequentially() {
        center.policy = .enqueue
        let first: AlertItem = .toast("first", duration: 0)
        let second: AlertItem = .toast("second", duration: 0)
        center.present(first)
        center.present(second)
        XCTAssertEqual(center.current?.message, "first")

        center.dismiss()
        XCTAssertEqual(center.current?.message, "second")

        center.dismiss()
        XCTAssertNil(center.current)
    }

    func testLoadingIsReplacedByNewAlert() {
        let loading: AlertItem = .loading("loading")
        let card: AlertItem = .card(title: "alert")
        center.present(loading)
        center.present(card)
        XCTAssertEqual(center.current?.id, card.id)
    }

    func testToastAutoDismissUsesToken() async throws {
        // 快速连发两条：慢的第一条定时器不得关闭第二条（令牌机制）。
        center.defaultToastDuration = 0.1
        let first: AlertItem = .toast("first")
        center.present(first)
        let second: AlertItem = .toast("second", duration: 10)
        center.present(second)

        try await Task.sleep(nanoseconds: 300_000_000)
        // 第一条的 0.1s 定时器到期，但令牌已失效，第二条应仍然在场。
        XCTAssertEqual(center.current?.message, "second")
    }

    func testToastAutoDismiss() async throws {
        center.defaultToastDuration = 0.2
        center.toast("bye")
        XCTAssertNotNil(center.current)

        try await Task.sleep(nanoseconds: 700_000_000)
        XCTAssertNil(center.current)
    }

    func testCountdownReachesZero() async throws {
        let item: AlertItem = .card(
            title: "countdown",
            buttons: [.countdown(seconds: 1, title: "OK")]
        )
        center.present(item)
        XCTAssertNotNil(center.countdownRemaining)

        try await Task.sleep(nanoseconds: 1_500_000_000)
        XCTAssertEqual(center.countdownRemaining, 0)
    }

    func testCountdownButtonDisabledLogic() {
        let button = AlertButton.countdown(seconds: 5)
        // remaining == nil（未开始）或 > 0 时禁用
        XCTAssertFalse(button.displayTitle(remaining: 3).isEmpty)
        XCTAssertTrue(button.displayTitle(remaining: 3) != button.title)
        XCTAssertEqual(button.displayTitle(remaining: 0), button.title)
        XCTAssertEqual(button.displayTitle(remaining: nil), button.title)
    }

    func testDismissByIDOnlyAffectsMatchingAlert() {
        let first: AlertItem = .toast("first", duration: 0)
        let second: AlertItem = .toast("second", duration: 0)
        center.present(first)
        center.dismiss(id: second.id)
        XCTAssertEqual(center.current?.id, first.id)
        center.dismiss(id: first.id)
        XCTAssertNil(center.current)
    }
}
