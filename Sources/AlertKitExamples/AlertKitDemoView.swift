//
//  AlertKitDemoView.swift
//  AlertKitExamples
//

import SwiftUI
import AlertKit

/// 演示页：把 AlertKit 的所有能力过一遍，可直接拷进任意工程验证。
public struct AlertKitDemoView: View {
    public let center: AlertCenter
    @State private var loadingHandle: AlertHandle?

    public init(center: AlertCenter = .shared) {
        self.center = center
    }

    public var body: some View {
        List {
            Section("Toast（不拦截触摸、自动消失）") {
                demo("成功 Toast") { center.success("已保存") }
                demo("失败 Toast") { center.failure("网络请求失败") }
                demo("警告 Toast") { center.warning("存储空间不足") }
                demo("信息 Toast") { center.info("新版本已发布") }
                demo("底部 Toast") { center.toast("已复制", position: .bottom) }
            }

            Section("Loading") {
                demo("Loading 2 秒") {
                    let handle = center.loading("加载中…")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        handle.dismiss()
                    }
                }
            }

            Section("卡片弹窗") {
                demo("单按钮") {
                    center.alert(
                        title: "提示",
                        message: "当前已是最新版本。",
                        severity: .info
                    )
                }
                demo("双按钮") {
                    center.alert(
                        title: "删除确认",
                        message: "删除后无法恢复，确定要删除吗？",
                        severity: .warning,
                        buttons: [.cancel(), .destructive("删除") {
                            center.success("已删除")
                        }]
                    )
                }
                demo("倒计时按钮（5 秒后可点）") {
                    center.alert(
                        title: "新手引导",
                        message: "请阅读完以下说明后继续。",
                        buttons: [
                            .countdown(seconds: 5, title: "我知道了", format: "请稍候 %ds") {
                                center.success("完成")
                            }
                        ]
                    )
                }
                demo("队列模式演示（3 条排队展示）") {
                    center.policy = .enqueue
                    center.info("第 1 条")
                    center.success("第 2 条")
                    center.warning("第 3 条")
                    // 演示完恢复替换模式
                    DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
                        center.policy = .replace
                    }
                }
            }

            Section("自定义内容") {
                demo("用户协议弹窗") {
                    center.present(.agreement(
                        info: AgreementInfo(
                            terms: [
                                "使用本应用前请阅读并同意《隐私政策》。",
                                "使用本应用前请阅读并同意《服务条款》。",
                            ],
                            privacyKeyword: "《隐私政策》",
                            serviceKeyword: "《服务条款》",
                            privacyLink: "https://example.com/privacy",
                            serviceLink: "https://example.com/terms"
                        ),
                        onAgree: { center.success("已同意") },
                        onDecline: { center.warning("需要同意协议才能使用") }
                    ))
                }
            }
        }
        .navigationTitle("AlertKit Demo")
    }

    private func demo(_ title: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            Text(title)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundColor(.primary)
    }
}
