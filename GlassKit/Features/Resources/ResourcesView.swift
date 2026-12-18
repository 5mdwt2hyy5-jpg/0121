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
                    deviceLine
                    appSection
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
            NavigationLink {
                AppDetailView(channel: .qq)
            } label: {
                appCard(
                    channel: .qq,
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
                    channel: .wechat,
                    title: t("微信", "WeChat"),
                    subtitle: t("让日常交流多一点个性", "A little more personal"),
                    tags: [t("本地主题", "Local themes"), t("需检测", "Detection required")]
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                AppDetailView(channel: .douyin)
            } label: {
                appCard(
                    channel: .douyin,
                    title: "抖音",
                    subtitle: t("独立的顶栏、底栏与右侧按钮模块", "Separate top bar, bottom bar and right-side button modules"),
                    tags: [t("独立模块", "Separate modules"), t("需检测", "Detection required")]
                )
            }
            .buttonStyle(.plain)

            Text(t("QQ、微信、抖音各自使用独立模块；图标来自公开 App Store 信息，不使用仿制图标。",
                   "QQ, WeChat and Douyin each have separate modules; icons come from public App Store listings, never imitation icons."))
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .padding(.horizontal, 4)
        }
    }

    private func appCard(channel: SocialChannel, title: String, subtitle: String, tags: [String]) -> some View {
        HStack(spacing: 14) {
            AppIconView(channel: channel, size: 68)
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

    private var resourceLinks: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(t("资源", "Resources"))
                .font(.title3.weight(.bold))
            VStack(spacing: 0) {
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
