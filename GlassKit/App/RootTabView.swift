import SwiftUI

/// Three tabs: Resources, Files, Me. The tab bar is the system TabView bar
/// (Liquid Glass on iOS 26+); GlassKit never draws its own.
struct RootTabView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var router = container.router
        let l10n = settings.l10n

        TabView(selection: $router.selectedTab) {
            ResourcesView()
                .tabItem {
                    Label { Text(l10n.t(.tabResources)) } icon: { Image(systemName: AppTab.resources.symbolName) }
                }
                .tag(AppTab.resources)

            FilesView()
                .tabItem {
                    Label { Text(l10n.t(.tabFiles)) } icon: { Image(systemName: AppTab.files.symbolName) }
                }
                .tag(AppTab.files)

            ProfileView()
                .tabItem {
                    Label { Text(l10n.t(.tabProfile)) } icon: { Image(systemName: AppTab.profile.symbolName) }
                }
                .tag(AppTab.profile)
        }
        .tint(GlassTheme.Palette.accent)
    }
}
