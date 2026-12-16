import SwiftUI
import UIKit

/// Main resource hub: device info, QQ/WeChat app icons, saved themes and local assets.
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
            List {
                Section {
                    HStack(spacing: 8) {
                        Image(systemName: device.isSimulator ? "iphone.gen3" : "iphone")
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        Text(device.model)
                            .font(.subheadline.weight(.medium))
                        Spacer(minLength: 8)
                        Text("iOS \(device.systemVersion)")
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }

                Section {
                    HStack(spacing: 36) {
                        appEntry(.qq, image: "QQAppIcon", title: "QQ",
                                 status: t("本地主题可用", "Local themes ready"))
                        appEntry(.wechat, image: "WeChatAppIcon", title: t("微信", "WeChat"),
                                 status: t("本地主题可用", "Local themes ready"))
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 6)
                    .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                } header: {
                    Text(t("应用美化", "App theming"))
                } footer: {
                    Text(t("点击图标进入独立详情页。所有预览都在本应用内渲染，不会被标记为目标 App 已生效。",
                           "Tap an icon for its own detail page. Every preview is rendered inside this app and is never marked as applied to the target app."))
                }

                Section {
                    if container.beautyModel.allSchemes.isEmpty {
                        Text(t("还没有主题；进入 QQ 或微信详情页创建或导入。", "No themes yet; create or import one in a QQ or WeChat detail page."))
                            .font(.footnote)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    } else {
                        ForEach(container.beautyModel.allSchemes.prefix(5)) { scheme in
                            NavigationLink {
                                UserThemeDetailView(scheme: scheme)
                            } label: {
                                HStack(spacing: 10) {
                                    Circle()
                                        .fill(scheme.primaryHex.flatMap(Color.init(hex:)) ?? scheme.accent.color)
                                        .frame(width: 12, height: 12)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(scheme.trimmedName)
                                            .font(.subheadline)
                                        Text(scheme.channel.displayName.value(for: language))
                                            .font(.caption)
                                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                                    }
                                }
                            }
                        }
                    }
                    NavigationLink {
                        ThemeRecordsView()
                    } label: {
                        Label(t("主题制作记录", "Theme records"), systemImage: "clock.arrow.circlepath")
                    }
                } header: {
                    Text(t("我的主题", "My themes"))
                }

                Section {
                    NavigationLink {
                        AssetLibraryView()
                    } label: {
                        Label(t("本地素材", "Local assets"), systemImage: "photo.on.rectangle")
                    }
                    NavigationLink {
                        CapabilityMatrixView()
                    } label: {
                        Label(t("能力与权限", "Capability & permissions"), systemImage: "tablecells")
                    }
                } header: {
                    Text(t("资源", "Resources"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(t("资源", "Resources"))
        }
    }

    private func appEntry(_ channel: SocialChannel, image: String, title: String, status: String) -> some View {
        NavigationLink {
            AppDetailView(channel: channel)
        } label: {
            VStack(spacing: 6) {
                Image(image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .accessibilityHidden(true)
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(GlassTheme.Palette.textPrimary)
                Text(status)
                    .font(.caption2)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                    .lineLimit(1)
            }
            .frame(width: 112)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
