// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AlertKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .tvOS(.v15),
        .watchOS(.v8),
    ],
    products: [
        .library(name: "AlertKit", targets: ["AlertKit"]),
        // 可选的扩展示例（自定义内容弹窗 + Demo 页），不依赖它也能独立使用 AlertKit
        .library(name: "AlertKitExamples", targets: ["AlertKitExamples"]),
    ],
    targets: [
        .target(name: "AlertKit"),
        .target(name: "AlertKitExamples", dependencies: ["AlertKit"]),
        .testTarget(name: "AlertKitTests", dependencies: ["AlertKit"]),
    ]
)
