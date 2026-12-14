import CryptoKit
import Foundation

enum IPAInspectionError: Error, Equatable {
    case notAnIPA
    case missingPayload
    case missingInfoPlist
    case unreadableInfoPlist
}

/// Static, read-only IPA analysis. Nothing is executed, re-signed or modified;
/// the archive is parsed in memory and the original file stays untouched.
struct IPAInspector: Sendable {
    private let executablePrefixLimit = 8 * 1024 * 1024

    func analyze(
        data: Data,
        fileName: String,
        storedFileName: String?,
        systemVersion: String? = nil,
        now: Date = Date()
    ) throws -> IPAAnalysis {
        let archive: ZipArchive
        do {
            archive = try ZipArchive(data: data)
        } catch {
            throw IPAInspectionError.notAnIPA
        }

        guard let appPath = Self.appDirectory(in: archive.entries) else {
            throw IPAInspectionError.missingPayload
        }

        let infoPlistEntry = archive.entry(path: "\(appPath)/Info.plist")
        guard let infoPlistEntry else { throw IPAInspectionError.missingInfoPlist }
        guard let infoPlistData = try? archive.data(for: infoPlistEntry),
              let info = try? PropertyListSerialization.propertyList(from: infoPlistData, options: [], format: nil) as? [String: Any] else {
            throw IPAInspectionError.unreadableInfoPlist
        }

        let bundleIdentifier = info["CFBundleIdentifier"] as? String
        let version = info["CFBundleShortVersionString"] as? String
        let buildNumber = info["CFBundleVersion"] as? String
        let minimumOS = info["MinimumOSVersion"] as? String
        let executableName = info["CFBundleExecutable"] as? String

        var machO = MachOInfo()
        let executablePath: String
        if let executableName, !executableName.isEmpty {
            executablePath = "\(appPath)/\(executableName)"
        } else {
            executablePath = "\(appPath)/\((appPath as NSString).lastPathComponent.replacingOccurrences(of: ".app", with: ""))"
        }

        if let entry = archive.entry(path: executablePath),
           let prefix = try? archive.data(for: entry, limit: executablePrefixLimit) {
            machO = (try? MachOInspector.inspect(data: prefix)) ?? MachOInfo()
        }

        let profileData = archive.entry(path: "\(appPath)/embedded.mobileprovision").flatMap { try? archive.data(for: $0) }
        let profileContent = profileData.flatMap { ProvisioningProfileParser.parse(data: $0) }
        let profile = profileContent?.summary

        let certificates = (profileContent?.certificateDERs ?? [])
            .enumerated()
            .compactMap { CertificateParser.summary(der: $0.element, index: $0.offset) }

        let frameworks = Self.frameworks(in: archive.entries, appPath: appPath)
        let hasAssetsCar = archive.entry(path: "\(appPath)/Assets.car") != nil
        let iconName = (info["CFBundleIconName"] as? String)
            ?? (((info["CFBundleIcons"] as? [String: Any])?["CFBundlePrimaryIcon"] as? [String: Any])?["CFBundleIconName"] as? String)

        let checks = buildChecks(
            archive: archive,
            bundleIdentifier: bundleIdentifier,
            version: version,
            buildNumber: buildNumber,
            minimumOS: minimumOS,
            machO: machO,
            profile: profile,
            certificates: certificates,
            systemVersion: systemVersion,
            now: now
        )

        let digest = SHA256.hash(data: data)
        let sha256 = digest.map { String(format: "%02x", $0) }.joined()

        return IPAAnalysis(
            id: UUID(),
            fileName: fileName,
            fileSize: Int64(data.count),
            sha256: sha256,
            analyzedAt: now,
            storedFileName: storedFileName,
            bundleIdentifier: bundleIdentifier,
            version: version,
            buildNumber: buildNumber,
            minimumOS: minimumOS,
            executableName: executableName,
            architectures: machO.architectures,
            isEncrypted: machO.isEncrypted,
            hasCodeSignature: machO.hasCodeSignature,
            dylibs: machO.dylibs,
            frameworks: frameworks,
            profile: profile,
            certificates: certificates,
            checks: checks,
            hasAssetsCar: hasAssetsCar,
            iconName: iconName
        )
    }

    // MARK: - Archive layout

    private static func appDirectory(in entries: [ZipArchive.Entry]) -> String? {
        for entry in entries {
            let components = entry.path.split(separator: "/")
            guard components.count >= 2,
                  components[0] == "Payload",
                  components[1].hasSuffix(".app") else { continue }
            return "Payload/\(components[1])"
        }
        return nil
    }

    private static func frameworks(in entries: [ZipArchive.Entry], appPath: String) -> [String] {
        let prefix = "\(appPath)/Frameworks/"
        var names = Set<String>()

        for entry in entries where entry.path.hasPrefix(prefix) {
            let remainder = String(entry.path.dropFirst(prefix.count))
            let components = remainder.split(separator: "/")
            guard let first = components.first, first.hasSuffix(".framework") else { continue }
            names.insert(String(first))
        }
        return names.sorted()
    }

    // MARK: - Checks

    private func buildChecks(
        archive: ZipArchive,
        bundleIdentifier: String?,
        version: String?,
        buildNumber: String?,
        minimumOS: String?,
        machO: MachOInfo,
        profile: ProvisioningProfileSummary?,
        certificates: [CertificateSummary],
        systemVersion: String?,
        now: Date
    ) -> [DiagnosticCheck] {
        var checks: [DiagnosticCheck] = []

        checks.append(DiagnosticCheck(
            id: "container",
            title: t("IPA 容器完整性", "IPA container"),
            status: .passed,
            finding: LocalizedText(
                zhHans: "ZIP 结构可解析，共 \(archive.entries.count) 个条目；已读取文件的 CRC 校验通过。",
                en: "The ZIP structure parsed with \(archive.entries.count) entries; every file read passed its CRC check."
            ),
            missing: nil,
            reason: nil,
            solution: nil,
            risk: .low
        ))

        checks.append(infoPlistCheck(bundleIdentifier: bundleIdentifier, version: version, buildNumber: buildNumber, minimumOS: minimumOS))
        checks.append(signatureCheck(machO: machO))
        checks.append(profilePresenceCheck(profile: profile))
        checks.append(profileExpiryCheck(profile: profile, now: now))
        checks.append(bundleMatchCheck(bundleIdentifier: bundleIdentifier, profile: profile))
        checks.append(teamCheck(profile: profile))
        checks.append(certificateCheck(certificates: certificates, now: now))
        checks.append(entitlementsCheck(profile: profile))
        checks.append(encryptionCheck(machO: machO))
        checks.append(dylibCheck(machO: machO))
        checks.append(deviceCheck(minimumOS: minimumOS, systemVersion: systemVersion))

        return checks
    }

    private func infoPlistCheck(
        bundleIdentifier: String?,
        version: String?,
        buildNumber: String?,
        minimumOS: String?
    ) -> DiagnosticCheck {
        guard let bundleIdentifier else {
            return DiagnosticCheck(
                id: "info-plist",
                title: t("Info.plist", "Info.plist"),
                status: .failed,
                finding: t("无法读取 CFBundleIdentifier。", "CFBundleIdentifier could not be read."),
                missing: t("Info.plist 中的 Bundle ID", "Bundle identifier in Info.plist"),
                reason: t("文件缺失或不是有效的属性列表。", "The file is missing or not a valid property list."),
                solution: t("确认 IPA 来自完整客户端安装包。", "Make sure the IPA comes from a complete client build."),
                risk: .medium
            )
        }

        let versionText = [version, buildNumber.map { "(\($0))" }]
            .compactMap { $0 }
            .joined(separator: " ")

        return DiagnosticCheck(
            id: "info-plist",
            title: t("Info.plist", "Info.plist"),
            status: .passed,
            finding: LocalizedText(
                zhHans: "Bundle ID：\(bundleIdentifier)，版本：\(versionText.isEmpty ? "未知" : versionText)，最低系统：\(minimumOS ?? "未声明")。",
                en: "Bundle ID: \(bundleIdentifier), version: \(versionText.isEmpty ? "unknown" : versionText), minimum OS: \(minimumOS ?? "not declared")."
            ),
            missing: nil,
            reason: nil,
            solution: nil,
            risk: .low
        )
    }

    private func signatureCheck(machO: MachOInfo) -> DiagnosticCheck {
        if machO.hasCodeSignature {
            return DiagnosticCheck(
                id: "signature",
                title: t("代码签名", "Code signature"),
                status: .passed,
                finding: LocalizedText(
                    zhHans: "主可执行文件包含 LC_CODE_SIGNATURE 加载命令，架构：\(machO.architectures.joined(separator: "、"))。",
                    en: "The main executable carries an LC_CODE_SIGNATURE load command; architectures: \(machO.architectures.joined(separator: ", "))."
                ),
                missing: nil,
                reason: nil,
                solution: nil,
                risk: .low
            )
        }

        return DiagnosticCheck(
            id: "signature",
            title: t("代码签名", "Code signature"),
            status: .failed,
            finding: t("主可执行文件没有代码签名加载命令。", "The main executable has no code signature load command."),
            missing: t("LC_CODE_SIGNATURE", "LC_CODE_SIGNATURE"),
            reason: t("IPA 可能被去签名，或本来就是未签名构建，iOS 会拒绝安装。", "The IPA may have been stripped of its signature or built unsigned; iOS will refuse to install it."),
            solution: t("使用自己的证书与描述文件重新签名后再安装。", "Re-sign it with your own certificate and profile before installing."),
            risk: .high
        )
    }

    private func profilePresenceCheck(profile: ProvisioningProfileSummary?) -> DiagnosticCheck {
        if let profile {
            return DiagnosticCheck(
                id: "profile",
                title: t("描述文件", "Provisioning profile"),
                status: .passed,
                finding: LocalizedText(
                    zhHans: "找到 embedded.mobileprovision：\(profile.name ?? "未命名")。",
                    en: "Found embedded.mobileprovision: \(profile.name ?? "unnamed")."
                ),
                missing: nil,
                reason: nil,
                solution: nil,
                risk: .low
            )
        }

        return DiagnosticCheck(
            id: "profile",
            title: t("描述文件", "Provisioning profile"),
            status: .failed,
            finding: t("包内没有 embedded.mobileprovision。", "The bundle has no embedded.mobileprovision."),
            missing: t("embedded.mobileprovision", "embedded.mobileprovision"),
            reason: t("未签名包或已剥离签名的包通常不含描述文件。", "Unsigned or stripped bundles usually have no profile."),
            solution: t("使用自己的 Apple 账号重新签名，签名工具会写入描述文件。", "Re-sign with your own Apple account; the signing tool writes the profile."),
            risk: .high
        )
    }

    private func profileExpiryCheck(profile: ProvisioningProfileSummary?, now: Date) -> DiagnosticCheck {
        guard let expiration = profile?.expirationDate else {
            return DiagnosticCheck(
                id: "profile-expiry",
                title: t("描述文件有效期", "Profile validity"),
                status: .warning,
                finding: t("无法读取描述文件有效期。", "The profile expiration date could not be read."),
                missing: t("ExpirationDate", "ExpirationDate"),
                reason: t("描述文件缺失或字段不完整。", "The profile is missing or incomplete."),
                solution: t("重新生成描述文件后重签。", "Generate a fresh profile and sign again."),
                risk: .high
            )
        }

        let formatted = expiration.formatted(date: .abbreviated, time: .omitted)
        if expiration < now {
            return DiagnosticCheck(
                id: "profile-expiry",
                title: t("描述文件有效期", "Profile validity"),
                status: .failed,
                finding: LocalizedText(
                    zhHans: "描述文件已于 \(formatted) 过期。",
                    en: "The profile expired on \(formatted)."
                ),
                missing: t("有效期内的描述文件", "A valid profile"),
                reason: t("过期描述文件不允许安装或启动。", "An expired profile blocks installation and launch."),
                solution: t("重新生成描述文件并重新签名。", "Generate a new profile and re-sign."),
                risk: .high
            )
        }

        let days = Calendar.current.dateComponents([.day], from: now, to: expiration).day ?? 0
        return DiagnosticCheck(
            id: "profile-expiry",
            title: t("描述文件有效期", "Profile validity"),
            status: days < 30 ? .warning : .passed,
            finding: LocalizedText(
                zhHans: "有效期至 \(formatted)，剩余约 \(days) 天。",
                en: "Valid until \(formatted), about \(days) days left."
            ),
            missing: nil,
            reason: days < 30 ? t("即将过期，安装后很快需要重签。", "It expires soon, so a re-sign will be needed shortly.") : nil,
            solution: days < 30 ? t("提前准备新的描述文件。", "Prepare a fresh profile in advance.") : nil,
            risk: days < 30 ? .medium : .low
        )
    }

    private func bundleMatchCheck(bundleIdentifier: String?, profile: ProvisioningProfileSummary?) -> DiagnosticCheck {
        guard let bundleIdentifier, let applicationIdentifier = profile?.applicationIdentifier else {
            return DiagnosticCheck(
                id: "bundle-match",
                title: t("Bundle ID 与描述文件匹配", "Bundle ID vs profile"),
                status: .warning,
                finding: t("缺少 Bundle ID 或描述文件中的 application-identifier，无法比对。", "Bundle ID or the profile's application-identifier is missing, so they cannot be compared."),
                missing: t("application-identifier 或 Bundle ID", "application-identifier or bundle identifier"),
                reason: t("描述文件缺失或字段不完整。", "The profile is missing or incomplete."),
                solution: t("确认描述文件与目标 Bundle ID 对应。", "Make sure the profile matches the target bundle identifier."),
                risk: .high
            )
        }

        let matches = applicationIdentifier == bundleIdentifier || applicationIdentifier.hasSuffix(".\(bundleIdentifier)")
        if matches {
            return DiagnosticCheck(
                id: "bundle-match",
                title: t("Bundle ID 与描述文件匹配", "Bundle ID vs profile"),
                status: .passed,
                finding: LocalizedText(
                    zhHans: "描述文件的 \(applicationIdentifier) 覆盖当前 Bundle ID。",
                    en: "The profile's \(applicationIdentifier) covers this bundle identifier."
                ),
                missing: nil,
                reason: nil,
                solution: nil,
                risk: .low
            )
        }

        return DiagnosticCheck(
            id: "bundle-match",
            title: t("Bundle ID 与描述文件匹配", "Bundle ID vs profile"),
            status: .failed,
            finding: LocalizedText(
                zhHans: "描述文件授权的是 \(applicationIdentifier)，与 \(bundleIdentifier) 不一致。",
                en: "The profile authorises \(applicationIdentifier), which does not match \(bundleIdentifier)."
            ),
            missing: t("与 Bundle ID 对应的描述文件", "A profile for this bundle identifier"),
            reason: t("重签时描述文件与包内容不对应，安装会失败。", "The profile does not belong to this bundle, so installation fails."),
            solution: t("为目标 Bundle ID 重新生成描述文件。", "Create a profile for the target bundle identifier."),
            risk: .high
        )
    }

    private func teamCheck(profile: ProvisioningProfileSummary?) -> DiagnosticCheck {
        if let team = profile?.teamIdentifier {
            return DiagnosticCheck(
                id: "team",
                title: t("Team ID", "Team ID"),
                status: .passed,
                finding: LocalizedText(zhHans: "Team ID：\(team)。", en: "Team ID: \(team)."),
                missing: nil,
                reason: nil,
                solution: nil,
                risk: .low
            )
        }

        return DiagnosticCheck(
            id: "team",
            title: t("Team ID", "Team ID"),
            status: .warning,
            finding: t("描述文件中没有 TeamIdentifier。", "The profile has no TeamIdentifier."),
            missing: t("TeamIdentifier", "TeamIdentifier"),
            reason: t("企业或特殊描述文件可能省略该字段。", "Some enterprise or special profiles omit it."),
            solution: t("与证书颁发者核对团队信息。", "Check the team with the certificate issuer."),
            risk: .medium
        )
    }

    private func certificateCheck(certificates: [CertificateSummary], now: Date) -> DiagnosticCheck {
        guard !certificates.isEmpty else {
            return DiagnosticCheck(
                id: "certificates",
                title: t("证书", "Certificates"),
                status: .warning,
                finding: t("描述文件未携带任何开发者证书。", "The profile carries no developer certificates."),
                missing: t("DeveloperCertificates", "DeveloperCertificates"),
                reason: t("描述文件不完整，可能无法验证签名证书。", "The profile is incomplete, so the signing certificate cannot be checked."),
                solution: t("重新生成描述文件，确保选择了证书。", "Regenerate the profile with a certificate selected."),
                risk: .high
            )
        }

        let expired = certificates.filter { certificate in
            guard let notAfter = certificate.notAfter else { return false }
            return notAfter < now
        }

        let summary = certificates
            .map { "\($0.subject)（\($0.notAfter?.formatted(date: .abbreviated, time: .omitted) ?? "无到期日")）" }
            .joined(separator: "；")

        if !expired.isEmpty {
            return DiagnosticCheck(
                id: "certificates",
                title: t("证书", "Certificates"),
                status: .failed,
                finding: LocalizedText(zhHans: "共 \(certificates.count) 张证书，其中 \(expired.count) 张已过期：\(summary)。", en: "\(certificates.count) certificate(s), \(expired.count) expired: \(summary)."),
                missing: t("有效期内的签名证书", "A valid signing certificate"),
                reason: t("过期证书无法用于新的签名。", "Expired certificates cannot be used for new signatures."),
                solution: t("在开发者账号中重新生成证书与描述文件。", "Create a new certificate and profile in the developer account."),
                risk: .high
            )
        }

        return DiagnosticCheck(
            id: "certificates",
            title: t("证书", "Certificates"),
            status: .passed,
            finding: LocalizedText(zhHans: "共 \(certificates.count) 张证书且均在有效期内：\(summary)。", en: "\(certificates.count) certificate(s), all valid: \(summary)."),
            missing: nil,
            reason: nil,
            solution: nil,
            risk: .medium
        )
    }

    private func entitlementsCheck(profile: ProvisioningProfileSummary?) -> DiagnosticCheck {
        guard let profile else {
            return DiagnosticCheck(
                id: "entitlements",
                title: t("权限与 App Groups", "Entitlements & App Groups"),
                status: .warning,
                finding: t("没有描述文件，无法读取权限。", "No profile, so entitlements cannot be read."),
                missing: t("Entitlements", "Entitlements"),
                reason: t("权限信息只存在于描述文件中。", "Entitlement data only exists in the profile."),
                solution: t("重新签名后再分析。", "Sign the IPA and analyse it again."),
                risk: .medium
            )
        }

        var parts: [String] = []
        parts.append(profile.getTaskAllow ? "get-task-allow = true" : "get-task-allow = false")
        if !profile.appGroups.isEmpty { parts.append("App Groups: \(profile.appGroups.joined(separator: "、"))") }
        if !profile.keychainGroups.isEmpty { parts.append("Keychain: \(profile.keychainGroups.joined(separator: "、"))") }

        return DiagnosticCheck(
            id: "entitlements",
            title: t("权限与 App Groups", "Entitlements & App Groups"),
            status: .info,
            finding: LocalizedText(
                zhHans: "描述文件声明：\(parts.joined(separator: "；"))。",
                en: "The profile declares: \(parts.joined(separator: "; "))."
            ),
            missing: nil,
            reason: t("这是描述文件声明的权限，不等于签名中的实际授权。", "This is what the profile declares, not the signed entitlements themselves."),
            solution: nil,
            risk: profile.getTaskAllow ? .medium : .low
        )
    }

    private func encryptionCheck(machO: MachOInfo) -> DiagnosticCheck {
        if machO.isEncrypted {
            return DiagnosticCheck(
                id: "encryption",
                title: t("二进制加密", "Binary encryption"),
                status: .warning,
                finding: t("可执行文件已加密（App Store 加密二进制）。", "The executable is encrypted (App Store cryptid)."),
                missing: nil,
                reason: t("加密段的真实指令无法静态分析，只能看到外壳信息。", "Encrypted code cannot be analysed statically; only the outer structure is visible."),
                solution: t("分析解密后的 IPA 才能看到真实代码。", "Analyse a decrypted IPA to see the real code."),
                risk: .medium
            )
        }

        return DiagnosticCheck(
            id: "encryption",
            title: t("二进制加密", "Binary encryption"),
            status: .passed,
            finding: t("未检测到加密段。", "No encrypted segment detected."),
            missing: nil,
            reason: nil,
            solution: nil,
            risk: .low
        )
    }

    private func dylibCheck(machO: MachOInfo) -> DiagnosticCheck {
        guard !machO.dylibs.isEmpty else {
            return DiagnosticCheck(
                id: "dylibs",
                title: t("动态库依赖", "Dynamic libraries"),
                status: .info,
                finding: t("没有解析到动态库加载命令（可能不是标准 Mach-O）。", "No dylib load commands were found (possibly not a standard Mach-O)."),
                missing: nil,
                reason: nil,
                solution: nil,
                risk: .low
            )
        }

        let keywords = ["substrate", "cydia", "tweak", "frida", "libhooker", "ellekit"]
        let suspicious = machO.dylibs.filter { path in
            let lower = path.lowercased()
            return keywords.contains { lower.contains($0) }
        }

        let list = machO.dylibs.prefix(8).joined(separator: "、")

        if !suspicious.isEmpty {
            return DiagnosticCheck(
                id: "dylibs",
                title: t("动态库依赖", "Dynamic libraries"),
                status: .warning,
                finding: LocalizedText(
                    zhHans: "发现 \(suspicious.count) 个可疑动态库：\(suspicious.joined(separator: "、"))。",
                    en: "\(suspicious.count) suspicious libraries: \(suspicious.joined(separator: ", "))."
                ),
                missing: nil,
                reason: t("这些名称常见于注入或插件场景，可能修改客户端行为。", "These names commonly appear in injection or plugin scenarios and can change client behaviour."),
                solution: t("确认来源与用途，非必要不要安装。", "Confirm the source and purpose; do not install unless necessary."),
                risk: .high
            )
        }

        return DiagnosticCheck(
            id: "dylibs",
            title: t("动态库依赖", "Dynamic libraries"),
            status: .info,
            finding: LocalizedText(
                zhHans: "共 \(machO.dylibs.count) 个动态库，例如：\(list)。",
                en: "\(machO.dylibs.count) libraries, e.g. \(list)."
            ),
            missing: nil,
            reason: nil,
            solution: nil,
            risk: .medium
        )
    }

    private func deviceCheck(minimumOS: String?, systemVersion: String?) -> DiagnosticCheck {
        guard let minimumOS, let systemVersion,
              let required = SemanticVersion(minimumOS),
              let current = SemanticVersion(systemVersion) else {
            return DiagnosticCheck(
                id: "device",
                title: t("系统版本兼容", "System compatibility"),
                status: .info,
                finding: t("无法比较最低系统版本与当前设备版本。", "The minimum OS and the device version cannot be compared."),
                missing: nil,
                reason: nil,
                solution: nil,
                risk: .low
            )
        }

        if current < required {
            return DiagnosticCheck(
                id: "device",
                title: t("系统版本兼容", "System compatibility"),
                status: .warning,
                finding: LocalizedText(
                    zhHans: "该包要求 iOS \(required)，当前设备为 \(current)。",
                    en: "This build requires iOS \(required); this device runs \(current)."
                ),
                missing: t("更高的系统版本", "A newer system version"),
                reason: t("系统过低会直接拒绝安装。", "An older system refuses the install."),
                solution: t("升级系统或使用支持当前系统的包。", "Update iOS or use a build that supports this system."),
                risk: .medium
            )
        }

        return DiagnosticCheck(
            id: "device",
            title: t("系统版本兼容", "System compatibility"),
            status: .passed,
            finding: LocalizedText(
                zhHans: "要求 iOS \(required) 或更高，当前 \(current)。",
                en: "Requires iOS \(required) or later; this device runs \(current)."
            ),
            missing: nil,
            reason: nil,
            solution: nil,
            risk: .low
        )
    }

    private func t(_ zh: String, _ en: String) -> LocalizedText {
        LocalizedText(zhHans: zh, en: en)
    }
}
