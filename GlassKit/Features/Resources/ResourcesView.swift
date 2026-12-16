import SwiftUI
import UIKit

/// Resources home, following the reference app-selector layout: a light glass
/// header, native squircle app icons, and white rounded app cards.
struct ResourcesView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var device: DeviceProfile { container.deviceInfoProvider.current() }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    deviceLine
                    appSection
                    myThemesSection
                    resourceLinks
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 28)
                .frame(maxWidth: GlassTheme.Layout.maxContentWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .background {
                LinearGradient(
                    colors: [Color(red: 0.88, green: 0.95, blue: 1.0), Color(red: 0.95, green: 0.98, blue: 1.0)],
                    startPoint: .topLeading,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("GlassKit")
                        .font(.system(size: 32, weight: .bold))
                    Text(t("为熟悉的应用，开启个性主题", "Personal themes for the apps you know"))
                        .font(.subheadline)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
                Spacer()
                NavigationLink {
                    AboutView()
                } label: {
                    Image(systemName: "info.circle")
                        .font(.title3)
                        .foregroundStyle(GlassTheme.Palette.accent)
                        .frame(width: 38, height: 38)
                }
                .glassCircle()
            }

            HStack(spacing: 14) {
                Label(t("各应用独立管理", "Independent per app"), systemImage: "circle.grid.2x2")
                Label(t("本地预览安全", "Safe local preview"), systemImage: "eye")
            }
            .font(.caption)
            .foregroundStyle(GlassTheme.Palette.textSecondary)
        }
    }

    private var deviceLine: some View {
        HStack(spacing: 8) {
            Image(systemName: device.isSimulator ? "iphone.gen3" : "iphone")
                .foregroundStyle(GlassTheme.Palette.textSecondary)
            Text(device.model)
                .font(.footnote.weight(.medium))
            Spacer(minLength: 8)
            Text("iOS \(device.systemVersion)")
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
        }
        .padding(.horizontal, 4)
    }

    private var appSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(t("选择应用", "Choose an app"))
                    .font(.title3.weight(.bold))
                Spacer()
                Text(t("2 个应用", "2 apps"))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }

            NavigationLink {
                AppDetailView(channel: .qq)
            } label: {
                appCard(
                    image: "QQAppIcon",
                    title: "QQ",
                    subtitle: t("熟悉的聊天，轻盈的新主题", "Familiar chat, lighter theme"),
                    tags: [t("本地主题", "Local themes"), t("需检测", "Detection required")]
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                AppDetailView(channel: .wechat)
            } label: {
                appCard(
                    image: "WeChatAppIcon",
                    title: t("微信", "WeChat"),
                    subtitle: t("让日常交流多一点个性", "A little more personal"),
                    tags: [t("本地主题", "Local themes"), t("需检测", "Detection required")]
                )
            }
            .buttonStyle(.plain)

            Text(t("目前资源页只提供 QQ 与微信；其他应用没有已验证的适配，不会显示为可用。",
                   "Only QQ and WeChat are available here; other apps have no verified adaptation and are not shown as available."))
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .padding(.horizontal, 4)
        }
    }

    private func appCard(image: String, title: String, subtitle: String, tags: [String]) -> some View {
        HStack(spacing: 14) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 68, height: 68)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(GlassTheme.Palette.textPrimary)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    ForEach(tags, id: \.self) { tag in
                        Text(tag)
                            .font(.caption2)
                            .foregroundStyle(GlassTheme.Palette.accent)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(GlassTheme.Palette.accent.opacity(0.11), in: Capsule())
                    }
                }
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(GlassTheme.Palette.textTertiary)
        }
        .padding(14)
        .background(Color.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.white.opacity(0.8), lineWidth: 1)
        )
    }

    private var myThemesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(t("我的主题", "My themes"))
                    .font(.title3.weight(.bold))
                Spacer()
                NavigationLink {
                    ThemeRecordsView()
                } label: {
                    Text(t("全部", "All"))
                        .font(.caption)
                }
            }

            if container.beautyModel.allSchemes.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "paintpalette")
                        .foregroundStyle(GlassTheme.Palette.accent)
                    Text(t("还没有主题；进入 QQ 或微信详情页创建或导入。", "No themes; create or import one inside QQ or WeChat."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            } else {
                ForEach(container.beautyModel.allSchemes.prefix(3)) { scheme in
                    NavigationLink {
                        UserThemeDetailView(scheme: scheme)
                    } label: {
                        HStack(spacing: 10) {
                            Circle()
                                .fill(scheme.primaryHex.flatMap(Color.init(hex:)) ?? scheme.accent.color)
                                .frame(width: 14, height: 14)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(scheme.trimmedName)
                                    .font(.subheadline)
                                    .foregroundStyle(GlassTheme.Palette.textPrimary)
                                Text(scheme.channel.displayName.value(for: language))
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption2)
                                .foregroundStyle(GlassTheme.Palette.textTertiary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var resourceLinks: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(t("资源", "Resources"))
                .font(.title3.weight(.bold))
            VStack(spacing: 0) {
                NavigationLink {
                    AssetLibraryView()
                } label: {
                    resourceRow(t("本地素材", "Local assets"), systemImage: "photo.on.rectangle")
                }
                Divider().padding(.leading, 44)
                NavigationLink {
                    CapabilityMatrixView()
                } label: {
                    resourceRow(t("能力与权限", "Capability & permissions"), systemImage: "tablecells")
                }
                Divider().padding(.leading, 44)
                NavigationLink {
                    ThemeRecordsView()
                } label: {
                    resourceRow(t("主题制作记录", "Theme records"), systemImage: "clock.arrow.circlepath")
                }
            }
            .background(Color.white.opacity(0.86), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private func resourceRow(_ title: String, systemImage: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .foregroundStyle(GlassTheme.Palette.accent)
                .frame(width: 24)
            Text(title)
                .font(.subheadline)
                .foregroundStyle(GlassTheme.Palette.textPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption2)
                .foregroundStyle(GlassTheme.Palette.textTertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}
