import Foundation

/// What GlassKit can actually observe about the runtime environment. Absence of
/// jailbreak indicators is not proof of a clean device, and presence does not
/// guarantee that injection into a third-party app will work.
struct RuntimeEnvironmentAssessment: Codable, Hashable {
    let isSimulator: Bool
    let systemVersion: String
    let deviceModel: String
    let injectedLibraries: [String]
    let jailbreakIndicators: [String]
    let injectionToolSchemes: [String]
    let signingKind: String
    let allowsInjection: Bool
    let note: LocalizedText
}
