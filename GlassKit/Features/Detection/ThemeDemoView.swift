import SwiftUI
import UIKit

/// Inline demo for a theme: chat, search, profile and tab bar rendered from the
/// same theme data. It is a simulation inside the app, not a screenshot of a
/// modified client. The chat tab reuses the tappable chat preview.
struct ThemeDemoView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let scheme: BeautyScheme

    enum Screen: String, CaseIterable, Identifiable {
        case chat
        case search
        case profile
        case tabBar

        var id: String { rawValue }
    }

    @State private var screen: Screen = .chat

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private func title(_ screen: Screen) -> String {
        switch screen {
        case .chat: t("聊天", "Chat")
        case .search: t("搜索", "Search")
        case .profile: t("我的", "Profile")
        case .tabBar: t("底栏", "Tab bar")
        }
    }

    private var primary: Color {
        scheme.primaryHex.flatMap(Color.init(hex:)) ?? scheme.accent.color
    }

    private var background: Color {
        scheme.backgroundHex.flatMap(Color.init(hex:)) ?? scheme.background.color
    }

    private var surface: Color {
        scheme.secondaryHex.flatMap(Color.init(hex:)) ?? primary.opacity(0.16)
    }

    private var navigationColor: Color {
        scheme.navigationHex.flatMap(Color.init(hex:)) ?? primary.opacity(0.18)
    }

    private var textColor: Color {
        scheme.fontHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.textPrimary
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker(t("演示界面", "Demo screen"), selection: $screen) {
                ForEach(Screen.allCases) { item in
                    Text(title(item)).tag(item)
                }
            }
            .pickerStyle(.segmented)

            if screen == .chat {
                BeautyPreviewCard(scheme: scheme)
            } else {
                mockScreen
                    .frame(height: 230)
                    .clipShape(RoundedRectangle(cornerRadius: scheme.cornerRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: scheme.cornerRadius, style: .continuous)
                            .strokeBorder(GlassTheme.Palette.stroke, lineWidth: 0.5)
                    )
            }

            if screen == .chat {
                NavigationLink {
                    BeautyFullPreviewView(scheme: scheme)
                } label: {
                    Label(t("打开全屏演示", "Open full demo"), systemImage: "rectangle.expand.vertical")
                        .font(.caption)
                }
            }

            Text(t("演示只使用当前主题的数据渲染，用于预览；不会写入微信或 QQ。",
                   "The demo renders with this theme's data for preview only; it is not written to WeChat or QQ."))
                .font(.caption2)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
        }
    }

    private var mockScreen: some View {
        ZStack {
            background
            switch screen {
            case .chat:
                EmptyView()
            case .search:
                searchMock
            case .profile:
                profileMock
            case .tabBar:
                tabBarMock
            }
        }
    }

    private var searchMock: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(textColor.opacity(0.5))
                Text(t("搜索", "Search"))
                    .font(.system(size: 13 * scheme.fontScale, design: scheme.font.design))
                    .foregroundStyle(textColor.opacity(0.45))
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(surface.opacity(0.9), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(12)

            VStack(spacing: 10) {
                ForEach(1..<4, id: \.self) { index in
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(primary.opacity(0.25))
                            .frame(width: 36, height: 36)
                        VStack(alignment: .leading, spacing: 4) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(textColor.opacity(0.55))
                                .frame(width: 120, height: 9)
                            RoundedRectangle(cornerRadius: 3)
                                .fill(textColor.opacity(0.25))
                                .frame(width: 80, height: 8)
                        }
                        Spacer()
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(background.opacity(0.85), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.horizontal, 12)

            Spacer()
        }
        .background(navigationColor.opacity(0.25))
    }

    private var profileMock: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Circle()
                    .fill(primary.opacity(0.75))
                    .frame(width: 54, height: 54)
                    .overlay(Text("Me").font(.caption.weight(.semibold)).foregroundStyle(.white))
                VStack(alignment: .leading, spacing: 4) {
                    Text(scheme.trimmedName.isEmpty ? scheme.channel.displayName.value(for: language) : scheme.trimmedName)
                        .font(.system(size: 15 * scheme.fontScale, weight: .semibold, design: scheme.font.design))
                        .foregroundStyle(textColor)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(textColor.opacity(0.25))
                        .frame(width: 100, height: 8)
                }
                Spacer()
            }
            .padding(.horizontal, 16)

            VStack(spacing: 1) {
                ForEach(0..<3, id: \.self) { _ in
                    HStack {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(textColor.opacity(0.45))
                            .frame(width: 90, height: 9)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundStyle(textColor.opacity(0.35))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(background.opacity(0.9))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .padding(.horizontal, 12)

            Spacer()
        }
        .padding(.top, 16)
        .background(navigationColor.opacity(0.25))
    }

    private var tabBarMock: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(surface.opacity(0.75))
                    .frame(width: 180, height: 80)
                Spacer()
            }
            .padding(.top, 40)
            Spacer()
            HStack(spacing: 0) {
                let symbols = ["message", "person.2", "safari", "person"]
                ForEach(symbols.indices, id: \.self) { index in
                    VStack(spacing: 4) {
                        Image(systemName: symbols[index])
                            .font(.system(size: 18))
                        RoundedRectangle(cornerRadius: 2)
                            .fill(textColor.opacity(index == 0 ? 0.7 : 0.35))
                            .frame(width: 24, height: 4)
                    }
                    .foregroundStyle(index == 0 ? primary : textColor.opacity(0.45))
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 9)
            .padding(.bottom, 10)
            .background(scheme.glassMaterial == true ? AnyShapeStyle(Material.ultraThinMaterial) : AnyShapeStyle(surface.opacity(0.85)))
        }
    }
}
