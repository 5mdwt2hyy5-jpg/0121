import Foundation
import UIKit

/// Read-only environment checks. All probes are injected so tests can simulate
/// a jailbroken device without touching the filesystem or UIKit.
@MainActor
struct RuntimeEnvironmentProbe {
    var fileExists: (String) -> Bool = { FileManager.default.fileExists(atPath: $0) }
    var environment: [String: String] = ProcessInfo.processInfo.environment
    var canOpenURL: (String) -> Bool = { value in
        guard let url = URL(string: value) else { return false }
        return UIApplication.shared.canOpenURL(url)
    }

    private let jailbreakPaths = [
        "/var/jb",
        "/Applications/Cydia.app",
        "/usr/sbin/sshd",
        "/private/var/lib/apt",
        "/var/lib/dpkg/status",
        "/usr/bin/ssh"
    ]

    private let injectionSchemes = ["cydia://", "sileo://", "zbra://", "zebra://"]

    func assess(signing: SigningEnvironmentSummary, device: DeviceProfile) -> RuntimeEnvironmentAssessment {
        let existingPaths = jailbreakPaths.filter { fileExists($0) }

        var injected: [String] = []
        for key in ["DYLD_INSERT_LIBRARIES", "_DYLD_INSERT_LIBRARIES"] {
            if let value = environment[key]?
                .split(separator: ":")
                .map(String.init)
                .filter({ !$0.isEmpty }) {
                injected.append(contentsOf: value)
            }
        }

        let schemes = injectionSchemes.filter { canOpenURL($0) }
        let allowsInjection = !existingPaths.isEmpty || !injected.isEmpty || !schemes.isEmpty

        let note: LocalizedText
        if device.isSimulator {
            note = LocalizedText(
                zhHans: "模拟器无法反映真机的注入环境，结论只能作为参考。",
                en: "The simulator cannot represent a real device's injection environment; the result is indicative only."
            )
        } else if allowsInjection {
            note = LocalizedText(
                zhHans: "检测到越狱或注入迹象。即使如此，向微信/QQ 注入仍取决于目标 App 的签名与权限；GlassKit 自身不会执行任何注入。",
                en: "Jailbreak or injection indicators were found. Even so, injecting into WeChat/QQ still depends on the target's signing and entitlements; GlassKit itself never performs injection."
            )
        } else {
            note = LocalizedText(
                zhHans: "未检测到越狱或注入迹象。iOS 沙盒下无法向微信/QQ 注入代码，只能使用受支持的修改版客户端或插件方案；GlassKit 只做预览与清单管理。",
                en: "No jailbreak or injection indicators found. Under the iOS sandbox, code cannot be injected into WeChat/QQ; only a supported modified client or plugin scheme can do that. GlassKit only previews and manages manifests."
            )
        }

        return RuntimeEnvironmentAssessment(
            isSimulator: device.isSimulator,
            systemVersion: device.systemVersion,
            deviceModel: device.model,
            injectedLibraries: injected,
            jailbreakIndicators: existingPaths,
            injectionToolSchemes: schemes,
            signingKind: signing.kind.rawValue,
            allowsInjection: allowsInjection,
            note: note
        )
    }
}
