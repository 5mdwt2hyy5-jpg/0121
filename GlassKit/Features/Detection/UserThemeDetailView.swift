import SwiftUI

/// Detail for a theme the user saved. It reuses the same detection engine and
/// never claims that previewing equals applying.
struct UserThemeDetailView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var scheme: BeautyScheme
    @State private var showEditor = false
    @State private var showDeleteConfirmation = false

    init(scheme: BeautyScheme) {
        _scheme = State(initialValue: scheme)
    }

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var adapter: any TargetAdapter { TargetAdapters.adapter(for: scheme.channel) }
    private var rule: AdaptationRule { AdaptationRuleCatalog.rule(for: scheme) }
    private var requirements: [ThemeRequirement] {
        container.themeDetectionEngine.requirements(for: scheme, language: language)
    }

    var body: some View {
        List {
            Section {
                NavigationLink {
                    BeautyFullPreviewView(scheme: scheme)
                } label: {
                    BeautyPreviewCard(scheme: scheme)
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            } header: {
                Text(t("主题预览", "Preview"))
            } footer: {
                Text(t("本应用内模拟预览；不代表目标 App 已应用。",
                       "A simulation inside this app; not proof the target app has been themed."))
            }

            Section {
                LabeledContent(t("目标 App", "Target"), value: scheme.channel.displayName.value(for: language))
                LabeledContent(t("风格", "Style"), value: (scheme.style ?? .iosNative).localizedTitle.value(for: language))
                LabeledContent(t("更新时间", "Updated"), value: scheme.updatedAt.formatted(date: .abbreviated, time: .shortened))
                ForEach(adapter.supportedList.prefix(8)) { capability in
                    HStack {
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
            }

            Section {
                ForEach(requirements) { requirement in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(requirement.title).font(.subheadline)
                        Text(requirement.detail)
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                }
            } header: {
                Text(t("所需文件与权限", "Required files and permissions"))
            }

            Section {
                NavigationLink {
                    ThemeDetectionView(scheme: scheme, themeTitle: scheme.name)
                } label: {
                    Label(t("检测应用环境", "Check environment"), systemImage: "checkmark.shield")
                }
                NavigationLink {
                    PermissionGuideView()
                } label: {
                    Label(t("证书与权限说明", "Certificates & permissions"), systemImage: "questionmark.circle")
                }
                Button {
                    showEditor = true
                } label: {
                    Label(t("编辑主题", "Edit theme"), systemImage: "pencil")
                }
                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Label(t("删除主题", "Delete theme"), systemImage: "trash")
                }
            } footer: {
                Text(t("检测会复用已导入的 IPA、证书、描述文件、插件和素材。",
                       "Detection reuses your imported IPAs, certificates, profiles, plugins and assets."))
            }

            Section {
                LabeledContent(t("规则", "Rule"), value: rule.name.value(for: language))
                LabeledContent(t("版本", "Version"), value: rule.ruleVersion)
                LabeledContent(t("状态", "Status"), value: rule.verified ? t("已验证", "Verified") : t("研究中", "Researching"))
            } header: {
                Text(t("适配规则", "Adaptation rule"))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(scheme.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEditor, onDismiss: reload) {
            NavigationStack {
                BeautySchemeEditorView(scheme: scheme, isNew: false)
            }
            .environment(container)
            .environment(container.settings)
        }
        .confirmationDialog(
            t("删除这个主题？", "Delete this theme?"),
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button(t("删除", "Delete"), role: .destructive) {
                container.beautyModel.delete(scheme)
            }
            Button(t("取消", "Cancel"), role: .cancel) {}
        } message: {
            Text(t("只删除本地主题配置，不影响已导入的 IPA 或素材。",
                   "Only the local theme configuration is removed; imported IPAs and assets stay."))
        }
    }

    private func reload() {
        if let updated = container.beautyModel.allSchemes.first(where: { $0.id == scheme.id }) {
            scheme = updated
        }
    }
}
