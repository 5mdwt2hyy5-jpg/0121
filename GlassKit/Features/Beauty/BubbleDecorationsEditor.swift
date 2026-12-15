import SwiftUI

/// Editor for multiple independent decoration layers on one bubble side.
struct BubbleDecorationsEditor: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @Binding var decorations: [BubbleDecoration]

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var localAssets: [BeautyAsset] {
        container.assetLibrary.assets(for: .bubble) + container.assetLibrary.assets(for: .sticker)
    }

    private let presets = ["🌸", "🍃", "🎀", "💗", "⭐", "🌼", "✨", "❄️", "🐱", "🐻", "🐰", "🐥", "☁️", "👾", "✏️", "⚡", "🎞️"]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Menu {
                Section(t("表情贴纸", "Emoji stickers")) {
                    ForEach(presets, id: \.self) { symbol in
                        Button(symbol) {
                            decorations.append(BubbleDecoration(symbol: symbol, anchor: .topLeading))
                        }
                    }
                }
                if !localAssets.isEmpty {
                    Section(t("本地图片素材", "Local images")) {
                        ForEach(localAssets) { asset in
                            Button(asset.originalName) {
                                decorations.append(BubbleDecoration(assetID: asset.id, anchor: .bottomTrailing))
                            }
                        }
                    }
                }
            } label: {
                Label(t("添加装饰", "Add decoration"), systemImage: "plus.circle")
            }

            if decorations.isEmpty {
                Text(t("还没有装饰；点“添加装饰”选择花瓣、树叶、蝴蝶结、动物或本地图片。",
                       "No decorations yet. Tap Add decoration for petals, leaves, bows, animals or local images."))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }

            ForEach($decorations) { $item in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        TextField(t("表情", "Symbol"), text: Binding(
                            get: { item.symbol ?? "" },
                            set: { item.symbol = $0.isEmpty ? nil : $0 }
                        ))
                        .textFieldStyle(.plain)
                        .font(.title3)
                        Spacer()
                        Button(role: .destructive) {
                            decorations.removeAll { $0.id == item.id }
                        } label: {
                            Image(systemName: "trash")
                        }
                        .glassButtonStyle()
                    }

                    Picker(t("位置", "Anchor"), selection: $item.anchor) {
                        ForEach(BubbleDecorationAnchor.allCases) { anchor in
                            Text(anchor.localizedTitle.value(for: language)).tag(anchor)
                        }
                    }
                    .pickerStyle(.menu)

                    HStack {
                        Text(t("缩放", "Scale"))
                        Slider(value: $item.scale, in: 0.5...2.5, step: 0.1)
                        Text(String(format: "%.1f×", item.scale))
                            .font(.caption)
                            .monospacedDigit()
                            .frame(width: 42, alignment: .trailing)
                    }
                    HStack {
                        Text(t("旋转", "Rotation"))
                        Slider(value: $item.rotation, in: -180...180, step: 5)
                        Text("\(Int(item.rotation))°")
                            .font(.caption)
                            .monospacedDigit()
                            .frame(width: 42, alignment: .trailing)
                    }
                    HStack {
                        Text(t("透明度", "Opacity"))
                        Slider(value: $item.opacity, in: 0.1...1, step: 0.05)
                        Text("\(Int(item.opacity * 100))%")
                            .font(.caption)
                            .monospacedDigit()
                            .frame(width: 42, alignment: .trailing)
                    }
                    Stepper(t("图层", "Layer") + " \(item.layer)", value: $item.layer, in: 1...10)
                    HStack {
                        Toggle(t("嵌入气泡内部", "Inside bubble"), isOn: $item.inside)
                        Toggle(t("镜像", "Mirror"), isOn: $item.mirrored)
                    }
                    .font(.caption)
                    if item.anchor == .free {
                        HStack {
                            Text(t("水平偏移", "X offset"))
                            Slider(value: $item.offsetX, in: -120...120, step: 2)
                        }
                        HStack {
                            Text(t("垂直偏移", "Y offset"))
                            Slider(value: $item.offsetY, in: -120...120, step: 2)
                        }
                    }
                }
                .padding(10)
                .background(GlassTheme.Palette.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }
}
