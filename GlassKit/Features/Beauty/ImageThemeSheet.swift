import SwiftUI

struct ImageThemeDraft: Identifiable {
    let id = UUID()
    let name: String
    let variants: [ThemeImageGenerator.Variant]
}

/// Shows the locally generated variants for one image. The bubble images are
/// real generated PNGs stored in the asset library; the theme is an ordinary
/// editable scheme. This is image-based generation, not an AI model.
struct ImageThemeSheet: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    let draft: ImageThemeDraft
    let channel: SocialChannel

    init(draft: ImageThemeDraft, channel: SocialChannel) {
        self.draft = draft
        self.channel = channel
    }

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                Text(t("根据图片取色并生成气泡图片素材。保存后可在主题编辑器继续调整。",
                       "Colours are extracted from the image and bubble images are generated locally. Save a variant, then keep editing it."))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }

            Section {
                ForEach(draft.variants) { variant in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            Circle()
                                .fill(Color(hex: variant.primaryHex) ?? .gray)
                                .frame(width: 26, height: 26)
                            Circle()
                                .fill(Color(hex: variant.secondaryHex) ?? .gray)
                                .frame(width: 26, height: 26)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(variant.title.value(for: language))
                                    .font(.subheadline.weight(.medium))
                                Text(variant.bubbleImage == nil
                                     ? t("纯配置主题", "Configuration only")
                                     : t("包含生成的气泡图片", "Includes generated bubble image"))
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                            Spacer()
                            Button(t("保存", "Save")) { save(variant) }
                                .glassButtonStyle(prominent: true)
                        }
                        HStack(spacing: 6) {
                            Text(variant.primaryHex)
                            Text(variant.secondaryHex)
                        }
                        .font(.caption2.monospaced())
                        .foregroundStyle(GlassTheme.Palette.textTertiary)
                    }
                    .padding(.vertical, 2)
                }
            } header: {
                Text(t("选择风格方案", "Choose a variant"))
            } footer: {
                Text(t("生成的是主题配置与图片素材；不会自动应用到微信、QQ 或抖音。",
                       "The output is a theme configuration plus image assets; it is not applied to WeChat, QQ or Douyin automatically."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(draft.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(t("取消", "Cancel")) { dismiss() }
            }
        }
    }

    private func save(_ variant: ThemeImageGenerator.Variant) {
        var scheme = ThemeImageGenerator.scheme(
            from: variant,
            channel: channel,
            name: "\(draft.name) · \(variant.title.value(for: language))"
        )

        if let data = variant.bubbleImage,
           let asset = try? container.assetLibrary.importImage(
               data: data,
               kind: .bubble,
               originalName: "generated-bubble-\(variant.style.rawValue).png",
               preservingAlpha: true
           ) {
            scheme.leftBubbleImageID = asset.id
            scheme.rightBubbleImageID = asset.id
            scheme.bubbleImageInset = 24
        }

        _ = container.beautyModel.save(scheme)
        dismiss()
    }
}
