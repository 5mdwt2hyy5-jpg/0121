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
                .preferredColorScheme(colorScheme)
        }
    }

    private var colorScheme: ColorScheme? {
        switch container.settings.appearance {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
