import SwiftUI

/// Detail for a built-in theme: preview, supported surfaces, real requirements
/// and the entry point to the shared detection engine.
struct ThemeDetailView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let preset: ThemePreset
    @State private var channel: SocialChannel
    @State private var savedMessage: String?

    init(preset: ThemePreset, initialChannel: SocialChannel = .wechat) {
        self.preset = preset
        _channel = State(initialValue: initialChannel)
    }

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var scheme: BeautyScheme {
        preset.scheme(channel: channel, language: language)
    }

    private var adapter: any TargetAdapter { TargetAdapters.adapter(for: channel) }
    private var rule: AdaptationRule { AdaptationRuleCatalog.rule(for: scheme) }
    private var requirements: [ThemeRequirement] {
        container.themeDetectionEngine.requirements(for: scheme, language: language)
    }

    var body: some View {
        List {
            Section {
                Picker(t("目标 App", "Target app"), selection: $channel) {
                    ForEach(SocialChannel.allCases) { item in
                        Text(item.displayName.value(for: language)).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            }

            Section {
                BeautyPreviewCard(scheme: scheme)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            } header: {
                Text(t("主题预览", "Preview"))
            } footer: {
                Text(t("这是 GlassKit 内的模拟预览，不代表目标 App 已经应用。",
                       "This is a simulation inside GlassKit; it does not mean the target app has been themed."))
            }

            Section {
                ForEach(adapter.supportedList) { capability in
                    HStack(alignment: .firstTextBaseline) {
                        Text(capability.localizedTitle.value(for: language))
                            .font(.subheadline)
                        Spacer()
                        Text(adapter.requirement(for: capability).level.localizedTitle.value(for: language))
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                }
            } header: {
                Text(t("支持修改的界面", "Supported surfaces"))
            } footer: {
                Text(t("支持项也可能依赖插件或重签名；具体条件见下方权限清单。",
                       "Supported surfaces may still need a plugin or re-signing; see the requirements below."))
            }

            Section {
                ForEach(requirements) { requirement in
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(requirement.title)
                                .font(.subheadline)
                            if requirement.required {
                                Text(t("必需", "Required"))
                                    .font(.caption2)
                                    .foregroundStyle(GlassTheme.Palette.warning)
                            }
                        }
                        Text(requirement.detail)
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                }
            } header: {
                Text(t("所需文件与权限", "Required files and permissions"))
            }

            Section {
                LabeledContent(t("适配规则", "Rule"), value: rule.name.value(for: language))
                LabeledContent(t("规则版本", "Rule version"), value: rule.ruleVersion)
                LabeledContent(t("状态", "Status"), value: rule.verified ? t("已验证", "Verified") : t("研究中", "Researching"))
                ForEach(rule.knownIssues.indices, id: \.self) { index in
                    Text("• \(rule.knownIssues[index].value(for: language))")
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            } header: {
                Text(t("适配规则", "Adaptation rule"))
            }

            Section {
                NavigationLink {
                    ThemeDetectionView(scheme: scheme, themeTitle: preset.name.value(for: language))
                } label: {
                    Label(t("检测应用环境", "Check environment"), systemImage: "checkmark.shield")
                }

                Button {
                    saveTheme()
                } label: {
                    Label(t("保存到我的主题", "Save to my themes"), systemImage: "square.and.arrow.down")
                }

                if let savedMessage {
                    Text(savedMessage)
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.success)
                }
            } footer: {
                Text(t("检测会读取已导入的 IPA、证书、描述文件、插件与素材，不需要重复导入。",
                       "Detection reads the IPAs, certificates, profiles, plugins and assets you already imported."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(preset.name.value(for: language))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func saveTheme() {
        var copy = scheme
        copy.name = preset.name.value(for: language)
        switch container.beautyModel.save(copy) {
        case .created, .updated:
            savedMessage = t("已保存，可在美化页继续编辑。", "Saved; continue editing in Beauty.")
        case .invalidName:
            savedMessage = t("名称不能为空。", "Name cannot be empty.")
        case .failed:
            savedMessage = t("保存失败。", "Save failed.")
        }
    }
}
