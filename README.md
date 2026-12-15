# AlertKit

[![CI](https://github.com/Fyp111/AlertKit/actions/workflows/ci.yml/badge.svg)](https://github.com/Fyp111/AlertKit/actions/workflows/ci.yml)

可移植、可扩展的自定义弹窗组件库（SwiftUI，零第三方依赖）。从参考工程 `AlertManager` 重构而来。

## 定位（先看这里）

- **一句话**：ZipVane 的**弹窗与提示底座**——Toast、卡片弹窗、Loading、倒计时按钮的统一实现，可脱离 ZipVane 独立使用。
- **它解决什么**：把语义（成功/失败/警告）与形态（弹窗/Toast/Loading）拆成正交维度；主题一处配置全局生效，内容可整体替换；支持 `.replace` / `.enqueue` 两种调度和 `UIWindow` 全局置顶。
- **在体系中的位置**：基础 UI 组件，**零第三方依赖**；被 `ImageEditKit` 用于错误提示，App 自身也直接集成。
- **什么时候用**：任何需要在 App 里弹提示、确认框、输入框、加载态的场景，尤其要求能跨页面置顶、线程安全调用时。
- **什么时候不用**：只用系统 `.alert` 就能满足、且与 ZipVane 风格无关的一次性场景。
- **体系全图**：见 [ZipVaneKit 的整套体系地图](https://github.com/Fyp111/ZipVaneKit#整套体系地图)。

- **可移植**：纯 SwiftUI + SPM，无图片资源、无 App 私有色值/字体，`Package.swift` 直接拖进任何工程即可用。
- **可扩展**：主题一处配置全局生效；弹窗内容可整体替换（富文本协议弹窗、带输入框弹窗等）；支持替换/队列两种调度策略。

支持平台：iOS 15+ / macOS 12+ / tvOS 15+ / watchOS 8+（`UIWindow` 置顶呈现仅 iOS）。

## 安装

```swift
.package(url: "https://github.com/Fyp111/AlertKit.git", from: "0.1.0")
```

产品：`AlertKit`（核心，必选）、`AlertKitExamples`（可选：协议弹窗示例 + Demo 页）。

## 快速上手

### 1. 挂载宿主（二选一）

```swift
// 方式一：SwiftUI 内嵌，随视图层级展示
WindowGroup { ContentView().alertHost() }

// 方式二：独立 UIWindow 全局置顶（盖过全屏 sheet / 相机预览 / 第三方 SDK 页面），
// 可在任意代码位置调用，不依赖视图层级。AppDelegate 中执行一次：
AlertWindowPresenter.shared.activate()
```

### 2. 弹出

```swift
let center = AlertCenter.shared

// Toast（不拦截触摸、自动消失，触摸穿透到下层页面）
center.success("已保存")
center.failure("网络请求失败")
center.toast("已复制", position: .bottom)

// Loading（返回句柄，精确关闭）
let handle = center.loading("上传中…")
handle.dismiss()

// 卡片弹窗
center.alert(
    title: "删除确认",
    message: "删除后无法恢复，确定要删除吗？",
    severity: .warning,
    buttons: [.cancel(), .destructive("删除") { delete() }]
)

// 倒计时按钮（5 秒后才能点，参考工程的 countdown 能力）
center.alert(
    title: "新手引导",
    message: "请阅读完说明后继续。",
    buttons: [.countdown(seconds: 5, title: "我知道了", format: "请稍候 %ds")]
)
```

> 所有入口线程安全：网络/广告等回调在子线程直接调用即可，内部自动跳主线程。

### 3. 主题定制

```swift
let theme = AlertTheme.standard.with { theme in
    theme.infoColor = .purple          // 语义色
    theme.cardCornerRadius = 20
    theme.buttonCornerRadius = 10
    theme.toastBackground = Color.black.opacity(0.6)
    theme.iconProvider = { $0 == .success ? "hands.clap.fill" : nil }
    theme.buttonRoleFillGradient = { $0 == .primary ? myGradient : nil }  // 渐变主按钮
}

WindowGroup { ContentView().alertHost() }
    .alertTheme(theme)
```

### 4. 外观扩展点（整块替换）

主题里有 5 个可插拔点，想彻底换风格时不需要改 AlertKit 源码：

| 扩展点 | 管什么 | 换掉它 |
|---|---|---|
| `theme.cardStyle` | 卡片容器：背景 / 圆角 / 描边 / 阴影 / 内边距 | 实现协议 `AlertCardStyle`，或闭包 |
| `theme.buttonStyle` | 每个按钮的完整外观 | 实现协议 `AlertButtonStyle`，或闭包 |
| `theme.iconView` | 语义图标的完整视图（渐变徽标 / 插图 / 图片） | 闭包 `(AlertSeverity, AlertTheme) -> AnyView?` |
| `theme.cardLayout` | 卡片排布 `.stacked`（居中）/ `.leading`（图标左置） | 直接赋值 |
| `theme.buttonLayout` | 按钮排布 `.automatic` / `.horizontal` / `.vertical` | 直接赋值 |
| `theme.scrim` | 遮罩 `.dim` / `.material` / `.custom` | 直接赋值 |

卡片样式闭包示例（毛玻璃卡片）：

```swift
theme.cardStyle = AnyAlertCardStyle { config in
    config.content
        .padding(24)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
}
```

自定义内容（`AlertContentProvider`）复用 `AlertCardContainer` 即可自动跟随宿主的卡片外观：

```swift
AlertCardContainer(alert: context.alert) { MyContent() }
```

ZipVane 的品牌主题（`ZipVane/Views/Alert/ZipVaneAlertTheme.swift`）是完整的实战示例：
语义色取自 App 色板、卡片与按钮圆角走 App 的 Radius token、主按钮用 App 的品牌渐变、
图标渲染成渐变圆角徽标、Toast / Loading 卡片化。

## 架构

```
Sources/AlertKit/
├── Model/          AlertItem（弹窗模型）/ AlertButton（含倒计时）/ AlertSeverity / AlertPosition
│                   AlertPresentation（card/toast/loading/custom）+ AlertContentProvider（扩展点）
├── Styling/        AlertTheme（视觉参数 + 扩展点：cardStyle / buttonStyle / iconView /
│                   cardLayout / buttonLayout / scrim）+ SwiftUI Environment 注入
├── Core/           AlertCenter（调度：展示/关闭/队列/自动消失令牌/倒计时）+ AlertHandle
├── Views/          AlertHostView（宿主）/ StandardAlertCard / ToastView / LoadingOverlayView / AlertButtonRow
├── Presenter/      AlertWindowPresenter（iOS UIWindow 置顶呈现，复用单窗口）
└── View+AlertKit   .alertHost() 便捷修饰符
```

### 相对参考实现的关键改进

| 参考实现的问题 | AlertKit 的做法 |
|---|---|
| `AlertType` 混杂「语义」（成功/失败）与「形态」（弹窗/胶囊） | 拆为 `AlertSeverity` × `AlertPresentation` 两个正交维度 |
| 颜色硬编码为 App 私有扩展（`Color.greenColor`…），无法移植 | 全部收进 `AlertTheme`，默认值即开即用、深色模式自适应 |
| `AgreementUIModel` 30+ 个 init 参数 | 自定义弹窗实现 `AlertContentProvider.makeBody`，样式从 theme 取 |
| 按钮布局只有 single/double 两种 | struct 化按钮列表，任意数量自动布局；倒计时变为按钮属性 |
| Toast 遮罩/窗口命中测试处理零散（曾导致全屏点不动） | `blocksInteraction` 统一控制：Toast 整窗不参与命中，触摸穿透 |

## 扩展：自定义弹窗内容

实现 `AlertContentProvider` 即可整体接管渲染（复用主题、按钮组件、队列、窗口呈现）：

```swift
struct InputAlertContent: AlertContentProvider {
    func makeBody(for context: AlertContentContext) -> some View {
        VStack(spacing: 16) {
            Text(context.alert.title ?? "")
                .font(context.theme.titleFont)
            TextField("昵称", text: $text)
            AlertButtonRow(buttons: context.alert.buttons,
                           countdownRemaining: context.countdownRemaining) { button in
                button.action?()
                context.dismiss()
            }
        }
        .padding(24)
        .background(context.theme.cardBackground)
        .cornerRadius(context.theme.cardCornerRadius)
    }
}

// 使用：
center.present(.custom(
    AnyAlertContent(InputAlertContent()),
    buttons: ...  // 见 AlertItem.custom / Examples 里的 .agreement
))
```

`AlertKitExamples` 里的 `AgreementAlertContent` 是完整示例：富文本条款 + 可点击链接 + 双按钮，对应参考工程的「用户协议弹窗」。

## 调度策略

```swift
center.policy = .replace  // 默认：新弹窗直接替换
center.policy = .enqueue  // 排队：前一个关闭后依次展示
```

Toast 的自动消失采用**令牌机制**：快速连发多条时，旧定时器发现令牌失效不会误关新弹窗（参考实现经验保留）。

## 测试

```bash
swift test   # 9 个用例：展示/替换/队列/Loading 替换/自动消失令牌/倒计时/按 id 关闭
```
