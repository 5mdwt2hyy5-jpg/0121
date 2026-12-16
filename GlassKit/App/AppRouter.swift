import Foundation
import Observation

enum AppTab: String, CaseIterable, Identifiable, Hashable {
    case beauty
    case resources
    case files
    case discover
    case profile

    var id: String { rawValue }

    var titleKey: L10nKey {
        switch self {
        case .beauty: .tabBeauty
        case .resources: .tabResources
        case .files: .tabFiles
        case .discover: .tabDiscover
        case .profile: .tabProfile
        }
    }

    var symbolName: String {
        switch self {
        case .beauty: "paintbrush.pointed"
        case .resources: "square.stack.3d.up"
        case .files: "folder"
        case .discover: "book"
        case .profile: "person.crop.circle"
        }
    }
}

@MainActor
@Observable
final class AppRouter {
    var selectedTab: AppTab = .resources

    func open(_ tab: AppTab) {
        selectedTab = tab
    }
}
