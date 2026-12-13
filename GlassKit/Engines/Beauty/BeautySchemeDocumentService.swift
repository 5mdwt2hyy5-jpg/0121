import Foundation

struct SchemeExportPayload: Codable {
    static let currentFormatVersion = 1

    var formatVersion: Int
    var exportedAt: Date
    var schemes: [BeautyScheme]
}

/// Reads and writes the JSON preset file used by export/import. The format is
/// deliberately independent of the local storage format: it is versioned,
/// human readable and never carries local asset identifiers, because images
/// are not part of the file.
struct BeautySchemeDocumentService {
    func encode(schemes: [BeautyScheme]) throws -> Data {
        let portable = schemes.map { scheme -> BeautyScheme in
            var copy = scheme
            copy.backgroundAssetID = nil
            copy.iconAssetID = nil
            return copy
        }

        let payload = SchemeExportPayload(
            formatVersion: SchemeExportPayload.currentFormatVersion,
            exportedAt: Date(),
            schemes: portable
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        do {
            return try encoder.encode(payload)
        } catch {
            throw AppError.encodingFailed(error.localizedDescription)
        }
    }

    /// Returns new presets with fresh identifiers so importing the same file
    /// twice never overwrites local edits.
    func decode(_ data: Data) throws -> [BeautyScheme] {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let payload: SchemeExportPayload
        do {
            payload = try decoder.decode(SchemeExportPayload.self, from: data)
        } catch {
            throw AppError.invalidSchemeDocument(error.localizedDescription)
        }

        guard payload.formatVersion >= 1 else {
            throw AppError.invalidSchemeDocument("unsupported format version \(payload.formatVersion)")
        }
        guard payload.formatVersion <= SchemeExportPayload.currentFormatVersion else {
            throw AppError.invalidSchemeDocument("format version \(payload.formatVersion) is newer than this app")
        }
        guard !payload.schemes.isEmpty else {
            throw AppError.invalidSchemeDocument("no presets in file")
        }

        let now = Date()
        return try payload.schemes.map { scheme in
            guard scheme.isValid else {
                throw AppError.invalidSchemeDocument("preset without a name")
            }

            var copy = scheme
            copy.id = UUID()
            copy.name = scheme.trimmedName
            copy.cornerRadius = min(max(scheme.cornerRadius, BeautyScheme.cornerRadiusRange.lowerBound),
                                    BeautyScheme.cornerRadiusRange.upperBound)
            copy.fontScale = min(max(scheme.fontScale, BeautyScheme.fontScaleRange.lowerBound),
                                 BeautyScheme.fontScaleRange.upperBound)
            copy.backgroundAssetID = nil
            copy.iconAssetID = nil
            copy.createdAt = now
            copy.updatedAt = now
            return copy
        }
    }

    func writeExportFile(schemes: [BeautyScheme]) throws -> URL {
        let data = try encode(schemes: schemes)

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let name = "GlassKit-presets-\(formatter.string(from: Date())).json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)

        do {
            try data.write(to: url, options: .atomic)
        } catch {
            throw AppError.storageUnavailable(error.localizedDescription)
        }
        return url
    }
}
