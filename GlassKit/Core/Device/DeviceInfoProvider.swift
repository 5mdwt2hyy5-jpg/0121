import Foundation
import UIKit
import Darwin

/// Real device facts only. Every field comes from an API iOS allows; nothing
/// is inferred or invented.
struct DeviceProfile: Equatable {
    let model: String
    let machineIdentifier: String
    let systemName: String
    let systemVersion: String
    let isSimulator: Bool

    var systemDescription: String {
        "\(systemName) \(systemVersion)"
    }

    /// Adds the OS build suffix, e.g. `iOS 26.1 (23B85)`. The build number comes
    /// from `ProcessInfo.operatingSystemVersionString`, which iOS formats as
    /// "Version 26.1 (Build 23B85)".
    var systemDescriptionWithBuild: String {
        let raw = ProcessInfo.processInfo.operatingSystemVersionString
        guard let buildStart = raw.range(of: "Build ") else {
            return systemDescription
        }
        let build = raw[buildStart.upperBound...].prefix { $0 != ")" }
        guard !build.isEmpty else { return systemDescription }
        return "\(systemName) \(systemVersion) (\(build))"
    }
}

@MainActor
struct DeviceInfoProvider {
    func current() -> DeviceProfile {
        let device = UIDevice.current

        #if targetEnvironment(simulator)
        let isSimulator = true
        #else
        let isSimulator = false
        #endif

        return DeviceProfile(
            model: device.model,
            machineIdentifier: Self.machineIdentifier(),
            systemName: device.systemName,
            systemVersion: device.systemVersion,
            isSimulator: isSimulator
        )
    }

    /// The hardware identifier, e.g. `iPhone17,1`. This is the same value
    /// `uname` reports and is not the marketing name.
    static func machineIdentifier() -> String {
        var systemInfo = utsname()
        guard uname(&systemInfo) == 0 else { return "unknown" }
        return withUnsafePointer(to: &systemInfo.machine) { pointer in
            pointer.withMemoryRebound(to: CChar.self, capacity: 256) { characters in
                String(cString: characters)
            }
        }
    }
}
