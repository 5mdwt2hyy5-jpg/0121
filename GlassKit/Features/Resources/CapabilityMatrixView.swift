import SwiftUI

/// Honest capability and dependency matrix. Statuses describe what is actually
/// present in this build; preview and planned features are never marked applied.
struct CapabilityMatrixView: View {
    @Environment(AppSettings.self) private var settings

    enum Status: String, CaseIterable {
        case implemented
        case verified
        case localOnly
        case needsConfig
        case researching
        case unsupported
        case failed

        var title: LocalizedText {
            switch self {
            case .implemented: LocalizedText(zhHans: "已实现", en: "Implemented")
            case .verified: LocalizedText(zhHans: "已验证可用", en: "Verified")
            case .localOnly: LocalizedText(zhHans: "仅本地预览", en: "Local preview only")
            case .needsConfig: LocalizedText(zhHans: "需要配置", en: "Needs configuration")
            case .researching: LocalizedText(zhHans: "研究中", en: "Researching")
            case .unsupported: LocalizedText(zhHans: "当前不支持", en: "Not supported")
            case .failed: LocalizedText(zhHans: "测试失败", en: "Test failed")
            }
        }
    }

    struct Row: Identifiable {
        let id = UUID()
        let capability: String
        let platform: String
        let status: Status
        let needsIPA: Bool
        let needsCertificate: Bool
        let needsProfile: Bool
        let needsPlugin: Bool
        let needsResign: Bool
        let missing: String
        let reason: String
        let solution: String
        let verified: String
    }

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var rows: [Row] {
        [
            Row(capability: t("本地主题预览", "Local theme preview"), platform: t("微信 / QQ / 抖音", "WeChat / QQ / Douyin"), status: .implemented,
                needsIPA: false, needsCertificate: false, needsProfile: false, needsPlugin: false, needsResign: false,
                missing: t("无", "None"),
                reason: t("使用 SwiftUI 组件和主题配置离线渲染，不读取 IPA、证书或描述文件。", "Rendered offline from SwiftUI components and theme configuration; no IPA, certificate or profile is read."),
                solution: t("直接使用气泡工坊和预览。", "Use Bubble Studio and preview directly."),
                verified: t("已实现；未在三个客户端内验证。", "Implemented; not verified inside the three clients.")),
            Row(capability: t("气泡视觉定制（本地）", "Bubble visual customisation (local)"), platform: t("微信 / QQ", "WeChat / QQ"), status: .localOnly,
                needsIPA: false, needsCertificate: false, needsProfile: false, needsPlugin: false, needsResign: false,
                missing: t("无", "None"),
                reason: t("形状、颜色、装饰图层、嵌入素材和动画只保存在本应用主题里。", "Shapes, colours, decoration layers, embedded assets and animation exist only in this app's theme."),
                solution: t("在气泡工坊制作并保存。", "Create and save in Bubble Studio."),
                verified: t("已实现本地渲染；不代表客户端生效。", "Local rendering implemented; does not mean the client applies it.")),
            Row(capability: t("参考图生成气泡方案", "Generate a bubble scheme from a reference"), platform: t("微信 / QQ（抖音仅配色参考）", "WeChat / QQ (Douyin colours only)"), status: .implemented,
                needsIPA: false, needsCertificate: false, needsProfile: false, needsPlugin: false, needsResign: false,
                missing: t("无；可手动修正", "None; editable"),
                reason: t("本机 Vision 前景抠图与颜色聚类生成主题；不上传图片。", "On-device Vision foreground cutout and colour clustering generate the theme; nothing is uploaded."),
                solution: t("在气泡工坊导入参考图并编辑结果。", "Import a reference in Bubble Studio and edit the result."),
                verified: t("已实现本地分析；评分为近似匹配，未验证 90% 相似度保证。", "Local analysis implemented; the score is approximate and no 90% guarantee is verified.")),
            Row(capability: t("微信气泡实际应用", "Apply WeChat bubbles for real"), platform: t("微信", "WeChat"), status: .researching,
                needsIPA: true, needsCertificate: true, needsProfile: true, needsPlugin: true, needsResign: true,
                missing: t("已验证的微信气泡适配插件、可替换的资源清单、签名配置。", "A verified WeChat bubble adapter plugin, a modifiable resource list and signing configuration."),
                reason: t("当前没有已验证的微信气泡资源/插件适配实现。", "No verified WeChat bubble resource or plugin adaptation exists."),
                solution: t("需要合法提供的插件和匹配的签名资料；本应用不注入插件。", "Requires a lawfully supplied plugin and matching signing material; this app does not inject plugins."),
                verified: t("未在微信中验证。", "Not verified in WeChat.")),
            Row(capability: t("QQ 个性气泡实际应用", "Apply QQ bubbles for real"), platform: t("QQ", "QQ"), status: .researching,
                needsIPA: true, needsCertificate: true, needsProfile: true, needsPlugin: true, needsResign: true,
                missing: t("已验证的 QQ 气泡资源格式和适配插件。", "A verified QQ bubble resource format and adapter plugin."),
                reason: t("QQ 的特殊气泡、卡通气泡和主题结构尚未完成实测。", "QQ's special/cartoon bubbles and theme structure have not been tested end-to-end."),
                solution: t("需要合法插件与目标版本验证。", "Requires a lawful plugin and target-version verification."),
                verified: t("未在 QQ 中验证。", "Not verified in QQ.")),
            Row(capability: t("抖音气泡定制", "Douyin bubble customisation"), platform: t("抖音", "Douyin"), status: .unsupported,
                needsIPA: false, needsCertificate: false, needsProfile: false, needsPlugin: false, needsResign: false,
                missing: t("抖音没有聊天界面。", "Douyin has no chat UI."),
                reason: t("气泡不适用于抖音，不能套用微信/QQ 气泡配置。", "Bubbles do not apply to Douyin and must not reuse WeChat/QQ bubble settings."),
                solution: t("使用抖音底栏与颜色相关能力。", "Use Douyin tab-bar and colour capabilities."),
                verified: t("不适用。", "Not applicable.")),
            Row(capability: t("底栏与图标颜色美化", "Tab bar and icon colour theming"), platform: t("微信 / QQ / 抖音", "WeChat / QQ / Douyin"), status: .researching,
                needsIPA: true, needsCertificate: true, needsProfile: true, needsPlugin: true, needsResign: true,
                missing: t("各客户端已验证的资源清单和适配规则。", "Verified resource lists and adaptation rules for each client."),
                reason: t("本地预览能显示底栏配色，但客户端底栏资源尚未验证可修改。", "The local preview shows tab-bar colours, but the clients' tab-bar resources have not been verified as modifiable."),
                solution: t("需要按客户端版本逐个验证资源。", "Needs per-version resource verification for each client."),
                verified: t("仅本地预览。", "Local preview only.")),
            Row(capability: t("透明 / 磨砂 / 玻璃材质", "Translucent / frosted / glass material"), platform: t("微信", "WeChat"), status: .researching,
                needsIPA: true, needsCertificate: true, needsProfile: true, needsPlugin: true, needsResign: true,
                missing: t("已验证的微信毛玻璃插件或资源。", "A verified WeChat glass plugin or resources."),
                reason: t("本地渲染支持材质，但微信客户端生效方式未验证。", "Local rendering supports materials, but client-side application in WeChat is unverified."),
                solution: t("需要合法插件并验证目标版本。", "Requires a lawful plugin and target-version testing."),
                verified: t("未在微信中验证。", "Not verified in WeChat.")),
            Row(capability: t("透明 / 磨砂 / 玻璃材质", "Translucent / frosted / glass material"), platform: t("QQ / 抖音", "QQ / Douyin"), status: .unsupported,
                needsIPA: false, needsCertificate: false, needsProfile: false, needsPlugin: false, needsResign: false,
                missing: t("适配器声明没有公开的材质适配方式。", "The adapters report no public material adaptation."),
                reason: t("QQ 和抖音的适配器都不支持毛玻璃能力，因此不提供该开关。", "Both adapters report no glass capability, so the control is not offered."),
                solution: t("不支持；不要用微信配置代替。", "Not supported; do not substitute WeChat settings."),
                verified: t("适配器声明，未验证。", "Adapter declaration; unverified.")),
            Row(capability: t("IPA 散装图片替换", "IPA loose image replacement"), platform: t("通用", "All"), status: .implemented,
                needsIPA: true, needsCertificate: false, needsProfile: false, needsPlugin: false, needsResign: true,
                missing: t("输出后需要外部重新签名。", "The output needs external re-signing."),
                reason: t("只替换 Payload 内的散装 PNG/JPEG，不修改 Assets.car 或代码。", "Only loose PNG/JPEG files under Payload are replaced; Assets.car and code are untouched."),
                solution: t("导入目标 IPA，处理后由爱思等工具重签。", "Import the target IPA, process it, then re-sign externally."),
                verified: t("文件结构测试通过；未在真机验证显示效果。", "Structure tests pass; visual result not verified on device.")),
            Row(capability: t("IPA 重新签名", "IPA re-signing"), platform: t("通用", "All"), status: .researching,
                needsIPA: true, needsCertificate: true, needsProfile: true, needsPlugin: false, needsResign: true,
                missing: t("真实验证过的签名配置；本应用内未执行签名。", "Verified signing configuration; signing is not executed inside this app."),
                reason: t("签名流程需要合法证书、描述文件和匹配的 Bundle ID/Entitlements。", "Signing needs a lawful certificate, profile and matching bundle ID/entitlements."),
                solution: t("使用爱思等外部工具，或已配置的合法签名流程。", "Use 爱思 or an externally configured lawful signing flow."),
                verified: t("未用真实证书验证；不要当作已支持。", "Not verified with a real certificate; do not treat as supported.")),
            Row(capability: t("安装 IPA", "Install IPA"), platform: t("通用", "All"), status: .unsupported,
                needsIPA: true, needsCertificate: false, needsProfile: false, needsPlugin: false, needsResign: true,
                missing: t("iOS 不允许本应用安装其他 IPA。", "iOS does not allow this app to install another IPA."),
                reason: t("沙盒和签名规则限制；没有可用的公开安装 API。", "Sandbox and signing rules; no public install API exists."),
                solution: t("由爱思、AltStore 等外部工具或系统入口安装。", "Install through 爱思, AltStore or another system path."),
                verified: t("不适用。", "Not applicable."))
        ]
    }

    var body: some View {
        List {
            Section {
                Text(t("状态只描述当前构建的真实情况。预览、计划、未实测规则都不会标记为已支持。",
                       "Statuses describe the current build only. Previews, plans and untested rules are never marked supported."))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }

            ForEach(rows) { row in
                Section {
                    DisclosureGroup {
                        detail(t("需要 IPA", "Needs IPA"), row.needsIPA ? t("是", "Yes") : t("否", "No"))
                        detail(t("需要证书", "Needs certificate"), row.needsCertificate ? t("是", "Yes") : t("否", "No"))
                        detail(t("需要描述文件", "Needs profile"), row.needsProfile ? t("是", "Yes") : t("否", "No"))
                        detail(t("需要插件", "Needs plugin"), row.needsPlugin ? t("是", "Yes") : t("否", "No"))
                        detail(t("需要重签名", "Needs re-signing"), row.needsResign ? t("是", "Yes") : t("否", "No"))
                        detail(t("缺少什么", "Missing"), row.missing)
                        detail(t("为什么需要", "Why"), row.reason)
                        detail(t("合法解决方法", "Lawful solution"), row.solution)
                        detail(t("验证情况", "Verification"), row.verified)
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(row.platform) · \(row.capability)")
                                .font(.subheadline.weight(.medium))
                            Text(row.status.title.value(for: language))
                                .font(.caption)
                                .foregroundStyle(tint(row.status))
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("能力与权限矩阵", "Capability & permission matrix"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func detail(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label)
                .font(.caption.weight(.medium))
                .frame(width: 88, alignment: .leading)
            Text(value)
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func tint(_ status: Status) -> Color {
        switch status {
        case .implemented, .verified: GlassTheme.Palette.success
        case .localOnly: GlassTheme.Palette.accent
        case .needsConfig, .researching: GlassTheme.Palette.warning
        case .unsupported, .failed: GlassTheme.Palette.danger
        }
    }
}
