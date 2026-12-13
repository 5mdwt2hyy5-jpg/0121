import Foundation
import Observation

enum AppTab: String, CaseIterable, Identifiable, Hashable {
    case home
    case beauty
    case signing
    case plugins
    case profile

    var id: String { rawValue }

    var titleKey: L10nKey {
        switch self {
        case .home: .tabHome
        case .beauty: .tabBeauty
        case .signing: .tabSigning
        case .plugins: .tabPlugins
        case .profile: .tabProfile
        }
    }

    var symbolName: String {
        switch self {
        case .home: "house"
        case .beauty: "paintbrush.pointed"
        case .signing: "signature"
        case .plugins: "puzzlepiece.extension"
        case .profile: "person.crop.circle"
        }
    }
}

@MainActor
@Observable
final class AppRouter {
    var selectedTab: AppTab = .home

    func open(_ tab: AppTab) {
        selectedTab = tab
    }
}
