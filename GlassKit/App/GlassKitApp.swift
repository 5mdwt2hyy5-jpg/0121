import SwiftUI

@main
struct GlassKitApp: App {
    @State private var container = AppContainer.live()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(container)
                .environment(container.settings)
                .tint(GlassTheme.Palette.accent)
        }
    }

}
