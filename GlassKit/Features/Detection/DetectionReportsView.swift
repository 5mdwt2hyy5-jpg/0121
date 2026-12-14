import SwiftUI

struct DetectionReportsView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            if container.detectionStore.reports.isEmpty {
                Section {
                    Text(t("还没有检测报告。在资源主题详情里点击“检测应用环境”。",
                           "No reports yet. Open a theme in Resources and run “Check environment”."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            } else {
                Section {
                    ForEach(container.detectionStore.reports) { report in
                        NavigationLink {
                            DetectionReportDetailView(report: report)
                        } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(report.themeName)
                                        .font(.subheadline.weight(.medium))
                                        .lineLimit(1)
                                    Spacer()
                                    StatusPill(
                                        text: report.canProcess ? t("可处理", "Processable") : t("未通过", "Blocked"),
                                        tone: report.canProcess ? .success : .warning
                                    )
                                }
                                Text("\(report.target.displayName.value(for: language)) · \(report.createdAt.formatted(date: .abbreviated, time: .shortened))")
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                                Text(report.capability)
                                    .font(.caption2)
                                    .foregroundStyle(GlassTheme.Palette.textTertiary)
                                    .lineLimit(2)
                            }
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                container.detectionStore.delete(id: report.id)
                            } label: {
                                Label(t("删除", "Delete"), systemImage: "trash")
                            }
                        }
                    }
                } header: {
                    Text(t("检测记录", "Detection history"))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("主题检测报告", "Theme detection reports"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DetectionReportDetailView: View {
    @Environment(AppSettings.self) private var settings
    let report: DetectionReport

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                LabeledContent(t("目标 App", "Target"), value: report.target.displayName.value(for: language))
                LabeledContent(t("IPA", "IPA"), value: report.ipaFileName ?? "—")
                LabeledContent(t("IPA 版本", "IPA version"), value: report.ipaVersion ?? "—")
                LabeledContent(t("iOS 版本", "iOS"), value: report.iosVersion)
                LabeledContent(t("主题版本", "Theme version"), value: report.themeVersion)
                LabeledContent(t("规则", "Rule"), value: "\(report.ruleID) · \(report.ruleVersion)")
                LabeledContent(t("处理能力", "Capability"), value: report.capability)
                LabeledContent(t("可处理", "Processable"), value: report.canProcess ? t("是", "Yes") : t("否", "No"))
                LabeledContent(t("可签名", "Can sign"), value: report.canSign ? t("是", "Yes") : t("否（需爱思）", "No (use 爱思)"))
            } header: {
                Text(t("报告摘要", "Report"))
            }

            Section {
                ForEach(report.items) { item in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(item.title).font(.subheadline.weight(.medium))
                            Spacer()
                            StatusPill(text: item.status.title(language), tone: item.status.pillTone)
                        }
                        Text(item.result).font(.footnote)
                        Text(item.reason)
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(t("需要：", "Requires: ") + item.requirement)
                            .font(.caption2)
                            .foregroundStyle(GlassTheme.Palette.textTertiary)
                        if let solution = item.solution {
                            Text(solution)
                                .font(.caption2)
                                .foregroundStyle(GlassTheme.Palette.accent)
                        }
                    }
                    .padding(.vertical, 2)
                }
            } header: {
                Text(t("检测项目", "Checks"))
            }

            if !report.missing.isEmpty {
                Section {
                    ForEach(report.missing, id: \.self) { item in
                        Text("• \(item)").font(.caption)
                    }
                } header: {
                    Text(t("缺失项目", "Missing"))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("检测报告", "Detection report"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
