//
//  AlertButtonOrderTests.swift
//  AlertKitTests
//
//  横排按钮的左右规则：取消在最左、主操作在最右。
//

import XCTest
@testable import AlertKit

final class AlertButtonOrderTests: XCTestCase {
    func testCancelMovesToLeadingEdge() {
        let confirm = AlertButton.confirm("确定")
        let cancel = AlertButton.cancel("取消")

        let ordered = AlertButton.horizontalOrder([confirm, cancel])

        XCTAssertEqual(ordered.map(\.title), ["取消", "确定"])
    }

    func testDestructivePairKeepsActionOnTrailingEdge() {
        let delete = AlertButton.destructive("删除")
        let cancel = AlertButton.cancel("取消")

        let ordered = AlertButton.horizontalOrder([delete, cancel])

        XCTAssertEqual(ordered.map(\.title), ["取消", "删除"])
    }

    func testAlreadyOrderedPairIsUntouched() {
        let cancel = AlertButton.cancel("取消")
        let confirm = AlertButton.confirm("确定")

        let ordered = AlertButton.horizontalOrder([cancel, confirm])

        XCTAssertEqual(ordered.map(\.title), ["取消", "确定"])
        XCTAssertEqual(ordered.map(\.id), [cancel.id, confirm.id])
    }

    func testPairWithoutCancelKeepsDeclaredOrder() {
        let later = AlertButton(title: "稍后", role: .secondary)
        let update = AlertButton.confirm("更新")

        let ordered = AlertButton.horizontalOrder([later, update])

        XCTAssertEqual(ordered.map(\.title), ["稍后", "更新"])
    }

    func testThreeButtonsPutCancelFirstAndKeepTheRest() {
        let a = AlertButton.confirm("甲")
        let b = AlertButton.destructive("乙")
        let cancel = AlertButton.cancel("取消")

        let ordered = AlertButton.horizontalOrder([a, b, cancel])

        XCTAssertEqual(ordered.map(\.title), ["取消", "甲", "乙"])
    }
}
