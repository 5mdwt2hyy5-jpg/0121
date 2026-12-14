import SwiftUI

/// Four native tabs. Beauty is the default workspace. The tab bar itself is the
/// system TabView bar (Liquid Glass on iOS 26+); GlassKit never draws its own.
struct RootTabView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var router = container.router
        let l10n = settings.l10n

        TabView(selection: $router.selectedTab) {
            BeautyView()
                .tabItem {
                    Label { Text(l10n.t(.tabBeauty)) } icon: { Image(systemName: AppTab.beauty.symbolName) }
                }
                .tag(AppTab.beauty)

            ResourcesView()
                .tabItem {
                    Label { Text(l10n.t(.tabResources)) } icon: { Image(systemName: AppTab.resources.symbolName) }
                }
                .tag(AppTab.resources)

            DiscoverView()
                .tabItem {
                    Label { Text(l10n.t(.tabDiscover)) } icon: { Image(systemName: AppTab.discover.symbolName) }
                }
                .tag(AppTab.discover)

            ProfileView()
                .tabItem {
                    Label { Text(l10n.t(.tabProfile)) } icon: { Image(systemName: AppTab.profile.symbolName) }
                }
                .tag(AppTab.profile)
        }
        .tint(GlassTheme.Palette.accent)
    }
}
