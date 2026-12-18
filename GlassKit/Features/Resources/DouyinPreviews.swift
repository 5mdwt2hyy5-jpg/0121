import SwiftUI

// MARK: - Douyin component previews

/// Component-only previews for the separate Douyin module. None of these draw
/// QQ/WeChat chrome or a full fake app.
struct DouyinTopBarPreview: View {
    let scheme: BeautyScheme

    private var background: Color { scheme.douyinTopBarHex.flatMap(Color.init(hex:)) ?? Color.black }
    private var text: Color { scheme.douyinTopBarTextHex.flatMap(Color.init(hex:)) ?? Color.white.opacity(0.55) }
    private var selected: Color { scheme.douyinTopBarSelectedHex.flatMap(Color.init(hex:)) ?? .white }

    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(text)
            VStack(spacing: 3) {
                Text("关注")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(text)
                Capsule().fill(text.opacity(0.35)).frame(width: 18, height: 2)
            }
            VStack(spacing: 3) {
                Text("推荐")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(selected)
                Capsule().fill(selected).frame(width: 22, height: 3)
            }
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(selected)
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct DouyinBottomBarPreview: View {
    let scheme: BeautyScheme

    private var background: Color { scheme.douyinBottomBarHex.flatMap(Color.init(hex:)) ?? Color.black }
    private var icon: Color { scheme.douyinBottomBarIconHex.flatMap(Color.init(hex:)) ?? Color.white.opacity(0.55) }
    private var selected: Color { scheme.douyinBottomBarSelectedHex.flatMap(Color.init(hex:)) ?? .white }

    private var items: [(String, String, Bool)] {
        [("首页", "house.fill", true), ("朋友", "person.2.fill", false), ("", "plus", false), ("消息", "message.fill", false), ("我", "person.fill", false)]
    }

    var body: some View {
        let widthFactor = min(1, max(0.55, scheme.douyinBottomBarWidth ?? 1.0))
        HStack(spacing: max(0, scheme.douyinBottomBarSpacing ?? 0)) {
            ForEach(items.indices, id: \.self) { index in
                let item = items[index]
                if item.0.isEmpty {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(Color.white.opacity(0.92))
                        .frame(width: 38, height: 30)
                        .overlay {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.black)
                        }
                        .frame(maxWidth: .infinity)
                } else {
                    VStack(spacing: 3) {
                        Image(systemName: item.1)
                            .font(.system(size: 19, weight: .medium))
                        Text(item.0)
                            .font(.system(size: 10))
                    }
                    .foregroundStyle(item.2 ? selected : icon)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, 8)
        .frame(height: max(46, scheme.douyinBottomBarHeight ?? 54))
        .padding(.horizontal, (1 - widthFactor) * 50)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct DouyinRightRailPreview: View {
    let scheme: BeautyScheme

    private var background: Color { scheme.douyinRightRailHex.flatMap(Color.init(hex:)) ?? Color.black.opacity(0.9) }
    private var icon: Color { scheme.douyinRightRailIconHex.flatMap(Color.init(hex:)) ?? .white }
    private var size: CGFloat { CGFloat(min(84, max(28, scheme.douyinRightRailSize ?? 46))) }
    private var spacing: CGFloat { CGFloat(max(2, scheme.douyinRightRailSpacing ?? 14)) }

    var body: some View {
        VStack(spacing: spacing) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#FFD1DC") ?? .pink, Color(hex: "#FF8E53") ?? .orange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay {
                    Image(systemName: "person.fill")
                        .font(.system(size: size * 0.5))
                        .foregroundStyle(.white.opacity(0.9))
                }
            ForEach(["heart.fill", "message.fill", "star.fill", "arrowshape.turn.up.right.fill"], id: \.self) { symbol in
                VStack(spacing: 2) {
                    Image(systemName: symbol)
                        .font(.system(size: size * 0.52, weight: .semibold))
                    Text("12.8w")
                        .font(.system(size: 9, weight: .medium))
                }
                .foregroundStyle(icon)
            }
        }
        .padding(.vertical, 12)
        .frame(width: max(58, size + 20))
        .background(background, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}

// MARK: - Separate Douyin editing pages

struct DouyinTopBarCustomizationView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @State private var scheme = BeautyScheme(name: "抖音顶栏", channel: .douyin)
    @State private var message: String?

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String { LocalizedText(zhHans: zh, en: en).value(for: language) }

    var body: some View {
        List {
            Section {
                DouyinTopBarPreview(scheme: scheme)
            } header: {
                Text(t("顶栏组件预览", "Top bar component preview"))
            } footer: {
                Text(t("只预览抖音顶栏；不显示 QQ/微信或其它模块。", "Previews the Douyin top bar only; no QQ/WeChat or other modules."))
            }

            IPAComponentResourcesSection(kind: .topBar, channel: .douyin)

            Section {
                ColorPicker(t("顶栏背景", "Top bar background"), selection: color(\.douyinTopBarHex, fallback: .black), supportsOpacity: false)
                ColorPicker(t("未选中文字", "Unselected text"), selection: color(\.douyinTopBarTextHex, fallback: .white.opacity(0.55)), supportsOpacity: false)
                ColorPicker(t("选中文字", "Selected text"), selection: color(\.douyinTopBarSelectedHex, fallback: .white), supportsOpacity: false)
            } header: {
                Text(t("顶栏设置", "Top bar settings"))
            }

            Section {
                Button {
                    save()
                } label: {
                    Label(t("保存抖音顶栏", "Save Douyin top bar"), systemImage: "square.and.arrow.down")
                }
                if let message { Text(message).font(.caption).foregroundStyle(GlassTheme.Palette.textSecondary) }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(t("顶栏", "Top bar"))
        .navigationBarTitleDisplayMode(.inline)
        .task { load() }
    }

    private func color(_ keyPath: WritableKeyPath<BeautyScheme, String?>, fallback: Color) -> Binding<Color> {
        Binding(get: { scheme[keyPath: keyPath].flatMap(Color.init(hex:)) ?? fallback }, set: { scheme[keyPath: keyPath] = $0.hexString() })
    }

    private func load() {
        if let existing = container.beautyModel.schemes(for: .douyin).first { scheme = existing }
    }

    private func save() {
        scheme.channel = .douyin
        let outcome = container.beautyModel.save(scheme)
        message = (outcome == .created || outcome == .updated) ? t("抖音顶栏已保存。", "Douyin top bar saved.") : t("保存失败。", "Save failed.")
    }
}

struct DouyinBottomBarCustomizationView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @State private var scheme = BeautyScheme(name: "抖音底栏", channel: .douyin)
    @State private var message: String?

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String { LocalizedText(zhHans: zh, en: en).value(for: language) }

    var body: some View {
        List {
            Section {
                DouyinBottomBarPreview(scheme: scheme)
            } header: {
                Text(t("底栏组件预览", "Bottom bar component preview"))
            } footer: {
                Text(t("只预览抖音底栏；不显示聊天或其它应用模块。", "Previews the Douyin bottom bar only; no chat or other app modules."))
            }

            IPAComponentResourcesSection(kind: .bottomBar, channel: .douyin)

            Section {
                SliderRow(title: t("宽度", "Width"), value: Binding(get: { scheme.douyinBottomBarWidth ?? 1.0 }, set: { scheme.douyinBottomBarWidth = $0 }), range: 0.55...1.0, format: { "\(Int($0 * 100))%" })
                SliderRow(title: t("高度", "Height"), value: Binding(get: { scheme.douyinBottomBarHeight ?? 54 }, set: { scheme.douyinBottomBarHeight = $0 }), range: 44...76, format: { "\(Int($0)) pt" })
                SliderRow(title: t("间距", "Spacing"), value: Binding(get: { scheme.douyinBottomBarSpacing ?? 0 }, set: { scheme.douyinBottomBarSpacing = $0 }), range: 0...24, format: { "\(Int($0)) pt" })
                ColorPicker(t("背景", "Background"), selection: color(\.douyinBottomBarHex, fallback: .black), supportsOpacity: false)
                ColorPicker(t("图标", "Icon"), selection: color(\.douyinBottomBarIconHex, fallback: .white.opacity(0.55)), supportsOpacity: false)
                ColorPicker(t("选中", "Selected"), selection: color(\.douyinBottomBarSelectedHex, fallback: .white), supportsOpacity: false)
            } header: {
                Text(t("底栏设置", "Bottom bar settings"))
            }

            Section {
                Button { save() } label: { Label(t("保存抖音底栏", "Save Douyin bottom bar"), systemImage: "square.and.arrow.down") }
                if let message { Text(message).font(.caption).foregroundStyle(GlassTheme.Palette.textSecondary) }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(t("底栏", "Bottom bar"))
        .navigationBarTitleDisplayMode(.inline)
        .task { if let existing = container.beautyModel.schemes(for: .douyin).first { scheme = existing } }
    }

    private func color(_ keyPath: WritableKeyPath<BeautyScheme, String?>, fallback: Color) -> Binding<Color> {
        Binding(get: { scheme[keyPath: keyPath].flatMap(Color.init(hex:)) ?? fallback }, set: { scheme[keyPath: keyPath] = $0.hexString() })
    }

    private func save() {
        scheme.channel = .douyin
        let outcome = container.beautyModel.save(scheme)
        message = (outcome == .created || outcome == .updated) ? t("抖音底栏已保存。", "Douyin bottom bar saved.") : t("保存失败。", "Save failed.")
    }
}

struct DouyinRightRailCustomizationView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @State private var scheme = BeautyScheme(name: "抖音右侧按钮", channel: .douyin)
    @State private var message: String?

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String { LocalizedText(zhHans: zh, en: en).value(for: language) }

    var body: some View {
        List {
            Section {
                HStack {
                    Spacer()
                    DouyinRightRailPreview(scheme: scheme)
                    Spacer()
                }
                .padding(.vertical, 8)
            } header: {
                Text(t("右侧按钮组件预览", "Right-side buttons component preview"))
            } footer: {
                Text(t("只预览抖音右侧按钮（头像、点赞、评论、收藏、分享）；不显示 QQ/微信或完整视频页面。", "Previews Douyin right-side buttons only (avatar, like, comment, favourite, share), not QQ/WeChat or a full video page."))
            }

            IPAComponentResourcesSection(kind: .rightRail, channel: .douyin)

            Section {
                SliderRow(title: t("按钮大小", "Button size"), value: Binding(get: { scheme.douyinRightRailSize ?? 46 }, set: { scheme.douyinRightRailSize = $0 }), range: 28...84, format: { "\(Int($0)) pt" })
                SliderRow(title: t("按钮间距", "Button spacing"), value: Binding(get: { scheme.douyinRightRailSpacing ?? 14 }, set: { scheme.douyinRightRailSpacing = $0 }), range: 4...30, format: { "\(Int($0)) pt" })
                ColorPicker(t("背景", "Background"), selection: color(\.douyinRightRailHex, fallback: Color.black.opacity(0.9)), supportsOpacity: false)
                ColorPicker(t("图标颜色", "Icon colour"), selection: color(\.douyinRightRailIconHex, fallback: .white), supportsOpacity: false)
            } header: {
                Text(t("右侧按钮设置", "Right-side button settings"))
            }

            Section {
                Button { save() } label: { Label(t("保存抖音右侧按钮", "Save Douyin right-side buttons"), systemImage: "square.and.arrow.down") }
                if let message { Text(message).font(.caption).foregroundStyle(GlassTheme.Palette.textSecondary) }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(t("右侧按钮", "Right-side buttons"))
        .navigationBarTitleDisplayMode(.inline)
        .task { if let existing = container.beautyModel.schemes(for: .douyin).first { scheme = existing } }
    }

    private func color(_ keyPath: WritableKeyPath<BeautyScheme, String?>, fallback: Color) -> Binding<Color> {
        Binding(get: { scheme[keyPath: keyPath].flatMap(Color.init(hex:)) ?? fallback }, set: { scheme[keyPath: keyPath] = $0.hexString() })
    }

    private func save() {
        scheme.channel = .douyin
        let outcome = container.beautyModel.save(scheme)
        message = (outcome == .created || outcome == .updated) ? t("抖音右侧按钮已保存。", "Douyin right-side buttons saved.") : t("保存失败。", "Save failed.")
    }
}

/// Tiny labelled slider used by the Douyin module editors.
struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let format: (Double) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text(format(value)).monospacedDigit().foregroundStyle(GlassTheme.Palette.textSecondary)
            }
            Slider(value: $value, in: range)
        }
    }
}
