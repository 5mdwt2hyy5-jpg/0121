import Foundation
import UIKit

/// Reads a real app icon from a user-imported IPA when it exists as a loose
/// PNG. Icons kept only in Assets.car are not extracted. No bundled imitation
/// icon is returned when extraction fails.
enum IPAIconExtractor {
    @MainActor
    static func icon(for channel: SocialChannel, container: AppContainer) -> UIImage? {
        let bundle: String?
        switch channel {
        case .qq: bundle = "com.tencent.mqq"
        case .wechat: bundle = "com.tencent.xin"
        default: bundle = nil
        }
        guard let bundle,
              let analysis = container.analysisStore.analyses.first(where: { $0.bundleIdentifier == bundle }),
              let url = container.ipaAnalysisService.storedFileURL(for: analysis)
        else { return nil }

        guard let data = try? Data(contentsOf: url, options: .mappedIfSafe),
              let archive = try? ZipArchive(data: data) else { return nil }

        let iconEntries = archive.entries
            .filter { entry in
                let name = (entry.path as NSString).lastPathComponent.lowercased()
                return name.hasPrefix("appicon") && (name.hasSuffix(".png") || name.hasSuffix(".jpg") || name.hasSuffix(".jpeg"))
            }
            .sorted { $0.uncompressedSize > $1.uncompressedSize }

        for entry in iconEntries {
            guard entry.uncompressedSize <= 8 * 1024 * 1024,
                  let imageData = try? archive.data(for: entry, limit: 8 * 1024 * 1024),
                  let image = UIImage(data: imageData) else { continue }
            return image
        }
        return nil
    }
}
