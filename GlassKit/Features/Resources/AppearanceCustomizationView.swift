import SwiftUI

/// Separate navigation-bar customization surface with a live preview.
struct NavigationCustomizationView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    let channel: SocialChannel
    @State private var scheme: BeautyScheme
    @State private var message: String?

    init(channel: SocialChannel) {
        self.channel = channel
        _scheme = State(initialValue: BeautyScheme(name: "导航栏主题", channel: channel))
    }

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                InteractiveAppPreview(channel: channel, scheme: scheme, scenario: .short, animated: false, language: language)
                    .frame(height: 300)
            } header: {
                Text(t("导航栏实际数据预览", "Navigation preview with real theme data"))
            } footer: {
                Text(t("这是本应用对当前导航栏配置的渲染，不是目标 App 已生效；只有写入目标 IPA 的实际资源才会改变文件。", "This renders the current navigation configuration inside this app; it is not applied to the target app. Only writing real target IPA resources changes a file."))
            }

            Section {
                ColorPicker(t("导航栏颜色", "Navigation colour"), selection: colorBinding(\.navigationHex), supportsOpacity: false)
                ColorPicker(t("背景颜色", "Background colour"), selection: colorBinding(\.backgroundHex), supportsOpacity: false)
                Toggle(t("玻璃材质", "Glass material"), isOn: Binding(
                    get: { scheme.glassMaterial ?? false },
                    set: { scheme.glassMaterial = $0 }
                ))
            } header: {
                Text(t("导航栏设置", "Navigation settings"))
            }

            Section {
                Button {
                    save()
                } label: {
                    Label(t("保存导航栏主题", "Save navigation theme"), systemImage: "square.and.arrow.down")
                }
                if let message {
                    Text(message).font(.caption).foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            } footer: {
                Text(t("当前 IPA 处理只替换散装图片；导航栏颜色和材质不会自动写入客户端代码，除非目标 IPA 存在对应图片资源并由你选定路径。", "Current IPA processing replaces loose images only; navigation colours/material are not written into client code unless matching image resources exist and you select their path."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(t("导航栏", "Navigation"))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if let existing = container.beautyModel.schemes(for: channel).first {
                scheme = existing
            }
        }
    }

    private func colorBinding(_ keyPath: WritableKeyPath<BeautyScheme, String?>) -> Binding<Color> {
        Binding(
            get: { scheme[keyPath: keyPath].flatMap(Color.init(hex:)) ?? GlassTheme.Palette.accent },
            set: { scheme[keyPath: keyPath] = $0.hexString() }
        )
    }

    private func save() {
        scheme.channel = channel
        let outcome = container.beautyModel.save(scheme)
        switch outcome {
        case .created, .updated: message = t("导航栏主题已保存。", "Navigation theme saved.")
        default: message = t("保存失败。", "Save failed.")
        }
    }
}

/// Separate typography customization surface with a live preview.
struct FontCustomizationView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    let channel: SocialChannel
    @State private var scheme: BeautyScheme
    @State private var message: String?

    init(channel: SocialChannel) {
        self.channel = channel
        _scheme = State(initialValue: BeautyScheme(name: "字体主题", channel: channel))
    }

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                InteractiveAppPreview(channel: channel, scheme: scheme, scenario: .long, animated: false, language: language)
                    .frame(height: 300)
            } header: {
                Text(t("字体实际数据预览", "Typography preview with real theme data"))
            } footer: {
                Text(t("这是当前主题字体的本应用渲染，不代表目标 App 已经使用该字体。", "This renders the current theme typography inside this app; it does not mean the target app uses this font."))
            }

            Section {
                Picker(t("字体", "Font"), selection: Binding(
                    get: { scheme.font },
                    set: { scheme.font = $0 }
                )) {
                    ForEach(BeautyFontStyle.allCases) { font in
                        Text(font.localizedTitle.value(for: language)).tag(font)
                    }
                }
                VStack(alignment: .leading) {
                    HStack {
                        Text(t("字号比例", "Font scale"))
                        Spacer()
                        Text(String(format: "%.2f×", scheme.fontScale))
                            .monospacedDigit()
                    }
                    Slider(value: Binding(
                        get: { scheme.fontScale },
                        set: { scheme.fontScale = $0 }
                    ), in: 0.85...1.35, step: 0.05)
                }
                ColorPicker(t("文字颜色", "Text colour"), selection: Binding(
                    get: { scheme.fontHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.textPrimary },
                    set: { scheme.fontHex = $0.hexString() }
                ), supportsOpacity: false)
            } header: {
                Text(t("字体设置", "Typography settings"))
            }

            Section {
                Button {
                    save()
                } label: {
                    Label(t("保存字体主题", "Save typography theme"), systemImage: "square.and.arrow.down")
                }
                if let message {
                    Text(message).font(.caption).foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            } footer: {
                Text(t("字体配置保存在主题中；当前 IPA 处理不会修改客户端代码字体，除非有可替换的字体/图片资源并经过目标版本验证。", "Typography is stored in the theme; current IPA processing does not change client code fonts unless replaceable font/image resources are verified for the target version."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(t("字体", "Typography"))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if let existing = container.beautyModel.schemes(for: channel).first {
                scheme = existing
            }
        }
    }

    private func save() {
        scheme.channel = channel
        let outcome = container.beautyModel.save(scheme)
        switch outcome {
        case .created, .updated: message = t("字体主题已保存。", "Typography theme saved.")
        default: message = t("保存失败。", "Save failed.")
        }
    }
}
