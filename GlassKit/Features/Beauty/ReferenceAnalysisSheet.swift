import SwiftUI

/// Displays a locally analysed reference result before the user decides whether
/// to edit and keep it. The score is explicitly a measured approximation.
struct ReferenceAnalysisSheet: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    let result: ReferenceBubbleAnalysis
    var onUse: (BeautyScheme) -> Void

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        BubbleRenderer(text: t("参考图气泡", "Reference bubble"), scheme: result.scheme, incoming: true, animate: false)
                        Spacer()
                        BubbleRenderer(text: t("左右都能改。", "Both sides editable."), scheme: result.scheme, incoming: false, animate: false)
                    }
                    .padding(.vertical, 8)

                    HStack {
                        Text(t("本地匹配度", "Local match"))
                        Spacer()
                        Text("\(result.score)%")
                            .font(.title3.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(result.score >= 90 ? GlassTheme.Palette.success : GlassTheme.Palette.warning)
                    }
                } header: {
                    Text(t("生成结果", "Generated result"))
                } footer: {
                    Text(result.note)
                }

                Section {
                    Text(result.method)
                        .font(.caption)
                    HStack(spacing: 8) {
                        ForEach(result.palette, id: \.self) { hex in
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(Color(hex: hex) ?? .gray)
                                .frame(width: 28, height: 28)
                        }
                    }
                    Text(t("主体抠图：\(result.cutoutAvailable ? "已提取，可作为装饰图层" : "未提取到，仅使用配色")",
                           "Subject cutout: \(result.cutoutAvailable ? "extracted as a decoration layer" : "not found, colours only")"))
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } header: {
                    Text(t("分析依据", "How it was analysed"))
                } footer: {
                    Text(t("全部处理在本机完成，不上传图片。评分不是 90 分保证，也不是逐像素相似度；低于 90 分时请手动调整。",
                           "All processing is on-device; the image is not uploaded. The score is not a guaranteed 90 and not pixel similarity; adjust manually if it is below 90."))
                }

                Section {
                    Button {
                        onUse(result.scheme)
                        dismiss()
                    } label: {
                        Label(t("使用这个方案并编辑", "Use this scheme and edit"), systemImage: "pencil")
                            .frame(maxWidth: .infinity)
                    }
                    .glassButtonStyle(prominent: true)
                } footer: {
                    Text(t("只会保存到本应用主题；不会自动应用到微信、QQ 或抖音。",
                           "Saved only as a local theme; it is not applied to WeChat, QQ or Douyin automatically."))
                }
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(t("参考图分析", "Reference analysis"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(t("关闭", "Close")) { dismiss() }
                }
            }
        }
    }
}
