import SwiftUI

/// Secondary page for the built-in bubble families. The bubble studio shows
/// only the currently selected style; this page lets the user browse styles
/// specific to the current app (QQ/WeChat and Douyin do not share a catalog).
struct BubbleStyleGalleryView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    let channel: SocialChannel
    let selectedDesignID: String
    let onSelect: (BubbleDesign) -> Void

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var designs: [BubbleDesign] { BubbleCatalog.designs(for: channel) }

    private var categories: [LocalizedText] {
        var seen: [LocalizedText] = []
        for item in designs where !seen.contains(item.category) {
            seen.append(item.category)
        }
        return seen
    }

    private func designs(in category: LocalizedText) -> [BubbleDesign] {
        designs.filter { $0.category == category }
    }

    var body: some View {
        List {
            ForEach(categories, id: \.self) { category in
                Section {
                    ForEach(designs(in: category)) { item in
                        Button {
                            onSelect(item)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                BubbleRenderer(
                                    text: t("你好呀", "Hello"),
                                    scheme: BubbleCatalog.scheme(from: item, channel: channel, language: language),
                                    incoming: true,
                                    animate: false,
                                    scale: 0.85
                                )
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name.value(for: language))
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(GlassTheme.Palette.textPrimary)
                                    Text(item.shape.localizedTitle.value(for: language))
                                        .font(.caption)
                                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                                }
                                Spacer()
                                if item.id == selectedDesignID {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(GlassTheme.Palette.accent)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text(category.value(for: language))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("内置风格", "Built-in styles"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
