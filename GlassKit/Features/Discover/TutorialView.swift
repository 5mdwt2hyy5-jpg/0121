import SwiftUI

/// Tutorial tab. It deliberately contains no changelog or design-principle copy;
/// those live under Me → Version & changelog. Text stays short and practical.
struct TutorialView: View {
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    article(
                        t("1. 选择主题", "1. Pick a theme"),
                        t("在资源页打开任意主题，切换目标 App（微信、QQ、抖音或自定义），先看效果演示。", "Open a theme in Resources, choose the target app (WeChat, QQ, Douyin or custom), and review its demo.")
                    )
                    article(
                        t("2. 保存主题", "2. Save the theme"),
                        t("保存到“我的主题”时会生成配套图片。之后可在美化页编辑左右气泡、颜色、背景和素材。", "Saving to My themes generates matching images. You can then edit left/right bubbles, colours, background and assets in Beauty.")
                    )
                    article(
                        t("3. 导入 IPA", "3. Import an IPA"),
                        t("在美化或资源页顶部的 IPA 卡片选择文件。导入后可分析、替换图片、重新打包并导出。", "Choose a file in the IPA card at the top of Beauty or Resources. You can analyse, replace images, repack and export.")
                    )
                    article(
                        t("4. 检测", "4. Check"),
                        t("打开主题详情，点“检测应用环境”。默认使用爱思签名，不需要导入证书和描述文件；只有在“签名方式”中切换为自备证书时才检查这些文件。", "Open theme details and tap Check environment. 爱思 signing is the default, so no certificate or profile import is required; those are checked only when you switch Signing method to Own certificate.")
                    )
                    article(
                        t("5. 处理并安装", "5. Process and install"),
                        t("检测通过后进入处理：选择图片、替换 AppIcon 或其他散装图片、重新打包、导出。安装必须由爱思等系统工具完成。", "After passing, process: pick an image, replace AppIcon or other loose images, repack and export. Installation must be done by 爱思 or another system tool.")
                    )
                } header: {
                    Text(t("快速开始", "Quick start"))
                }

                Section {
                    article(
                        t("左右气泡", "Left and right bubbles"),
                        t("左右气泡可分别设置颜色、样式和图片。图片气泡按保护区域拉伸，避免圆角变形。", "Left and right bubbles have independent colours, styles and images. Image bubbles stretch with protected insets so corners do not distort.")
                    )
                    article(
                        t("演示界面", "Interactive demo"),
                        t("主题详情内可切换聊天、搜索、我的、底栏的模拟界面；聊天页点击可全屏。所有画面都是本应用内的模拟。", "Theme details can switch between chat, search, profile and tab bar simulations; the chat can be opened full screen. All of it is a simulation inside this app.")
                    )
                    article(
                        t("颜色和玻璃", "Colours and glass"),
                        t("颜色用于演示、主题配置和导出；当前处理只会替换 IPA 中的散装 PNG/JPEG，不会把颜色写进客户端。", "Colours drive the demo, configuration and export. Processing currently replaces only loose PNG/JPEG files in an IPA; it does not write colours into a client.")
                    )
                } header: {
                    Text(t("主题演示与编辑", "Theme demo and editing"))
                }

                Section {
                    article(
                        t("爱思签名（默认）", "爱思 signing (default)"),
                        t("无需在应用内导入证书或描述文件。处理完成后把 IPA 交给爱思，用你保存的 Apple ID 重签并安装。", "No certificate or profile import is needed in the app. After processing, give the IPA to 爱思 and re-sign with your saved Apple ID.")
                    )
                    article(
                        t("自备证书", "Own certificate"),
                        t("如果切换到自备证书，检测才会检查 .cer、描述文件和 Team。导入证书不会获得目标 App 的 App Groups 或 Entitlements。", "Only if you switch to Own certificate does detection check .cer files, profiles and Team. Importing a certificate never grants the target app's App Groups or entitlements.")
                    )
                    article(
                        t("免费 Apple ID 的限制", "Free Apple ID limits"),
                        t("免费 Apple ID 只能为你自己的 Bundle ID 创建描述文件，不能为微信、QQ、抖音的 Bundle ID 创建；给修改版客户端重签可能失败或需要改 Bundle ID，可能导致无法登录。", "A free Apple ID can only create profiles for your own bundle IDs, not WeChat's, QQ's or Douyin's. Re-signing a modified client may fail or require changing the bundle ID, which may break login.")
                    )
                } header: {
                    Text(t("检测、证书与权限", "Checks, certificates and permissions"))
                }

                Section {
                    article(
                        t("散装图片替换", "Loose image replacement"),
                        t("支持替换 Payload 内的 PNG/JPEG，自动按原尺寸缩放并重新打包；输出一定未签名，需要重签。", "PNG/JPEG files under Payload can be replaced, scaled to the original dimensions and repacked; the output is always unsigned and needs re-signing.")
                    )
                    article(
                        t("Assets.car 与图标", "Assets.car and icons"),
                        t("如果 IPA 包含 Assets.car，桌面图标主要由编译后的资源目录渲染；替换 AppIcon*.png 不保证生效。当前只检测并提示，不修改 Assets.car。", "If the IPA has Assets.car, the home icon is mainly rendered from the compiled catalog; replacing AppIcon*.png is not guaranteed to work. It is detected and explained, not modified.")
                    )
                    article(
                        t("不能直接安装", "No direct install"),
                        t("iOS 不允许一个 App 安装另一个 IPA。本应用只能导入、分析、处理和导出；安装由爱思等系统工具完成。", "iOS does not let one app install another IPA. This app imports, analyses, processes and exports; installation is done by 爱思 or another system tool.")
                    )
                } header: {
                    Text(t("IPA 处理与安装", "IPA processing and installation"))
                }

                Section {
                    article(
                        t("检测通过但效果不明显？", "Detection passed but little changed?"),
                        t("当前只替换散装图片。颜色、气泡、字体需要客户端插件或修改版客户端，尚未实现。", "Only loose images are replaced. Colours, bubbles and fonts need a client plugin or modified client, which is not implemented.")
                    )
                    article(
                        t("桌面图标没变？", "Home icon unchanged?"),
                        t("查看检测中的“图标资源”：提示由 Assets.car 管理时，替换 PNG 不会改变桌面图标。", "Check Icon assets in detection: when it says Assets.car, replacing PNGs will not change the home icon.")
                    )
                    article(
                        t("更新后数据会丢失吗？", "Will an update erase data?"),
                        t("保持同一 Bundle ID 并覆盖安装不会清除本地数据；不要卸载旧版。", "Overwrite-installing with the same bundle ID keeps local data; do not uninstall the old version.")
                    )
                } header: {
                    Text(t("常见问题", "FAQ"))
                }

                Section {
                    Text(t("不提供免签安装，不伪造企业证书，不绕过签名、沙盒或系统权限保护。", "No unsigned install, no forged enterprise certificate and no bypassing of signing, sandboxing or system permission checks."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } header: {
                    Text(t("边界", "Boundaries"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(t("教程", "Tutorials"))
        }
    }

    private func article(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline.weight(.medium))
            Text(body)
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 2)
    }
}
