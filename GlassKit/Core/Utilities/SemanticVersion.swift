import Foundation

/// Compares dotted version strings such as `8.0.50` or `26.1`.
struct SemanticVersion: Hashable, Codable, Comparable, CustomStringConvertible {
    let components: [Int]

    init?(_ raw: String) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        var values: [Int] = []
        for part in trimmed.split(separator: ".", omittingEmptySubsequences: false) {
            guard !part.isEmpty, let value = Int(part), value >= 0 else { return nil }
            values.append(value)
        }
        guard !values.isEmpty else { return nil }
        self.components = values
    }

    var description: String {
        components.map(String.init).joined(separator: ".")
    }

    static func < (lhs: SemanticVersion, rhs: SemanticVersion) -> Bool {
        let count = max(lhs.components.count, rhs.components.count)
        for index in 0..<count {
            let left = index < lhs.components.count ? lhs.components[index] : 0
            let right = index < rhs.components.count ? rhs.components[index] : 0
            if left != right { return left < right }
        }
        return false
    }

    /// Equality ignores trailing zeroes so `17` equals `17.0`, matching the
    /// ordering above and keeping `Comparable` consistent.
    static func == (lhs: SemanticVersion, rhs: SemanticVersion) -> Bool {
        let count = max(lhs.components.count, rhs.components.count)
        for index in 0..<count {
            let left = index < lhs.components.count ? lhs.components[index] : 0
            let right = index < rhs.components.count ? rhs.components[index] : 0
            if left != right { return false }
        }
        return true
    }

    func hash(into hasher: inout Hasher) {
        var normalised = components
        while normalised.count > 1 && normalised.last == 0 {
            normalised.removeLast()
        }
        hasher.combine(normalised)
    }

    func isAtLeast(_ other: SemanticVersion) -> Bool {
        !(self < other)
    }
}
