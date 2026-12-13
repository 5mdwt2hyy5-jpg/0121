import SwiftUI

/// Native five tab layout. The bar itself is the system TabView bar; on iOS 26
/// it renders with Liquid Glass automatically and GlassKit never draws a
/// replacement bar.
struct RootTabView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var router = container.router
        let l10n = settings.l10n

        TabView(selection: $router.selectedTab) {
            HomeView()
                .tabItem {
                    Label { Text(l10n.t(.tabHome)) } icon: { Image(systemName: AppTab.home.symbolName) }
                }
                .tag(AppTab.home)

            BeautyView()
                .tabItem {
                    Label { Text(l10n.t(.tabBeauty)) } icon: { Image(systemName: AppTab.beauty.symbolName) }
                }
                .tag(AppTab.beauty)

            SigningView()
                .tabItem {
                    Label { Text(l10n.t(.tabSigning)) } icon: { Image(systemName: AppTab.signing.symbolName) }
                }
                .tag(AppTab.signing)

            PluginsView()
                .tabItem {
                    Label { Text(l10n.t(.tabPlugins)) } icon: { Image(systemName: AppTab.plugins.symbolName) }
                }
                .tag(AppTab.plugins)

            ProfileView()
                .tabItem {
                    Label { Text(l10n.t(.tabProfile)) } icon: { Image(systemName: AppTab.profile.symbolName) }
                }
                .tag(AppTab.profile)
        }
    }
}
