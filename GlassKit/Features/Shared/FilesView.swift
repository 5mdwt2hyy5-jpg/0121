import SwiftUI

/// Files tab: one IPA import entry, quick start, theme studio, IPA workbench and
/// FAQ. It deliberately does not repeat import or analysis entry points.
struct FilesView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    IPACard()
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } header: {
                    Text(t("导入 IPA", "Import IPA"))
                } footer: {
                    Text(t("这里只保留一个主要导入入口；导入后可分析、处理、封装和导出，安装仍需外部重签。",
                           "This is the only main import entry. After import you can analyse, process, repack and export; installation still needs external re-signing."))
                }

                Section {
                    if container.analysisStore.analyses.isEmpty {
                        Text(t("还没有 IPA 项目。导入后会在这里显示应用信息、处理状态和签名状态。", "No IPA projects yet. Import one to see app info, processing status and signing state here."))
                            .font(.footnote)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    } else {
                        ForEach(container.analysisStore.analyses) { analysis in
                            NavigationLink {
                                IPAProcessView(analysis: analysis)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "doc.zipper")
                                        .font(.title3)
                                        .foregroundStyle(GlassTheme.Palette.accent)
                                        .frame(width: 30)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(analysis.fileName)
                                            .font(.subheadline)
                                            .lineLimit(1)
                                        Text(projectSubtitle(analysis))
                                            .font(.caption)
                                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                                            .lineLimit(1)
                                        Text("\(analysis.status.localizedTitle.value(for: language)) · " + t("未签名", "Unsigned"))
                                            .font(.caption2)
                                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption2)
                                        .foregroundStyle(GlassTheme.Palette.textTertiary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                } header: {
                    Text(t("IPA 项目", "IPA projects"))
                } footer: {
                    Text(t("项目卡片显示应用信息、版本、文件大小、分析和处理状态；导出为未签名 IPA，不要求证书。", "Project cards show app info, version, size, analysis and processing state; export is unsigned and needs no certificate."))
                }

                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        step(1, t("导入原始或已美化的 IPA。", "Import an original or already-themed IPA."))
                        step(2, t("在资源页的应用详情中选择或制作主题。", "Choose or create a theme in the app detail under Resources."))
                        step(3, t("在 IPA 处理与签名检测中检查资源、权限和签名状态。", "Check resources, permissions and signing in the IPA workbench."))
                        step(4, t("导出修改后的未签名 IPA，再用爱思重签安装。", "Export the unsigned IPA, then re-sign and install with 爱思."))
                    }
                } header: {
                    Text(t("快速开始", "Quick start"))
                }

                Section {
                    NavigationLink {
                        IPAWorkbenchView()
                    } label: {
                        Label(t("IPA 处理与签名检测", "IPA processing & signing check"), systemImage: "hammer")
                    }
                } header: {
                    Text(t("工作区", "Workspace"))
                }

                Section {
                    NavigationLink {
                        IPARecordsView()
                    } label: {
                        Label(t("IPA 处理记录", "IPA processing records"), systemImage: "doc.zipper")
                    }
                    NavigationLink {
                        ThemeRecordsView()
                    } label: {
                        Label(t("主题制作记录", "Theme records"), systemImage: "paintpalette")
                    }
                    NavigationLink {
                        DetectionReportsView()
                    } label: {
                        Label(t("主题检测报告", "Theme detection reports"), systemImage: "checkmark.shield")
                    }
                    NavigationLink {
                        ActivityLogView()
                    } label: {
                        Label(t("操作记录", "Activity log"), systemImage: "clock.arrow.circlepath")
                    }
                    NavigationLink {
                        LocalDataView()
                    } label: {
                        Label(t("本地数据", "Local data"), systemImage: "folder")
                    }
                    NavigationLink {
                        BackupView()
                    } label: {
                        Label(t("备份与恢复", "Backup"), systemImage: "externaldrive")
                    }
                } header: {
                    Text(t("文件与记录", "Files & records"))
                }

                Section {
                    NavigationLink {
                        FAQView()
                    } label: {
                        HStack {
                            Image(systemName: "questionmark.circle")
                                .foregroundStyle(GlassTheme.Palette.accent)
                            Text(t("常见问题", "FAQ"))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption2)
                                .foregroundStyle(GlassTheme.Palette.textTertiary)
                        }
                    }
                } header: {
                    Text(t("帮助", "Help"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(t("文件", "Files"))
        }
    }

    private func projectSubtitle(_ analysis: IPAAnalysis) -> String {
        var parts: [String] = []
        if let version = analysis.version {
            parts.append("v\(version)" + (analysis.buildNumber.map { " (\($0))" } ?? ""))
        }
        if let bundle = analysis.bundleIdentifier { parts.append(bundle) }
        let size = ByteCountFormatter.string(fromByteCount: analysis.fileSize, countStyle: .file)
        parts.append(size)
        let modified = container.ipaProcessRecordStore.records.contains { $0.sourceFileName == analysis.fileName }
        parts.append(modified ? t("已修改 · 未签名", "Modified · unsigned") : t("仅分析", "Analysed only"))
        return parts.joined(separator: " · ")
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "\(number).circle.fill")
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.accent)
            Text(text)
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct ThemeStudioView: View {
    @Environment(AppSettings.self) private var settings
    @State private var channel: SocialChannel = .wechat

    init(initialChannel: SocialChannel = .wechat) {
        _channel = State(initialValue: initialChannel)
    }

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                Picker(t("目标 App", "Target app"), selection: $channel) {
                    Text("微信").tag(SocialChannel.wechat)
                    Text("QQ").tag(SocialChannel.qq)
                }
                .pickerStyle(.segmented)
            } header: {
                Text(t("选择平台", "Platform"))
            } footer: {
                Text(t("抖音模块已移除；自定义 App 入口已移除。", "The standalone Douyin module and custom-app entry have been removed."))
            }

            Section {
                ForEach(ThemePresetCatalog.all) { preset in
                    NavigationLink {
                        ThemeDetailView(preset: preset, initialChannel: channel)
                    } label: {
                        HStack {
                            Circle()
                                .fill(Color(hex: preset.primaryHex) ?? .accentColor)
                                .frame(width: 16, height: 16)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(preset.name.value(for: language))
                                Text(preset.detail.value(for: language))
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
            } header: {
                Text(t("内置主题", "Built-in themes"))
            } footer: {
                Text(t("点进主题后查看完整预览、保存或继续 DIY；不需要先导入 IPA。", "Open a theme to preview, save or edit; no IPA import is required."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("主题演示与编辑", "Theme demo & editing"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct IPAWorkbenchView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                if container.analysisStore.analyses.isEmpty {
                    Text(t("还没有 IPA。请先在文件页顶部导入。", "No IPA yet. Import one at the top of Files."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } else {
                    ForEach(container.analysisStore.analyses) { analysis in
                        NavigationLink {
                            IPAProcessView(analysis: analysis)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(analysis.fileName).font(.subheadline)
                                Text(analysis.status.localizedTitle.value(for: language))
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                        }
                    }
                }
            } header: {
                Text(t("IPA 资源处理", "IPA resource processing"))
            } footer: {
                Text(t("当前真实能力：替换 Payload 内散装 PNG/JPEG、重新封装、校验输出；不改 Assets.car、代码或二进制。",
                       "Current real capability: replace loose PNG/JPEG files under Payload, repack and verify; Assets.car, code and binaries are unchanged."))
            }

            Section {
                NavigationLink {
                    SigningView(embedsInNavigationStack: false)
                } label: {
                    Label(t("签名与权限检测", "Signing & permission check"), systemImage: "signature")
                }
                NavigationLink {
                    CertificatesView()
                } label: {
                    Label(t("证书与描述文件", "Certificates & profiles"), systemImage: "checkmark.seal")
                }
            } header: {
                Text(t("签名", "Signing"))
            } footer: {
                Text(t("应用内不执行代码签名；缺少签名材料不会影响已完成的 IPA 修改成果。", "The app does not perform code signing; missing signing material does not discard finished IPA modifications."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("IPA 处理与签名检测", "IPA processing & signing"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FAQView: View {
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                faq(t("预览等于已经生效吗？", "Does the preview mean it is applied?"),
                    t("不等于。所有预览都在本应用内渲染，只有目标 App 真实验证后才能标记生效。", "No. Every preview is rendered inside this app; only real verification in the target app can mark it applied."))
                faq(t("为什么不需要证书也能预览？", "Why can I preview without a certificate?"),
                    t("预览只读取本地主题配置；实际修改 IPA 和后续签名才需要相应材料。", "Preview only reads local theme data; modifying an IPA and signing need the relevant materials."))
                faq(t("修改 IPA 后为什么还要签名？", "Why re-sign after modifying an IPA?"),
                    t("文件变化会使原签名失效；需要合法证书和描述文件重新签名，本应用不执行签名。", "Changing files invalidates the existing signature; a lawful certificate and profile must re-sign it. This app does not sign."))
                faq(t("支持修改 Assets.car 吗？", "Can it modify Assets.car?"),
                    t("当前不支持，只检测并提示；替换散装图片可能影响桌面图标的效果有限。", "Currently no; it is only detected and explained. Loose image replacement has limited effect on the home icon."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("常见问题", "FAQ"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func faq(_ q: String, _ a: String) -> some View {
        DisclosureGroup {
            Text(a).font(.caption).foregroundStyle(GlassTheme.Palette.textSecondary)
        } label: {
            Text(q).font(.subheadline)
        }
    }
}
