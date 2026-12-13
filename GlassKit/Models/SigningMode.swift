import Foundation

/// Reference information about the signing options a user realistically has.
/// The descriptions are deliberately precise about free, paid development,
/// Ad Hoc, App Store and enterprise signing; they are never merged together.
struct SigningMode: Identifiable, Hashable {
    enum Kind: String, Hashable {
        case freePersonal
        case development
        case adHoc
        case appStore
        case enterprise
        case unsigned
    }

    let kind: Kind
    let title: LocalizedText
    let summary: LocalizedText
    let requirements: [LocalizedText]
    let limitations: [LocalizedText]
    let canInstallOnDevice: Bool
    let canDistributeThroughStore: Bool

    var id: String { kind.rawValue }
}
