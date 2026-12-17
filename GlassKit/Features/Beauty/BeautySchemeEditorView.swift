import SwiftUI

struct BeautySchemeEditorView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    @State private var draft: BeautyScheme
    @State private var showDeleteConfirmation = false
    @State private var saveErrorMessage: String?
    @State private var undoStack: [BeautyScheme] = []
    @State private var redoStack: [BeautyScheme] = []
    @State private var isRestoring = false

    let isNew: Bool

    init(scheme: BeautyScheme, isNew: Bool) {
        _draft = State(initialValue: scheme)
        self.isNew = isNew
    }

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }
    private var adapter: any TargetAdapter { TargetAdapters.adapter(for: draft.channel) }

    var body: some View {
        Form {
            identitySection
            colorsSection
            styleSection
            bubbleSection
            decorationsSection
            assetsSection
            unsupportedSection
            previewSection
            if !isNew {
                deleteSection
            }
        }
        .navigationTitle(isNew ? l10n.t(.beautyEditorTitleNew) : l10n.t(.beautyEditorTitleEdit))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    undo()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                }
                .disabled(undoStack.isEmpty)
                .accessibilityLabel(l10n.t(.beautyUndo))
            }
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    redo()
                } label: {
                    Image(systemName: "arrow.uturn.forward")
                }
                .disabled(redoStack.isEmpty)
                .accessibilityLabel(l10n.t(.beautyRedo))
            }
            ToolbarItem(placement: .cancellationAction) {
                Button(l10n.t(.commonCancel)) { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(l10n.t(.commonSave)) { save() }
                    .disabled(!draft.isValid)
            }
        }
        .onChange(of: draft) { oldValue, _ in
            guard !isRestoring else {
                isRestoring = false
                return
            }
            undoStack.append(oldValue)
            if undoStack.count > 50 { undoStack.removeFirst() }
            redoStack.removeAll()
        }
        .alert(
            l10n.t(.beautyDeleteConfirmTitle),
            isPresented: $showDeleteConfirmation
        ) {
            Button(l10n.t(.commonDelete), role: .destructive) {
                container.beautyModel.delete(draft)
                dismiss()
            }
            Button(l10n.t(.commonCancel), role: .cancel) {}
        } message: {
            Text(l10n.t(.beautyDeleteConfirmMessage))
        }
    }

    // MARK: - Sections

    private var identitySection: some View {
        Section {
            HStack {
                Text(l10n.t(.beautySchemeChannel))
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                Spacer()
                Text(draft.channel.displayName.value(for: language))
                StatusPill(
                    text: adapter.channel.displayName.value(for: language),
                    tone: .info
                )
            }
            TextField(l10n.t(.beautyEditorNamePlaceholder), text: $draft.name)
                .textInputAutocapitalization(.never)

            Picker(selection: Binding(
                get: { draft.style ?? .iosNative },
                set: { draft.style = $0 }
            )) {
                ForEach(ThemeStyle.allCases) { style in
                    Label(style.localizedTitle.value(for: language), systemImage: style.symbolName)
                        .tag(style)
                }
            } label: {
                Text("风格")
            }
        } header: {
            Text(l10n.t(.beautyEditorName))
        } footer: {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(adapter.notes.indices, id: \.self) { index in
                    Text(adapter.notes[index].value(for: language))
                }
                Text(l10n.t(.beautyPreviewNotApplied))
                    .foregroundStyle(GlassTheme.Palette.warning)
                if let saveErrorMessage {
                    Text(saveErrorMessage)
                        .foregroundStyle(GlassTheme.Palette.danger)
                }
            }
            .font(.caption)
        }
    }

    private var colorsSection: some View {
        Section {
            if supports(.primaryColor) {
                ColorPicker(
                    capTitle(.primaryColor),
                    selection: colorBinding(\.primaryHex, fallback: draft.accent.color),
                    supportsOpacity: false
                )
            }
            if supports(.secondaryColor) {
                ColorPicker(
                    capTitle(.secondaryColor),
                    selection: colorBinding(\.secondaryHex, fallback: draft.accent.color.opacity(0.65)),
                    supportsOpacity: false
                )
            }
            if supports(.navigationColor) {
                ColorPicker(
                    capTitle(.navigationColor),
                    selection: colorBinding(\.navigationHex, fallback: draft.background.color),
                    supportsOpacity: false
                )
            }
            if supports(.backgroundColor) {
                ColorPicker(
                    capTitle(.backgroundColor),
                    selection: colorBinding(\.backgroundHex, fallback: draft.background.color),
                    supportsOpacity: false
                )
            }
            if supports(.bubbleColor) {
                ColorPicker(
                    capTitle(.bubbleColor),
                    selection: colorBinding(\.bubbleHex, fallback: draft.accent.color),
                    supportsOpacity: false
                )
                ColorPicker(
                    "左侧气泡颜色",
                    selection: colorBinding(\.leftBubbleHex, fallback: draft.bubbleHex.flatMap(Color.init(hex:)) ?? draft.accent.color),
                    supportsOpacity: false
                )
                ColorPicker(
                    "右侧气泡颜色",
                    selection: colorBinding(\.rightBubbleHex, fallback: draft.bubbleHex.flatMap(Color.init(hex:)) ?? draft.accent.color),
                    supportsOpacity: false
                )
            }
            if supports(.fontColor) {
                ColorPicker(
                    capTitle(.fontColor),
                    selection: colorBinding(\.fontHex, fallback: .primary),
                    supportsOpacity: false
                )
            }
        } header: {
            Text(l10n.t(.beautyColorsSection))
        } footer: {
            if let requirement = adapter.requirements[.primaryColor] {
                Text(requirement.detail.value(for: language))
            }
        }
    }

    private var styleSection: some View {
        Section {
            Picker(selection: $draft.font) {
                ForEach(BeautyFontStyle.allCases) { style in
                    Text(style.localizedTitle.value(for: language)).tag(style)
                }
            } label: {
                Text(l10n.t(.beautyEditorFont))
            }

            if supports(.fontSize) {
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack {
                        Text(capTitle(.fontSize))
                        Spacer()
                        Text("\(Int((draft.fontScale * 100).rounded()))%")
                            .monospacedDigit()
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    Slider(value: $draft.fontScale, in: BeautyScheme.fontScaleRange, step: 0.05)
                }
            }

            if supports(.cornerRadius) {
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack {
                        Text(capTitle(.cornerRadius))
                        Spacer()
                        Text("\(Int(draft.cornerRadius)) pt")
                            .monospacedDigit()
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    Slider(value: $draft.cornerRadius, in: BeautyScheme.cornerRadiusRange, step: 1)
                }
            }

            if supports(.bubbleStyle) {
                Picker(selection: bubbleStyleBinding) {
                    ForEach(BubbleStyle.allCases) { style in
                        Text(style.localizedTitle.value(for: language)).tag(style)
                    }
                } label: {
                    Text(capTitle(.bubbleStyle))
                }
            }

            if supports(.buttonStyle) {
                Picker(selection: buttonStyleBinding) {
                    ForEach(ThemeButtonStyle.allCases) { style in
                        Text(style.localizedTitle.value(for: language)).tag(style)
                    }
                } label: {
                    Text(capTitle(.buttonStyle))
                }
            }

            if supports(.opacity) {
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack {
                        Text(capTitle(.opacity))
                        Spacer()
                        Text("\(Int((resolvedOpacity * 100).rounded()))%")
                            .monospacedDigit()
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    Slider(value: opacityBinding, in: BeautyScheme.opacityRange, step: 0.05)
                }
            }

            if supports(.spacing) {
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack {
                        Text(capTitle(.spacing))
                        Spacer()
                        Text("\(Int(resolvedSpacing)) pt")
                            .monospacedDigit()
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    Slider(value: spacingBinding, in: BeautyScheme.spacingRange, step: 1)
                }
            }

            if supports(.glassMaterial) {
                Toggle(isOn: glassBinding) {
                    Text(capTitle(.glassMaterial))
                }
            }

            Button(l10n.t(.beautyEditorReset)) {
                draft.applyDefaults()
            }
        } header: {
            Text(l10n.t(.beautyStyleSection))
        }
    }

    private var bubbleSection: some View {
        Section {
            if supports(.bubbleStyle) {
                Picker(selection: leftStyleBinding) {
                    ForEach(BubbleStyle.allCases) { style in
                        Text(style.localizedTitle.value(for: language)).tag(style)
                    }
                } label: {
                    Text("左侧气泡样式")
                }

                Picker(selection: rightStyleBinding) {
                    ForEach(BubbleStyle.allCases) { style in
                        Text(style.localizedTitle.value(for: language)).tag(style)
                    }
                } label: {
                    Text("右侧气泡样式")
                }
            }

            if supports(.bubbleStyle) {
                Picker(selection: leftImageBinding) {
                    Text("无图片").tag(Optional<UUID>.none)
                    ForEach(container.assetLibrary.assets(for: .bubble)) { asset in
                        Text(asset.originalName).tag(Optional(asset.id))
                    }
                } label: {
                    Text("左侧气泡图片")
                }

                Picker(selection: rightImageBinding) {
                    Text("无图片").tag(Optional<UUID>.none)
                    ForEach(container.assetLibrary.assets(for: .bubble)) { asset in
                        Text(asset.originalName).tag(Optional(asset.id))
                    }
                } label: {
                    Text("右侧气泡图片")
                }

                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack {
                        Text("图片保护区域")
                        Spacer()
                        Text("\(Int(draft.bubbleImageInset ?? 18)) pt")
                            .monospacedDigit()
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    Slider(value: insetBinding, in: BeautyScheme.bubbleInsetRange, step: 1)
                }
            }

            if supports(.bubbleStyle) {
                Picker(selection: leftShapeBinding) {
                    ForEach(availableShapes) { shape in
                        Text(shape.localizedTitle.value(for: language)).tag(shape)
                    }
                } label: {
                    Text("左侧造型")
                }

                Picker(selection: rightShapeBinding) {
                    ForEach(availableShapes) { shape in
                        Text(shape.localizedTitle.value(for: language)).tag(shape)
                    }
                } label: {
                    Text("右侧造型")
                }

                TextField("左侧装饰（emoji）", text: leftDecorationBinding)
                TextField("右侧装饰（emoji）", text: rightDecorationBinding)

                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack {
                        Text("装饰大小")
                        Spacer()
                        Text(String(format: "%.1f×", draft.leftDecorationScale ?? 1.0))
                            .monospacedDigit()
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    Slider(value: decorationScaleBinding, in: BeautyScheme.decorationScaleRange, step: 0.1)
                }

                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack {
                        Text("边缘宽度")
                        Spacer()
                        Text("\(Int(draft.bubbleBorderWidth ?? 0)) pt")
                            .monospacedDigit()
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    Slider(value: borderWidthBinding, in: BeautyScheme.bubbleBorderRange, step: 0.5)
                }

                ColorPicker("边缘颜色", selection: borderColorBinding, supportsOpacity: false)

                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack {
                        Text("文字安全区")
                        Spacer()
                        Text("\(Int(draft.bubbleTextInset ?? 12)) pt")
                            .monospacedDigit()
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    Slider(value: textInsetBinding, in: BeautyScheme.bubbleTextInsetRange, step: 1)
                }

                Toggle("动态气泡", isOn: bubbleAnimationBinding)
                Toggle("渐变填充", isOn: bubbleGradientBinding)
                Toggle("气泡阴影", isOn: bubbleShadowBinding)
            }
        } header: {
            Text("左右气泡")
        } footer: {
            Text("图片气泡按九宫格保护区域拉伸，避免圆角变形。左右两侧可以独立设置颜色、样式和图片。")
        }
    }

    private var decorationsSection: some View {
        Section {
            if supports(.bubbleStyle) {
                BubbleDecorationsEditor(
                    decorations: Binding(
                        get: { draft.leftDecorations ?? [] },
                        set: { draft.leftDecorations = $0.isEmpty ? nil : $0 }
                    )
                )
                BubbleDecorationsEditor(
                    decorations: Binding(
                        get: { draft.rightDecorations ?? [] },
                        set: { draft.rightDecorations = $0.isEmpty ? nil : $0 }
                    )
                )
                Button {
                    draft.rightDecorations = draft.leftDecorations
                    draft.rightDecoration = draft.leftDecoration
                } label: {
                    Label("同步左右装饰", systemImage: "rectangle.2.swap")
                }
                .glassButtonStyle()
            }
        } header: {
            Text("左 / 右气泡装饰图层")
        } footer: {
            Text("每个装饰可独立设置位置、缩放、旋转、透明度、镜像和是否嵌入气泡内部；装饰不会拉伸气泡，也不会因长短消息改变位置。")
        }
    }

    private var assetsSection: some View {
        Section {
            if supports(.backgroundImage) {
                Picker(selection: $draft.backgroundAssetID) {
                    Text(l10n.t(.commonNone)).tag(UUID?.none)
                    ForEach(container.assetLibrary.assets(for: .wallpaper)) { asset in
                        Text(asset.originalName).tag(Optional(asset.id))
                    }
                } label: {
                    Text(l10n.t(.beautyWallpaper))
                }
            }

            if supports(.iconReplacement) {
                Picker(selection: $draft.iconAssetID) {
                    Text(l10n.t(.commonNone)).tag(UUID?.none)
                    ForEach(container.assetLibrary.assets(for: .icon)) { asset in
                        Text(asset.originalName).tag(Optional(asset.id))
                    }
                } label: {
                    Text(l10n.t(.beautyIcon))
                }
            }

            if supports(.backgroundImage) || supports(.iconReplacement) {
                NavigationLink {
                    AssetLibraryView()
                } label: {
                    Label(l10n.t(.beautyAssetsSection), systemImage: "photo.on.rectangle")
                }
            }
        } header: {
            Text(l10n.t(.beautyAssetsSection))
        } footer: {
            if supports(.iconReplacement), let requirement = adapter.requirements[.iconReplacement] {
                Text(requirement.detail.value(for: language))
            }
        }
    }

    @ViewBuilder
    private var unsupportedSection: some View {
        if !adapter.unsupportedList.isEmpty {
            Section {
                ForEach(adapter.unsupportedList) { capability in
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(capTitle(capability))
                                .font(.subheadline)
                            Text(adapter.requirement(for: capability).detail.value(for: language))
                                .font(.caption)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                        Spacer(minLength: GlassTheme.Spacing.sm)
                        StatusPill(
                            text: RequirementLevel.unsupported.localizedTitle.value(for: language),
                            tone: .neutral
                        )
                    }
                }
            } header: {
                Text(l10n.t(.beautyUnsupportedSection))
            }
        }
    }

    private var previewSection: some View {
        Section {
            ComponentPreviewView(scheme: draft)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            Text(l10n.t(.beautyPreviewNotApplied))
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.warning)
Text("预览不需要 IPA、证书或描述文件；编辑器里只修改本地主题。实际应用前请在主题详情里检测（需要 IPA 与受支持的插件）。")
                .font(.caption2)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
        } header: {
            Text(l10n.t(.beautyPreviewBadge))
        }
    }

    private var deleteSection: some View {
        Section {
            Button(l10n.t(.commonDelete), role: .destructive) {
                showDeleteConfirmation = true
            }
        }
    }

    // MARK: - Bindings

    private func supports(_ capability: BeautyCapability) -> Bool {
        adapter.supportedCapabilities.contains(capability)
    }

    private func capTitle(_ capability: BeautyCapability) -> String {
        capability.localizedTitle.value(for: language)
    }

    private func colorBinding(_ keyPath: WritableKeyPath<BeautyScheme, String?>, fallback: Color) -> Binding<Color> {
        Binding(
            get: { draft[keyPath: keyPath].flatMap(Color.init(hex:)) ?? fallback },
            set: { newValue in draft[keyPath: keyPath] = newValue.hexString() }
        )
    }

    private var bubbleStyleBinding: Binding<BubbleStyle> {
        Binding(
            get: { draft.bubbleStyle ?? .rounded },
            set: { draft.bubbleStyle = $0 }
        )
    }

    private var buttonStyleBinding: Binding<ThemeButtonStyle> {
        Binding(
            get: { draft.buttonStyle ?? .rounded },
            set: { draft.buttonStyle = $0 }
        )
    }

    private var resolvedOpacity: Double { draft.opacity ?? 1.0 }
    private var leftStyleBinding: Binding<BubbleStyle> {
        Binding(
            get: { draft.leftBubbleStyle ?? draft.bubbleStyle ?? .rounded },
            set: { draft.leftBubbleStyle = $0 }
        )
    }

    private var rightStyleBinding: Binding<BubbleStyle> {
        Binding(
            get: { draft.rightBubbleStyle ?? draft.bubbleStyle ?? .rounded },
            set: { draft.rightBubbleStyle = $0 }
        )
    }

    private var leftImageBinding: Binding<UUID?> {
        Binding(get: { draft.leftBubbleImageID }, set: { draft.leftBubbleImageID = $0 })
    }

    private var rightImageBinding: Binding<UUID?> {
        Binding(get: { draft.rightBubbleImageID }, set: { draft.rightBubbleImageID = $0 })
    }

    private var insetBinding: Binding<Double> {
        Binding(get: { draft.bubbleImageInset ?? 18 }, set: { draft.bubbleImageInset = $0 })
    }

    private var leftShapeBinding: Binding<BubbleShape> {
        Binding(
            get: { draft.leftBubbleShape ?? .rounded },
            set: { draft.leftBubbleShape = $0 }
        )
    }

    private var rightShapeBinding: Binding<BubbleShape> {
        Binding(
            get: { draft.rightBubbleShape ?? .rounded },
            set: { draft.rightBubbleShape = $0 }
        )
    }

    private var leftDecorationBinding: Binding<String> {
        Binding(
            get: { draft.leftDecoration ?? "" },
            set: { draft.leftDecoration = $0.isEmpty ? nil : $0 }
        )
    }

    private var rightDecorationBinding: Binding<String> {
        Binding(
            get: { draft.rightDecoration ?? "" },
            set: { draft.rightDecoration = $0.isEmpty ? nil : $0 }
        )
    }

    private var decorationScaleBinding: Binding<Double> {
        Binding(
            get: { draft.leftDecorationScale ?? 1.0 },
            set: { draft.leftDecorationScale = $0; draft.rightDecorationScale = $0 }
        )
    }

    private var borderWidthBinding: Binding<Double> {
        Binding(
            get: { draft.bubbleBorderWidth ?? 0 },
            set: { draft.bubbleBorderWidth = $0 }
        )
    }

    private var borderColorBinding: Binding<Color> {
        Binding(
            get: { draft.bubbleBorderHex.flatMap(Color.init(hex:)) ?? draft.accent.color },
            set: { draft.bubbleBorderHex = $0.hexString() }
        )
    }

    private var textInsetBinding: Binding<Double> {
        Binding(
            get: { draft.bubbleTextInset ?? 12 },
            set: { draft.bubbleTextInset = $0 }
        )
    }

    private var bubbleAnimationBinding: Binding<Bool> {
        Binding(
            get: { draft.bubbleAnimation ?? false },
            set: { draft.bubbleAnimation = $0 }
        )
    }

    private var bubbleGradientBinding: Binding<Bool> {
        Binding(
            get: { draft.bubbleGradient ?? false },
            set: { draft.bubbleGradient = $0 }
        )
    }

    private var bubbleShadowBinding: Binding<Bool> {
        Binding(
            get: { draft.bubbleShadow ?? false },
            set: { draft.bubbleShadow = $0 }
        )
    }

    private var availableShapes: [BubbleShape] {
        supports(.glassMaterial) ? BubbleShape.allCases : BubbleShape.allCases.filter { $0 != .glass }
    }

    private var resolvedSpacing: Double { draft.spacing ?? 10 }

    private var opacityBinding: Binding<Double> {
        Binding(get: { resolvedOpacity }, set: { draft.opacity = $0 })
    }

    private var spacingBinding: Binding<Double> {
        Binding(get: { resolvedSpacing }, set: { draft.spacing = $0 })
    }

    private var glassBinding: Binding<Bool> {
        Binding(get: { draft.glassMaterial ?? false }, set: { draft.glassMaterial = $0 })
    }

    // MARK: - Actions

    private func undo() {
        guard let previous = undoStack.popLast() else { return }
        redoStack.append(draft)
        isRestoring = true
        draft = previous
    }

    private func redo() {
        guard let next = redoStack.popLast() else { return }
        undoStack.append(draft)
        isRestoring = true
        draft = next
    }

    private func save() {
        switch container.beautyModel.save(draft) {
        case .created, .updated:
            saveErrorMessage = nil
            dismiss()
        case .invalidName:
            saveErrorMessage = l10n.t(.beautyNameRequired)
        case .failed:
            saveErrorMessage = container.beautyModel.lastError?.localizedDescription
                ?? l10n.t(.errorPersistence)
        }
    }
}
