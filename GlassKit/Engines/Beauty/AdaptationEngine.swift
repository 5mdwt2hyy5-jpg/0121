import Foundation

/// Builds the adaptation plan for one scheme. Capabilities are declared by
/// plugin manifests (`wechat.chat`, `qq.tabBar`, …); GlassKit cannot verify that
/// a plugin really implements them, only that its manifest claims so.
struct AdaptationEngine {
    func build(
        scheme: BeautyScheme,
        plugins: [PluginRecord],
        environment: RuntimeEnvironmentAssessment,
        systemVersion: String,
        now: Date = Date()
    ) -> AdaptationReport {
        let deviceVersion = SemanticVersion(systemVersion)

        let areas = ClientAdaptationArea.allCases.map { area -> AreaCoverage in
            let required = "\(scheme.channel.rawValue).\(area.rawValue)"
            let records = plugins.filter { $0.manifest.capabilities.contains(required) }

            let candidates = records.map { record -> AdaptationCandidate in
                let manifest = record.manifest
                let iosOK = {
                    guard let deviceVersion, let minimum = SemanticVersion(manifest.minimumIOSVersion) else {
                        return false
                    }
                    return deviceVersion >= minimum
                }()
                let channelDeclared = !manifest.supportedVersions(for: scheme.channel).isEmpty

                return AdaptationCandidate(
                    pluginID: manifest.id,
                    name: manifest.name,
                    version: manifest.version,
                    risk: manifest.riskLevel,
                    compatible: iosOK && channelDeclared
                )
            }

            let status: CoverageStatus
            if candidates.contains(where: \.compatible) {
                status = .covered
            } else if candidates.isEmpty {
                status = .missing
            } else {
                status = .incompatible
            }

            return AreaCoverage(
                areaID: area.rawValue,
                requiredCapability: required,
                status: status,
                candidates: candidates
            )
        }

        let notes = LocalizedText(
            zhHans: "能力标识由插件清单声明，GlassKit 无法验证插件是否真的实现；客户端版本未知时，覆盖结论只代表「声明可用」。本报告不包含任何客户端代码或修改指令。",
            en: "Capability identifiers come from plugin manifests; GlassKit cannot verify that a plugin implements them. With an unknown client version, coverage only means \"declared available\". This report contains no client code and no modification instructions."
        )

        return AdaptationReport(
            formatVersion: AdaptationReport.currentFormatVersion,
            generatedAt: now,
            scheme: scheme,
            channel: scheme.channel,
            environment: environment,
            areas: areas,
            riskIDs: ["client-binary", "unknown-dylib"],
            notes: notes
        )
    }
}
