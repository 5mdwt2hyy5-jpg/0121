import SwiftUI

/// Version history moved out of the old Discover page and into Me → Version.
struct VersionHistoryView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(AppContainer.self) private var container

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var appVersion: String {
        let version = container.bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let build = container.bundle.infoDictionary?["CFBundleVersion"] as? String ?? "—"
        return "\(version) (\(build))"
    }

    private var entries: [(String, String)] {
        [
            ("4.3.0", t("新增独立抖音应用入口：抖音预置官方图标；抖音气泡、顶栏、底栏、右侧按钮分别为独立编辑和组件预览页；气泡页移除 QQ/微信切换；抖音与 QQ/微信模块互不混用。",
                        "Added a separate Douyin app entry with its official icon; Douyin bubbles, top bar, bottom bar and right-side buttons each have separate editor/component-preview pages; removed the QQ/WeChat switch from the bubble page; Douyin and QQ/WeChat modules are no longer mixed.")),
            ("4.2.0", t("应用显示名改为 Beautify，重做美化主题图标；移除气泡实时预览留白并精修各页边角间距；版本更新日志移入关于 Beautify；隐藏赞助入口；版本号移到我的页底部居中纯文字；关于页删除旧隐私与当前阶段，新增底部无边框隐私与安全说明。",
                        "Display name changed to Beautify and app icon redesigned around beautification; bubble live preview whitespace removed and page corners/spacing polished; version history moved into About Beautify; Sponsor hidden; version moved to the bottom of Me as plain centred text; About removes old privacy/phase sections and adds an unframed privacy & security statement at the bottom.")),
            ("4.1.0", t("删除气泡消息长度等无效选择；删除 QQ 个性气泡内置风格；气泡预览改为组件级并优化边框；导航栏加入背景/搜索框；新增底栏选中颜色；导航栏和底栏加入模块级内置风格预设，不再选择全局主题。",
                        "Removed bubble length choices with no real effect; removed the built-in QQ bubble style; bubble preview is component-level with improved framing; navigation includes background/search; bottom bar gains selected colour; navigation and bottom bar get module-level built-in styles instead of a global theme.")),
            ("4.0.0", t("删除旧整机模拟预览；气泡、导航栏、字体、底栏各自使用组件级预览；新增底栏宽度/高度/间距/颜色/玻璃设置；模块页读取导入 IPA 内的散装气泡/导航/底栏/字体资源并列在预览页；DIY 与主题记录使用组件预览切换。",
                        "Removed old whole-app mock preview; bubbles, navigation, typography and bottom bar each use component previews; added bottom-bar width/height/spacing/colours/glass settings; module pages read loose bubble/navigation/bottom-bar/font resources from the imported IPA and list them in the preview page; DIY and theme records use a component-preview switch.")),
            ("3.9.0", t("详情页把气泡、导航栏、字体拆成独立编辑与预览入口；DIY 上移；移除顶部 IPA 修改按钮，改为保存主题后根据文件页是否已导入 IPA 显示入口或提示。",
                        "Detail page splits bubbles, navigation bar and typography into separate editor/preview entries; DIY moved up; top IPA modify button removed; after saving a theme, the IPA entry/prompt appears based on whether an IPA was imported in Files.")),
            ("3.8.0", t("从应用工作流移除签名状态与签名设置入口；未签名 IPA 的导入、编辑、替换、封装和导出成为唯一核心流程；签名由用户在外部完成。",
                        "Removed signing status/settings entries from the app workflow; importing, editing, replacing, repacking and exporting an unsigned IPA is now the sole core flow; users sign externally.")),
            ("3.7.0", t("内置主题、抖音和自定义 App 的编辑入口已删除；核心流程聚焦导入已解密 IPA 并修改资源；DIY 移到详情核心区顶部；自定义主题资源工作区、主题演示与编辑页删除。",
                        "Built-in theme, Douyin and custom-app editing entries removed; core flow is importing a decrypted IPA and modifying resources; DIY moved to the top of the detail core area; custom theme workspace and theme demo/edit pages removed.")),
            ("3.6.0", t("详情页居中图标与纯文字状态；核心功能合并为自定义；主题导入导出与 IPA 实际资源预览；移除我的主题/DIY记录分组/重复入口；我的页精简并移除外观与重复帮助；QQ/微信图标改为 App Store 公开图标。",
                        "Detail page centred icon and plain status text; core functions consolidated into Customize; theme import/export and actual IPA resource preview; removed My Themes/DIY group/duplicate entries; Me page reduced and appearance/duplicate Help removed; QQ/WeChat icons now from public App Store listings.")),
            ("3.5.0", t("新增左右气泡背景 PNG 生成器（无文字、透明背景），可在 IPA 处理中按左侧/右侧生成并写入用户选定的资源路径，再重新封装。",
                        "Added left/right bubble background PNG generator (no text, transparent) for IPA processing: generate per side, write to a user-selected resource path and repack.")),
            ("3.4.0", t("QQ/微信工作区改为系统外观原生列表：应用信息、核心功能、主题资源、预览、DIY、签名设置；应用图标只从导入 IPA 提取，未导入显示占位图标；文件页增加 IPA 项目管理；我的页恢复设备信息与帮助。",
                        "QQ/WeChat workspaces now use a native system-appearance list: app info, core functions, theme resources, preview, DIY and signing; app icons are extracted only from an imported IPA, otherwise placeholders; Files adds IPA project management; Me restores device info and Help.")),
            ("3.3.1", t("资源页顶部精简为手机型号/iOS 版本与 QQ、微信两个应用入口。", "Resources top simplified to phone/iOS version and the QQ/WeChat entries.")),
            ("3.3.0", t("删除资源页“我的主题/本地素材/能力与权限”入口（功能保留或按需求移除矩阵）；IPA 处理增加气泡资源候选检查，明确 Assets.car、代码绘制和客户端主题目录的限制。",
                        "Removed Resources entries for My Themes, Local Assets and Capability & Permissions (functionality retained or matrix removed as requested); IPA processing now audits bubble-resource candidates and states Assets.car/code-drawn/client-theme limitations.")),
            ("3.2.0", t("资源页改为应用选择卡片布局；QQ/微信详情页改为深色玻璃样式，包含大图标、状态胶囊、分段切换与账号未接入说明。",
                        "Resources now uses the app-selector card layout; QQ/WeChat detail pages use the dark glass style with large icons, status chips, segmented sections and an honest account-not-connected note.")),
            ("3.1.0", t("IPA 处理结果持久化与独立记录；IPA 处理页可从已保存主题选择气泡图片写入指定资源路径；显示识别到的应用和未签名状态。",
                        "Persisted IPA processing results and separate records; IPA processing can use a saved theme's bubble image for a chosen resource path; shows the recognized app and unsigned state.")),
            ("3.0.0", t("三栏导航（资源/文件/我的）；资源页应用图标与独立 QQ/微信详情页；主题记录与 IPA 记录分开；删除独立美化页、发现页、抖音入口和重复 IPA 入口；文件页统一导入与工作区。",
                        "Three-tab navigation (Resources/Files/Me); QQ/WeChat icons and independent detail pages; separate theme and IPA records; removed standalone Beauty, Discover, Douyin and duplicate IPA entries; unified Files import and workspace.")),
            ("2.8.0", t("接入 Apple Image Playground 系统生成模型（需 iOS 18.2+ 与 Apple Intelligence 支持设备），生成背景后本地分析成可编辑气泡；预览支持主题背景图片；恢复 Xcode 26 构建。",
                        "Integrated Apple Image Playground system generation (iOS 18.2+ with Apple Intelligence devices); generated backgrounds are analysed locally into editable bubbles; previews render theme background images; Xcode 26 build restored.")),
            ("2.7.0", t("美化页自动显示兼容性摘要：本地预览可用；实际应用需 IPA/重签或当前不支持；无需用户手动跑完整技术检测。",
                        "Beauty now shows an automatic compatibility summary: local preview is ready; real application needs IPA/re-signing or is unsupported; no manual full technical scan required.")),
            ("2.6.0", t("主题包 v2：background / bubble_sent / bubble_received / decorations / stickers / icons / preview / fonts 目录结构，校验主题与资源，生成预览 PNG；兼容旧主题包读取。",
                        "Theme package v2: background, bubble_sent, bubble_received, decorations, stickers, icons, preview and fonts folders; validates theme and assets and generates a preview PNG; legacy packages still read.")),
            ("2.5.0", t("六大主题改为独立视觉语言（原生蓝灰/QQ兔猫/玻璃/云朵爱心/动漫/黑白极简）；玻璃气泡增加高光与层次；生成气泡改为透明 PNG；移除未使用的旧预览与发现页代码。",
                        "Six themes now have independent visual languages (native blue-grey, QQ bunny/cat, glass, cloud/heart, anime, monochrome minimal); glass bubbles add specular layers; generated bubbles are transparent PNGs; unused legacy preview and Discover code removed.")),
            ("2.4.0", t("参考图本地分析：Vision 主体抠图 + 颜色聚类，生成可编辑气泡并显示实际匹配度；不保证 90 分。",
                        "Local reference analysis: Vision subject cutout + colour clustering creates an editable bubble and shows the measured match; 90% is not guaranteed.")),
            ("2.3.0", t("气泡工坊并入资源页；新增多层装饰（花瓣/树叶/蝴蝶结/动物/图片）、左右独立与同步；新增能力权限矩阵和工程审计。",
                        "Bubble Studio moved into Resources; multiple decoration layers (petals/leaves/bows/animals/images), independent left/right editing and sync; capability matrix and engineering audit added.")),
            ("2.2.0", t("全屏预览改为可操作的分 App 界面：微信/QQ 聊天列表与对话、抖音视频页点赞；气泡、背景、导航和底栏按主题渲染。",
                        "Full preview is now an interactive per-app interface: WeChat/QQ chat list and conversation, Douyin feed like button; bubbles, background, navigation and tab bar render from the theme.")),
            ("2.1.0", t("控件与悬浮操作恢复原生液态玻璃（不再分三级）；图标改为双气泡；气泡工坊按 App 区分可用设计；微信/QQ/抖音使用各自界面演示。",
                        "Controls and floating actions use native Liquid Glass again (no three-tier split); the icon is now two bubbles; Bubble Studio filters designs per app; WeChat/QQ/Douyin each use their own interface demo.")),
            ("2.0.0", t("独立气泡渲染器；18 款原创气泡；气泡工坊与可视化编辑；预览不依赖 IPA/证书/描述文件。",
                        "Standalone bubble renderer; 18 original bubbles; Bubble Studio and visual editing; previews need no IPA, certificate or profile.")),
            ("1.9.0", t("可点击主题演示；默认使用爱思签名，不再要求导入证书/描述文件；发现页改为教程；版本记录移到本页。", "Tappable theme demos; 爱思 signing is the default and no longer asks for certificate/profile import; Discover became Tutorials; version history moved here.")),
            ("1.8.0", t("预览卡重做并可点击进入全屏；新增 IPA 安装说明。", "Redesigned tappable preview cards with full-screen navigation; added the IPA install guide.")),
            ("1.7.0", t("检测 Assets.car 图标机制；支持批量替换散装 AppIcon；相关提示更明确。", "Detect the Assets.car icon mechanism; batch replacement for loose AppIcon files; clearer warnings.")),
            ("1.6.0", t("新增证书与权限说明；内置主题保存时生成配套图片；资源页顶部增加 IPA 导入；移除提醒中的软件名。", "Added certificate/permission guidance; generated theme images on save; IPA import at the top of Resources; removed the app name from messages.")),
            ("1.5.0", t("iOS 27 / iOS 26 / iOS 18 及以下三级控件策略；悬浮玻璃按钮。", "Three control tiers for iOS 27 / iOS 26 / iOS 18 and below; floating glass action.")),
            ("1.4.0", t("主题应用检测中心；用户主题详情与检测入口；检测报告保存到操作记录。", "Theme application detection center; details and detection for user themes; reports stored in activity history.")),
            ("1.3.0", t("四板块导航；资源中心；证书与描述文件；设备信息紧凑条；IPA 文件卡片。", "Four-section navigation; resource hub; certificates and profiles; compact device strip; IPA file card.")),
            ("1.2.0", t("IPA 图片资源重打包管线；输出结构校验。", "IPA image repack pipeline; output structure verification.")),
            ("1.1.1", t("主题包 .glasstheme 导出/导入，包含图片、清单与校验。", ".glasstheme export/import with images, manifest and checksums.")),
            ("1.0.0", t("首个可用版本：主题、插件、IPA 分析、签名环境检查。", "First usable release: themes, plugins, IPA analysis and signing environment checks."))
        ]
    }

    var body: some View {
        List {
            Section {
                LabeledContent(t("当前版本", "Current version"), value: appVersion)
            }

            Section {
                ForEach(entries.indices, id: \.self) { index in
                    let entry = entries[index]
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.0)
                            .font(.subheadline.weight(.semibold))
                        Text(entry.1)
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                    }
                    .padding(.vertical, 2)
                }
            } header: {
                Text(t("更新日志", "Changelog"))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("版本与更新日志", "Version & changelog"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
