import Foundation

/// One detection engine shared by every theme. Items are generated from the
/// theme's real requirements and the user's imported data; nothing is faked.
struct ThemeDetectionEngine {
    func detect(
        scheme: BeautyScheme,
        analysis: IPAAnalysis?,
        certificates: [CertificateRecord],
        plugins: [PluginManifest],
        existingAssetIDs: Set<UUID>,
        currentIOS: String,
        language: AppLanguage,
        signingPath: ThemeSigningPath = .aiSi
    ) -> DetectionReport {
        let rule = AdaptationRuleCatalog.rule(for: scheme)
        let referencedAssets = [scheme.backgroundAssetID, scheme.iconAssetID, scheme.leftBubbleImageID, scheme.rightBubbleImageID]
            .compactMap { $0 }
        let missingAssets = referencedAssets.filter { !existingAssetIDs.contains($0) }
        var items: [DetectionItem] = []

        // 1. Target IPA
        if let analysis {
            items.append(item(
                "target-ipa", t("目标 IPA", "Target IPA", language), .satisfied,
                result: "\(analysis.fileName) · \(analysis.version ?? "—")",
                reason: t("已找到与目标 App 匹配的分析记录。", "A matching analysis exists for the target app.", language),
                requirement: t("目标 IPA 文件", "Target IPA file", language),
                solution: nil,
                language: language
            ))
        } else {
            items.append(item(
                "target-ipa", t("目标 IPA", "Target IPA", language), .needsConfig,
                result: t("未导入", "Not imported", language),
                reason: t("还没有与目标 App 匹配的 IPA 分析记录。", "No IPA analysis matches the target app yet.", language),
                requirement: t("导入目标 App 的 IPA", "Import the target app's IPA", language),
                solution: t("在美化页导入 IPA，本应用会自动分析并复用。", "Import the IPA in Beauty; this app analyses and reuses it automatically.", language),
                language: language
            ))
        }

        // 2. IPA integrity
        if let analysis {
            if analysis.status == .failed {
                let finding = analysis.checks.first { $0.status == .failed }?.finding.value(for: language)
                    ?? t("结构检查未通过", "Structure check failed", language)
                items.append(item(
                    "ipa-integrity", t("IPA 完整性", "IPA integrity", language), .failed,
                    result: finding,
                    reason: t("IPA 结构或关键信息无法通过检查。", "The IPA structure or key metadata failed validation.", language),
                    requirement: t("完整可解析的 IPA", "A complete, readable IPA", language),
                    solution: t("更换文件或重新导入；查看 IPA 分析详情。", "Replace the file or import it again; open the analysis details.", language),
                    language: language
                ))
            } else {
                items.append(item(
                    "ipa-integrity", t("IPA 完整性", "IPA integrity", language), .satisfied,
                    result: t("ZIP、Info.plist 与可执行文件可解析", "ZIP, Info.plist and executable are readable", language),
                    reason: t("只读解析已通过。", "Read-only parsing passed.", language),
                    requirement: t("完整可解析的 IPA", "A complete, readable IPA", language),
                    solution: nil,
                    language: language
                ))
            }
        }

        // 3. Bundle ID
        if let analysis {
            let bundle = analysis.bundleIdentifier ?? ""
            let matches: Bool
            if scheme.channel == .custom {
                matches = !bundle.isEmpty
            } else {
                matches = scheme.channel.bundlePrefixes.contains { bundle.lowercased().hasPrefix($0.lowercased()) }
            }
            items.append(item(
                "bundle-id", t("Bundle ID 匹配", "Bundle ID match", language),
                matches ? .satisfied : .unsatisfied,
                result: bundle.isEmpty ? t("无法读取", "Unreadable", language) : bundle,
                reason: matches
                    ? t("与目标 App 的 Bundle ID 前缀一致。", "The bundle identifier matches the target app prefix.", language)
                    : t("这个 IPA 不属于当前目标 App，应用主题会改错客户端。", "This IPA does not belong to the selected target app.", language),
                requirement: t("目标 App 对应的 Bundle ID", "The target app's bundle identifier", language),
                solution: matches ? nil : t("切换到正确的目标 App 或重新导入对应 IPA。", "Switch to the correct target app or import the matching IPA.", language),
                language: language
            ))
        }

        // 4. App version
        if rule.operation == .imageResourceReplacement {
            items.append(item(
                "app-version", t("App 版本适配", "App version fit", language), .satisfied,
                result: t("图片替换不依赖版本", "Version-independent image replacement", language),
                reason: t("替换的是图片文件，不需要客户端内部符号或版本规则；仍建议使用目标版本测试。",
                          "The operation replaces image files and needs no client symbols or version rules; testing on the target version is still recommended.", language),
                requirement: t("适配规则 \(rule.ruleVersion)", "Adaptation rule \(rule.ruleVersion)", language),
                solution: nil,
                language: language
            ))
        } else {
            items.append(item(
                "app-version", t("App 版本适配", "App version fit", language), .researching,
                result: t("没有已验证的版本规则", "No verified version rule", language),
                reason: t("客户端界面修改依赖未经验证的插件与版本规则。", "Client UI theming depends on unverified plugins and version rules.", language),
                requirement: t("已验证的适配规则", "A verified adaptation rule", language),
                solution: t("查看规则说明或使用图片替换方案。", "Review the rule notes or use image-only replacement.", language),
                language: language
            ))
        }

        // 5. iOS version
        if let analysis, let minimum = analysis.minimumOS {
            let fits = compareVersion(currentIOS, minimum)
            items.append(item(
                "ios-version", t("iOS 系统版本", "iOS version", language),
                fits ? .satisfied : .unsatisfied,
                result: "\(currentIOS) / \(t("要求", "requires", language)) \(minimum)+",
                reason: fits
                    ? t("当前系统满足 IPA 的最低系统要求。", "The current system meets the IPA minimum.", language)
                    : t("当前系统低于该 IPA 要求的最低版本。", "The current system is below the IPA minimum.", language),
                requirement: t("iOS \(minimum) 或更高", "iOS \(minimum) or later", language),
                solution: fits ? nil : t("升级系统或使用支持当前系统的 IPA。", "Update iOS or use an IPA that supports this system.", language),
                language: language
            ))
        }

        // 6. Signature state
        if let analysis {
            items.append(item(
                "signature", t("IPA 签名状态", "IPA signature", language),
                analysis.hasCodeSignature ? .satisfied : .needsConfig,
                result: analysis.hasCodeSignature ? t("已签名", "Signed", language) : t("未签名", "Unsigned", language),
                reason: analysis.hasCodeSignature
                    ? t("检测到 LC_CODE_SIGNATURE；本应用只做结构检查，不验证 Apple 信任链。",
                        "LC_CODE_SIGNATURE is present; this app only checks structure, not Apple's trust chain.", language)
                    : t("包内没有可用的代码签名，处理或安装前需要重签。", "The bundle has no usable code signature and must be re-signed before install.", language),
                requirement: t("可安装或可重签的 IPA", "Installable or re-signable IPA", language),
                solution: analysis.hasCodeSignature ? nil : t("处理后在爱思助手中用你的 Apple ID 重新签名。", "After processing, re-sign in 爱思 with your Apple ID.", language),
                language: language
            ))
        }

        // 7. Certificate
        let certificateRecords = certificates.filter { $0.kind == .certificate }
        if certificateRecords.isEmpty {
            items.append(item(
                "certificate", t("签名证书", "Signing certificate", language), .needsConfig,
                result: t("未导入", "Not imported", language),
                reason: t("没有可用于重签的证书文件。", "No certificate file is available for re-signing.", language),
                requirement: t("有效的 .cer 证书（私钥不进入本应用）", "A valid .cer certificate (private keys never enter this app)", language),
                solution: t("在“我的 → 证书与描述文件”导入证书；爱思签名会自动使用你的 Apple ID。",
                           "Import a certificate in Me → Certificates; 爱思 signing uses your Apple ID automatically.", language),
                language: language
            ))
        } else if certificateRecords.contains(where: { !$0.isExpired }) {
            items.append(item(
                "certificate", t("签名证书", "Signing certificate", language), .satisfied,
                result: t("\(certificateRecords.count) 个证书，至少一个有效", "\(certificateRecords.count) certificate(s), at least one valid", language),
                reason: t("只检查有效期与主体，不验证 Apple 信任链。", "Only validity and subject are checked; Apple's trust chain is not verified.", language),
                requirement: t("有效证书", "A valid certificate", language),
                solution: nil,
                language: language
            ))
        } else {
            items.append(item(
                "certificate", t("签名证书", "Signing certificate", language), .unsatisfied,
                result: t("证书已过期", "Certificate expired", language),
                reason: t("导入的证书都不在有效期内。", "All imported certificates are expired.", language),
                requirement: t("有效期内的证书", "A certificate within its validity period", language),
                solution: t("重新申请或导入有效证书。", "Request or import a valid certificate.", language),
                language: language
            ))
        }

        // 8. Profile + Team ID
        let profileRecords = certificates.filter { $0.kind == .profile }
        if profileRecords.isEmpty {
            items.append(item(
                "profile", t("描述文件", "Provisioning profile", language), .needsConfig,
                result: t("未导入", "Not imported", language),
                reason: t("没有可用于匹配 Bundle ID 的描述文件。", "No profile is available to match the bundle identifier.", language),
                requirement: t("包含目标 Bundle ID 的有效描述文件", "A valid profile containing the target bundle ID", language),
                solution: t("在“我的 → 证书与描述文件”导入 .mobileprovision。", "Import a .mobileprovision in Me → Certificates.", language),
                language: language
            ))
        } else if let profile = profileRecords.first(where: { !$0.isExpired }) {
            let appID = profile.teamID != nil ? profile.subject : ""
            _ = appID
            items.append(item(
                "profile", t("描述文件", "Provisioning profile", language), .satisfied,
                result: profile.fileName,
                reason: t("描述文件未过期；请确认其 App ID 覆盖目标 Bundle ID。", "The profile is unexpired; confirm its App ID covers the target bundle.", language),
                requirement: t("覆盖目标 Bundle ID 的描述文件", "A profile covering the target bundle ID", language),
                solution: nil,
                language: language
            ))

            let targetTeam = analysis?.profile?.teamIdentifier
            let signingTeam = profile.teamID
            if let targetTeam, let signingTeam {
                items.append(item(
                    "team-id", t("Team ID 匹配", "Team ID match", language),
                    targetTeam == signingTeam ? .satisfied : .unsatisfied,
                    result: "\(targetTeam) / \(signingTeam)",
                    reason: targetTeam == signingTeam
                        ? t("目标 IPA 与签名描述文件的 Team 一致。", "The target IPA and signing profile share a Team.", language)
                        : t("Team 不一致，签名后可能无法覆盖安装或继承授权。", "Teams differ; the signed app may not overwrite or inherit permissions.", language),
                    requirement: t("相同 Team 的证书与描述文件", "Certificate and profile from the same Team", language),
                    solution: targetTeam == signingTeam ? nil : t("使用同一 Team 的证书和描述文件。", "Use a certificate and profile from the same Team.", language),
                    language: language
                ))
            }
        } else {
            items.append(item(
                "profile", t("描述文件", "Provisioning profile", language), .unsatisfied,
                result: t("已过期", "Expired", language),
                reason: t("导入的描述文件都超过了有效期。", "All imported profiles are expired.", language),
                requirement: t("有效期内的描述文件", "An unexpired profile", language),
                solution: t("重新生成或导入描述文件。", "Regenerate or import a profile.", language),
                language: language
            ))
        }

        // 9. Entitlements / App Groups (only when the rule needs them)
        if !rule.requiredEntitlements.isEmpty || !rule.requiredAppGroups.isEmpty {
            let targetGroups = Set(analysis?.profile?.appGroups ?? [])
            let signingGroups = Set(certificates.filter { $0.kind == .profile }.map { _ in "" })
            _ = signingGroups
            let missingGroups = rule.requiredAppGroups.filter { !targetGroups.contains($0) }
            let groupsOK = missingGroups.isEmpty
            items.append(item(
                "entitlements", t("Entitlements / App Groups", "Entitlements / App Groups", language),
                groupsOK ? .satisfied : .unsatisfied,
                result: groupsOK ? t("目标 IPA 具备所需授权", "Target IPA has the required grants", language)
                                 : t("缺少：\(missingGroups.joined(separator: ", "))", "Missing: \(missingGroups.joined(separator: ", "))", language),
                reason: t("App Groups 必须由目标 App 本身和合法描述文件同时具备；导入证书不会自动获得。",
                          "App Groups must exist in the target app and a legitimate profile; importing a certificate never grants them.", language),
                requirement: rule.requiredAppGroups.joined(separator: ", "),
                solution: groupsOK ? nil : t("使用拥有该 App Group 的合法描述文件；否则此方案不可用。",
                                             "Use a legitimate profile that owns the group; otherwise this approach is unavailable.", language),
                language: language
            ))
        }

        // 10. Theme resources
        if rule.operation == .imageResourceReplacement {
            let assetsOK = !referencedAssets.isEmpty && missingAssets.isEmpty
            items.append(item(
                "theme-resources", t("主题图片资源", "Theme image assets", language),
                assetsOK ? .satisfied : .needsConfig,
                result: referencedAssets.isEmpty
                    ? t("没有图片资源", "No image assets", language)
                    : t("\(referencedAssets.count - missingAssets.count)/\(referencedAssets.count) 可用", "\(referencedAssets.count - missingAssets.count)/\(referencedAssets.count) available", language),
                reason: assetsOK
                    ? t("主题引用的图片都在素材库中。", "All referenced images exist in the asset library.", language)
                    : t("主题没有图片，或引用的图片已被删除。", "The theme has no images, or referenced images were deleted.", language),
                requirement: t("图标或壁纸图片", "An icon or wallpaper image", language),
                solution: assetsOK ? nil : t("在主题编辑器中添加图标或壁纸后再检测。", "Add an icon or wallpaper in the editor, then check again.", language),
                language: language
            ))
        } else {
            items.append(item(
                "theme-resources", t("主题图片资源", "Theme image assets", language), .notApplicable,
                result: t("该方案不使用图片", "This operation needs no images", language),
                reason: t("客户端界面修改不依赖图片资源。", "Client UI theming does not depend on image assets.", language),
                requirement: t("无", "None", language),
                solution: nil,
                language: language
            ))
        }

        // 10b. Icon mechanism (only relevant to image replacement)
        if rule.operation == .imageResourceReplacement, let analysis {
            if analysis.hasAssetsCar == true {
                items.append(item(
                    "icon-mechanism", t("图标资源", "Icon assets", language), .needsConfig,
                    result: t("由 Assets.car 管理", "Managed by Assets.car", language),
                    reason: t("该 IPA 包含 Assets.car，桌面图标主要通过编译后的资源目录渲染。替换 AppIcon*.png 文件不一定改变桌面图标。",
                              "This IPA contains Assets.car; the home-screen icon is mainly rendered from the compiled catalog. Replacing AppIcon*.png does not guarantee the icon changes.", language),
                    requirement: t("可替换的散装图片资源", "Replaceable loose images", language),
                    solution: t("可以替换其他散装图片；Assets.car 替换当前不支持。", "Other loose images can be replaced; Assets.car replacement is not supported yet.", language),
                    language: language
                ))
            } else {
                items.append(item(
                    "icon-mechanism", t("图标资源", "Icon assets", language), .satisfied,
                    result: t("未发现 Assets.car", "No Assets.car found", language),
                    reason: t("图片以散装文件存在，可按白名单替换并重新打包。", "Images are loose files and can be replaced under the whitelist.", language),
                    requirement: t("散装 PNG/JPEG", "Loose PNG/JPEG files", language),
                    solution: nil,
                    language: language
                ))
            }
        }

        // 11. Plugins (only when required)
        if rule.requiresPlugin, let capability = rule.pluginCapability {
            let matches = plugins.contains { $0.capabilities.contains(capability) }
            items.append(item(
                "plugin", t("插件依赖", "Plugin dependency", language),
                matches ? .satisfied : .needsConfig,
                result: matches ? t("已导入声明 \(capability) 的插件", "Plugin declaring \(capability) imported", language)
                                : t("缺少 \(capability)", "Missing \(capability)", language),
                reason: matches
                    ? t("插件清单声明了该能力，但本应用无法验证实现是否真的生效。",
                        "The manifest declares the capability, but this app cannot verify the implementation works.", language)
                    : t("没有插件声明该能力。", "No imported plugin declares this capability.", language),
                requirement: capability,
                solution: matches ? nil : t("导入声明该能力的合法插件，或改用图片替换方案。",
                                            "Import a legitimate plugin declaring the capability, or use image replacement.", language),
                language: language
            ))
        }

        // 12. Engine support
        switch rule.operation {
        case .imageResourceReplacement:
            items.append(item(
                "engine", t("处理引擎", "Processing engine", language), .satisfied,
                result: t("图片替换引擎可用", "Image replacement engine available", language),
                reason: t("本应用可以替换 PNG/JPEG 并重新打包。", "this app can replace PNG/JPEG files and repack the IPA.", language),
                requirement: t("受支持的白名单图片路径", "Whitelisted image paths", language),
                solution: nil,
                language: language
            ))
        case .clientUITheme:
            items.append(item(
                "engine", t("处理引擎", "Processing engine", language), .researching,
                result: t("没有已验证的客户端界面处理能力", "No verified client-UI engine", language),
                reason: t("iOS 沙盒与签名机制不允许普通 App 修改其他 App 的界面；插件方案也未经验证。",
                          "iOS sandboxing and signing do not allow a normal app to change another app's UI; plugin approaches are unverified.", language),
                requirement: t("已验证的实现方式", "A verified implementation", language),
                solution: t("保存/导出主题配置，等待受支持插件；当前只能预览。",
                            "Save/export the theme for a supported plugin; preview only for now.", language),
                language: language
            ))
        case .assetsCarReplacement:
            items.append(item(
                "engine", t("处理引擎", "Processing engine", language), .researching,
                result: t("Assets.car 编译未接入", "Assets.car compilation not integrated", language),
                reason: t("需要 asset catalog 编译工具，当前未实现。", "An asset-catalog compiler is required and not implemented yet.", language),
                requirement: t("actool 等价能力", "actool-equivalent capability", language),
                solution: t("暂不支持；请使用 loose PNG/JPEG 替换。", "Not supported yet; use loose PNG/JPEG replacement.", language),
                language: language
            ))
        case .dylibInjection:
            items.append(item(
                "engine", t("处理引擎", "Processing engine", language), .unsatisfied,
                result: t("不支持", "Unsupported", language),
                reason: t("本应用不注入动态库、不绕过签名或沙盒。", "this app does not inject dylibs or bypass signing/sandboxing.", language),
                requirement: t("无", "None", language),
                solution: nil,
                language: language
            ))
        }

        // 13. Re-sign / verify
        items.append(item(
            "resign", t("重新签名与验证", "Re-sign and verify", language), .needsConfig,
            result: t("必须使用爱思助手", "Must use 爱思", language),
            reason: t("本应用不持有私钥、不签名，也不伪造签名验证结果。", "this app holds no private key, does not sign and never fakes verification.", language),
            requirement: t("你的 Apple ID 与爱思签名环境", "Your Apple ID and 爱思 signing environment", language),
            solution: t("处理后在爱思工具箱的 IPA 签名中用你的 Apple ID 重签，再安装验证。",
                        "After processing, re-sign in 爱思's IPA signing tool with your Apple ID, then install to verify.", language),
            language: language
        ))

        if signingPath == .aiSi {
            items.removeAll { ["certificate", "profile", "team-id"].contains($0.id) }
            items.append(item(
                "signing-path", t("签名方式", "Signing method", language), .satisfied,
                result: t("由爱思签名处理", "Handled by 爱思 signing", language),
                reason: t("使用爱思签名时，不需要在本应用导入证书或描述文件；爱思会使用你保存的 Apple ID。",
                          "With 爱思 signing you do not need to import a certificate or profile; 爱思 uses your saved Apple ID.", language),
                requirement: t("爱思助手与 Apple ID", "爱思 and an Apple ID", language),
                solution: t("处理后按安装说明在爱思中重签并安装。", "After processing, re-sign and install in 爱思 following the install guide.", language),
                language: language
            ))
        }

        let blocking = items.contains { $0.status.isBlocking }
        let hasIPA = analysis != nil
        let hasUsableAssets = !referencedAssets.isEmpty && missingAssets.isEmpty
        let canProcess = rule.operation == .imageResourceReplacement && hasIPA && hasUsableAssets && !blocking

        let capability: String
        if canProcess {
            let iconNote = analysis?.hasAssetsCar == true
                ? t("桌面图标由 Assets.car 管理，替换 AppIcon 不保证生效。", "The home icon is managed by Assets.car, so replacing AppIcon is not guaranteed to take effect.", language)
                : ""
            capability = t("部分支持：只替换图片资源；颜色、气泡、字体不会应用；输出未签名，需爱思签名。",
                           "Partially supported: image resources only; colours, bubbles and fonts are not applied; the output is unsigned and needs 爱思.", language) + iconNote
        } else if rule.operation == .imageResourceReplacement {
            capability = t("暂不可处理：缺少 IPA 或主题图片，或存在红色/橙色检测项。",
                           "Cannot process yet: missing IPA or theme images, or a blocking check failed.", language)
        } else {
            capability = t("当前没有可用的处理能力；可以继续预览、编辑和导出主题。",
                           "No processing capability is available; you can still preview, edit and export the theme.", language)
        }

        let missing = items
            .filter { [.needsConfig, .unsatisfied, .researching, .failed].contains($0.status) }
            .map { "\($0.title)：\($0.result)" }

        let formatter = ISO8601DateFormatter()
        return DetectionReport(
            id: UUID(),
            createdAt: Date(),
            themeName: scheme.name,
            style: scheme.style,
            target: scheme.channel,
            ipaFileName: analysis?.fileName,
            ipaVersion: analysis?.version,
            bundleID: analysis?.bundleIdentifier,
            iosVersion: currentIOS,
            themeVersion: formatter.string(from: scheme.updatedAt),
            ruleID: rule.id,
            ruleVersion: rule.ruleVersion,
            operation: rule.operation,
            items: items,
            missing: missing,
            capability: capability,
            canProcess: canProcess,
            canSign: false
        )
    }

    func requirements(for scheme: BeautyScheme, language: AppLanguage, signingPath: ThemeSigningPath = .aiSi) -> [ThemeRequirement] {
        let rule = AdaptationRuleCatalog.rule(for: scheme)
        var result: [ThemeRequirement] = [
            ThemeRequirement(id: "ipa", title: t("目标 IPA 文件", "Target IPA file", language),
                             detail: t("与目标 App Bundle ID 匹配的 .ipa，本应用只读解析。", "An .ipa matching the target bundle ID; read-only analysis.", language), required: true),
            ThemeRequirement(id: "rule", title: t("适配规则 \(rule.ruleVersion)", "Adaptation rule \(rule.ruleVersion)", language),
                             detail: rule.name.value(for: language), required: true),
            ThemeRequirement(id: "cert", title: t("签名证书", "Signing certificate", language),
                             detail: t("有效 .cer；本应用不保存私钥。", "A valid .cer; this app never stores private keys.", language), required: true),
            ThemeRequirement(id: "profile", title: t("描述文件", "Provisioning profile", language),
                             detail: t("覆盖目标 Bundle ID 且在有效期内。", "Covers the target bundle ID and is unexpired.", language), required: true)
        ]

        if rule.operation == .imageResourceReplacement {
            result.append(ThemeRequirement(id: "images", title: t("主题图片资源", "Theme image assets", language),
                                           detail: t("至少一个图标或壁纸图片。", "At least one icon or wallpaper image.", language), required: true))
        }
        if rule.requiresPlugin, let capability = rule.pluginCapability {
            result.append(ThemeRequirement(id: "plugin", title: t("插件能力 \(capability)", "Plugin capability \(capability)", language),
                                           detail: t("由你自行提供并确认合法；本应用不加载插件。", "You supply it; this app never loads plugins.", language), required: true))
        }
        if !rule.requiredAppGroups.isEmpty {
            result.append(ThemeRequirement(id: "groups", title: "App Groups", detail: rule.requiredAppGroups.joined(separator: ", "), required: true))
        }
        result.append(ThemeRequirement(id: "engine", title: t("处理引擎", "Processing engine", language),
                                       detail: rule.operation.title(language), required: true))
        result.append(ThemeRequirement(id: "resign", title: t("重新签名", "Re-signing", language),
                                       detail: t("在爱思助手中使用你的 Apple ID 完成。", "Done in 爱思 with your Apple ID.", language), required: true))
        if signingPath == .aiSi {
            result.removeAll { $0.id == "cert" || $0.id == "profile" }
            result.append(ThemeRequirement(
                id: "aisi",
                title: t("爱思签名", "爱思 signing", language),
                detail: t("无需在本应用导入证书或描述文件；由爱思使用你的 Apple ID 完成。", "No certificate or profile import is needed; 爱思 uses your Apple ID.", language),
                required: true
            ))
        }
        return result
    }

    // MARK: - Helpers

    private func item(
        _ id: String,
        _ title: String,
        _ status: DetectionStatus,
        result: String,
        reason: String,
        requirement: String,
        solution: String?,
        alternative: String? = nil,
        language: AppLanguage
    ) -> DetectionItem {
        DetectionItem(
            id: id,
            title: title,
            status: status,
            result: result,
            reason: reason,
            requirement: requirement,
            solution: solution,
            alternative: alternative
        )
    }

    private func t(_ zh: String, _ en: String, _ language: AppLanguage) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private func compareVersion(_ lhs: String, _ rhs: String) -> Bool {
        func parts(_ value: String) -> [Int] {
            value.split(separator: ".").map { Int($0.prefix { $0.isNumber }) ?? 0 }
        }
        let a = parts(lhs)
        let b = parts(rhs)
        for index in 0..<max(a.count, b.count) {
            let left = index < a.count ? a[index] : 0
            let right = index < b.count ? b[index] : 0
            if left != right { return left > right }
        }
        return true
    }
}
