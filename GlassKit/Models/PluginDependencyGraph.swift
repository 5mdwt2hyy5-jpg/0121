import Foundation

struct PluginDependencyIssue: Identifiable, Codable, Hashable, Sendable {
    enum Kind: String, Codable, Sendable {
        case missing
        case versionMismatch
        case cycle
        case conflict

        var localizedTitle: LocalizedText {
            switch self {
            case .missing: LocalizedText(zhHans: "缺少依赖", en: "Missing dependency")
            case .versionMismatch: LocalizedText(zhHans: "版本不匹配", en: "Version mismatch")
            case .cycle: LocalizedText(zhHans: "依赖环", en: "Dependency cycle")
            case .conflict: LocalizedText(zhHans: "冲突", en: "Conflict")
            }
        }
    }

    let id: String
    let kind: Kind
    let pluginID: String
    let relatedID: String
    let requiredVersion: String?
    let message: LocalizedText
}

struct PluginDependencyAnalysis: Sendable {
    let issues: [PluginDependencyIssue]
    let dependents: [String: [String]]

    func issues(for pluginID: String) -> [PluginDependencyIssue] {
        issues.filter { $0.pluginID == pluginID }
    }

    func dependents(of pluginID: String) -> [String] {
        dependents[pluginID] ?? []
    }

    func conflicts(for pluginID: String) -> [String] {
        issues
            .filter { $0.kind == .conflict && ($0.pluginID == pluginID || $0.relatedID == pluginID) }
            .map { $0.pluginID == pluginID ? $0.relatedID : $0.pluginID }
    }
}

/// Pure, offline graph analysis over the imported manifests: missing
/// dependencies, version mismatches, dependency cycles, declared conflicts and
/// reverse dependencies.
enum PluginDependencyAnalyzer {
    static func analyze(records: [PluginRecord]) -> PluginDependencyAnalysis {
        let manifests = records.map(\.manifest)
        let byID = Dictionary(uniqueKeysWithValues: manifests.map { ($0.id, $0) })

        var issues: [PluginDependencyIssue] = []
        var dependents: [String: [String]] = [:]

        for manifest in manifests {
            for dependency in manifest.dependencies where dependency.id != manifest.id {
                dependents[dependency.id, default: []].append(manifest.id)

                guard let installed = byID[dependency.id] else {
                    issues.append(PluginDependencyIssue(
                        id: "missing-\(manifest.id)-\(dependency.id)",
                        kind: .missing,
                        pluginID: manifest.id,
                        relatedID: dependency.id,
                        requiredVersion: dependency.minimumVersion,
                        message: LocalizedText(
                            zhHans: "缺少依赖插件 \(dependency.id)，需要 \(dependency.minimumVersion) 或更高版本。",
                            en: "Missing dependency \(dependency.id); \(dependency.minimumVersion) or later is required."
                        )
                    ))
                    continue
                }

                if let required = SemanticVersion(dependency.minimumVersion),
                   let current = SemanticVersion(installed.version),
                   current < required {
                    issues.append(PluginDependencyIssue(
                        id: "version-\(manifest.id)-\(dependency.id)",
                        kind: .versionMismatch,
                        pluginID: manifest.id,
                        relatedID: dependency.id,
                        requiredVersion: dependency.minimumVersion,
                        message: LocalizedText(
                            zhHans: "依赖 \(dependency.id) 版本过低：需要 \(required)，当前 \(current)。",
                            en: "Dependency \(dependency.id) is too old: \(required) required, \(current) installed."
                        )
                    ))
                }
            }
        }

        issues.append(contentsOf: cycles(in: manifests))
        issues.append(contentsOf: conflicts(in: manifests))

        let unique = Dictionary(grouping: issues, by: \.id).compactMap { $0.value.first }
        return PluginDependencyAnalysis(issues: unique.sorted { $0.id < $1.id }, dependents: dependents)
    }

    private static func cycles(in manifests: [PluginManifest]) -> [PluginDependencyIssue] {
        let byID = Dictionary(uniqueKeysWithValues: manifests.map { ($0.id, $0) })
        var state: [String: Int] = [:] // 0 unvisited, 1 visiting, 2 done
        var stack: [String] = []
        var found: [PluginDependencyIssue] = []

        func visit(_ id: String) {
            state[id] = 1
            stack.append(id)

            for dependency in byID[id]?.dependencies ?? [] where dependency.id != id {
                guard byID[dependency.id] != nil else { continue }
                let dependencyState = state[dependency.id] ?? 0
                if dependencyState == 1 {
                    if let start = stack.firstIndex(of: dependency.id) {
                        let path = Array(stack[start...]) + [dependency.id]
                        let signature = path.joined(separator: " → ")
                        found.append(PluginDependencyIssue(
                            id: "cycle-\(path.dropLast().sorted().joined(separator: "-"))",
                            kind: .cycle,
                            pluginID: dependency.id,
                            relatedID: path.count > 1 ? path[path.count - 2] : dependency.id,
                            requiredVersion: nil,
                            message: LocalizedText(
                                zhHans: "检测到依赖环：\(signature)。这些插件互相依赖，无法确定加载顺序。",
                                en: "Dependency cycle detected: \(signature). These plugins depend on each other, so load order is undefined."
                            )
                        ))
                    }
                } else if dependencyState == 0 {
                    visit(dependency.id)
                }
            }

            stack.removeLast()
            state[id] = 2
        }

        for manifest in manifests where (state[manifest.id] ?? 0) == 0 {
            visit(manifest.id)
        }
        return found
    }

    private static func conflicts(in manifests: [PluginManifest]) -> [PluginDependencyIssue] {
        let ids = manifests.map(\.id)
        var seen: Set<String> = []
        var found: [PluginDependencyIssue] = []

        for manifest in manifests {
            for otherID in manifest.conflictsWith where ids.contains(otherID) {
                let pair = [manifest.id, otherID].sorted().joined(separator: "+")
                guard seen.insert(pair).inserted else { continue }
                found.append(PluginDependencyIssue(
                    id: "conflict-\(pair)",
                    kind: .conflict,
                    pluginID: manifest.id,
                    relatedID: otherID,
                    requiredVersion: nil,
                    message: LocalizedText(
                        zhHans: "\(manifest.id) 声明与 \(otherID) 冲突，二者不应同时启用。",
                        en: "\(manifest.id) declares a conflict with \(otherID); they should not be enabled together."
                    )
                ))
            }
        }
        return found
    }
}
