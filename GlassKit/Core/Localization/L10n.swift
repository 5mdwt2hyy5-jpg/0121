import Foundation

/// Every user facing label in 本应用. Keeping the keys in an enum means a
/// missing translation is a compile error instead of a raw key in the UI, and
/// the unit tests verify that both tables are complete.
enum L10nKey: String, CaseIterable {
    // App & tabs
    case appName
    case tabHome, tabBeauty, tabSigning, tabPlugins, tabProfile, tabResources, tabFiles, tabDiscover

    // Common
    case commonCancel, commonSave, commonDelete, commonEdit, commonDone, commonClose
    case commonAdd, commonConfirm, commonUnknown, commonNotAvailable, commonNotDetected
    case commonNone, commonYes, commonNo, commonViewAll, commonLearnMore, commonRequired
    case commonOptional, commonError, commonRefresh, commonCopied

    // Stages
    case stageTwo, stageThree, stageFour, stageFive, stageSix

    // Home
    case homeTitle, homeSubtitle
    case homeDeviceSection, homeDeviceModel, homeDeviceIdentifier, homeDeviceSystem
    case homeDeviceEnvironment, homeDeviceSimulator, homeDevicePhysical
    case homeSocialSection, homeSocialInstalled, homeSocialMissing
    case homeSocialVersionUnavailable, homeSocialNote
    case homeStatusSection, homeStatusPlugins, homeStatusSchemes, homeStatusSigning
    case homeStatusCompatibility, homeStatusPluginsValue, homeStatusSchemesValue
    case homeRecordsSection, homeRecordsEmptyTitle, homeRecordsEmptyMessage
    case homeRiskSection, homeRiskFootnote
    case homeQuickSection, homeQuickBeauty, homeQuickPlugins, homeQuickSigning

    // Beauty
    case beautyTitle, beautySubtitle
    case beautyMySchemes, beautyNewScheme, beautySchemesEmptyTitle, beautySchemesEmptyMessage
    case beautyPreviewBadge, beautyPreviewCaption
    case beautyEditorTitleNew, beautyEditorTitleEdit, beautyEditorName
    case beautyEditorNamePlaceholder, beautyEditorFont, beautyEditorAccent
    case beautyEditorBackground, beautyEditorRadius, beautyEditorReset
    case beautyFontSystem, beautyFontRounded, beautyFontSerif, beautyFontMonospaced
    case beautyAccentSky, beautyAccentMint, beautyAccentSand, beautyAccentGraphite
    case beautyBackgroundPureWhite, beautyBackgroundPaper, beautyBackgroundMist
    case beautyDeleteConfirmTitle, beautyDeleteConfirmMessage
    case beautyClientSection, beautyClientFootnote, beautyClientStatusNeedsPlugin
    case beautyImportExportTitle, beautyImportExportNote
    case beautySchemeChannel, beautySchemeUpdated, beautyNameRequired
    case beautyAssetsSection, beautyAssetsEmptyTitle, beautyAssetsEmptyMessage
    case beautyAssetImportPhotos, beautyAssetImportFiles, beautyAssetKindWallpaper
    case beautyAssetKindIcon, beautyAssetDeleteConfirmTitle, beautyAssetDeleteConfirmMessage
    case beautyWallpaper, beautyIcon, beautyFontScale, beautyFullPreview
    case beautyExportSection, beautyExportAll, beautyExportReady, beautyExportNote
    case beautyImportSchemes, beautyImportSuccess, beautyImportFailedTitle
    case beautyColorsSection, beautyStyleSection, beautyUnsupportedSection
    case beautyPreviewNotApplied, beautyUndo, beautyRedo
    case beautyFromImage, beautyFavorite, beautyUnfavorite, beautyRequirements
    case beautyTargetSection
    case beautyPreviewScreenChat, beautyPreviewScreenTabBar, beautyPreviewScreenSearch
    case beautyPreviewScreenProfile
    case adaptationTitle, adaptationEnvironment, adaptationInjection
    case adaptationInjectionPossible, adaptationInjectionBlocked, adaptationIndicators
    case adaptationNoIndicators, adaptationSigning, adaptationCapabilities
    case adaptationRequiredCapability, adaptationCandidates, adaptationExport
    case adaptationExportReady, adaptationRiskConfirmTitle, adaptationRiskConfirmMessage
    case adaptationVerification, adaptationRecord, adaptationNoVerifications
    case adaptationManualDisclaimer, adaptationGeneratedAt, adaptationScheme
    case adaptationNote, adaptationSave
    case adaptationIPA, adaptationNoMatchingIPA, adaptationIPANote

    // Signing
    case signingTitle, signingSubtitle
    case signingEnvironmentSection, signingEnvironmentProfile, signingEnvironmentTeam
    case signingEnvironmentExpiry, signingEnvironmentDevices, signingEnvironmentNote
    case signingKindsSection, signingKindsFootnote
    case signingDetectedKind, signingCanInstall, signingCanDistribute
    case signingDiagnosticsSection, signingDiagnosticsNote, signingPlannedChecks
    case signingDiagnosticsPlanned
    case signingIPASection, signingImportIPA, signingImportRiskNote
    case signingNoAnalyses, signingNoAnalysesMessage, signingDeleteAnalysis
    case signingDeleteAnalysisMessage, signingAnalysisSummary, signingFile, signingSize
    case signingSHA256, signingChecks, signingDylibs, signingFrameworks, signingProfile
    case signingCertificates, signingMissing, signingReason, signingSolution, signingRisk
    case signingRetainedFile, signingRetainedYes, signingRetainedNo
    case signingAnalysisFailedTitle, signingAnalysisBusy, signingStatusTitle

    // Plugins
    case pluginsTitle, pluginsSubtitle
    case pluginsMySection, pluginsEmptyTitle, pluginsEmptyMessage
    case pluginsImportButton, pluginsImportHint, pluginsManifestFormatTitle
    case pluginsManifestFormatNote
    case pluginsCompatibility, pluginsDependencies, pluginsMissingDependency
    case pluginsEntitlements, pluginsAppGroups, pluginsRiskLevel, pluginsIntegrity
    case pluginsIntegrityUnverified, pluginsInstallNotes, pluginsUninstallNotes
    case pluginsSource, pluginsAuthor, pluginsVersion, pluginsSupportedIOS
    case pluginsWeChatVersions, pluginsQQVersions, pluginsImportedAt
    case pluginsDeleteConfirmTitle, pluginsDeleteConfirmMessage, pluginsRemove
    case pluginsPlannedNote, pluginsImportFailedTitle
    case pluginsSourceFile, pluginsCopyExample, pluginsPlannedTitle
    case pluginsImportPackage, pluginsPackageSection, pluginsPackageFile, pluginsPackageSize
    case pluginsPayloadFiles, pluginsIntegrityVerified, pluginsIntegrityMismatch
    case pluginsIntegrityUndeclared, pluginsDeletePackage, pluginsDeletePackageMessage
    case pluginsExportPackage, pluginsDependents, pluginsConflicts, pluginsCycle
    case pluginsUpdateSection, pluginsImportIndex, pluginsIndexSource
    case pluginsIndexImportedAt, pluginsIndexEntries, pluginsUpdateAvailable
    case pluginsWithdrawn, pluginsWithdrawnMessage, pluginsNoUpdateInfo
    case pluginsRemoveWithDependents, pluginsFilterAll

    // Profile
    case profileTitle, profileAppearance, profileLanguage
    case profileCertificates, profileSigningSection, profileSigningNote, profileIPARecords, profileRecordsSection, profileSponsor, profileMoreSection, profileDetectionReports, profileVersionHistory
    case profilePluginsPolicySection, profileLocalOnlyNote, profilePolicyLocalOnly
    case profileDataSection, profileDataFiles, profileBackup, profileBackupGenerate
    case profileBackupReady, profileBackupNote, profileActivity, profileRiskRecords
    case profileAbout, profileDataFilesEmpty, profileStoragePath
    case profileDeleteFileConfirmTitle, profileDeleteFileConfirmMessage
    case profileActivityEmpty, profileRiskEmpty
    case profileAboutVersion, profileAboutBuild
    case profileAboutPrivacyTitle, profileAboutPrivacyBody
    case profileAboutStageTitle, profileAboutStageBody

    // Risk
    case riskTitle, riskSubtitle, riskWhatItIs, riskConsequences, riskRecoverable
    case riskRecoverableYes, riskRecoverableNo, riskRecoverableNote, riskBackup
    case riskRecommended, riskLevelLow, riskLevelMedium, riskLevelHigh
    case riskLibraryTitle, riskLibrarySubtitle
    case riskBanner

    // Compatibility
    case compatNotEvaluated, compatCompatible, compatWarning, compatUnsupported

    // Audit
    case auditSchemeCreated, auditSchemeUpdated, auditSchemeDeleted, auditSchemeDuplicated
    case auditPluginImported, auditPluginRemoved, auditPluginRejected
    case auditSettingsChanged, auditBackupExported, auditDataFileDeleted
    case auditSchemeImported, auditAssetImported, auditAssetDeleted
    case auditIPAAnalyzed
    case auditThemeDetected, auditThemeProcessed
    case auditPluginIndexImported
    case auditClientVerified

    // Errors
    case errorTitle, errorGeneric, errorInvalidManifest, errorFileAccess
    case errorStorage, errorPersistence, errorInvalidScheme, errorInvalidAsset
    case errorInvalidIPA, errorPluginIntegrity
}

struct L10n {
    let language: AppLanguage

    func t(_ key: L10nKey) -> String {
        Self.table(for: language)[key] ?? key.rawValue
    }

    func format(_ key: L10nKey, _ arguments: CVarArg...) -> String {
        String(format: t(key), arguments: arguments)
    }

    static func table(for language: AppLanguage) -> [L10nKey: String] {
        language.effective == .english ? english : chinese
    }

    static let chinese: [L10nKey: String] = [
        .appName: "GlassKit",

        .tabHome: "首页",
        .tabBeauty: "美化",
        .tabSigning: "签名",
        .tabPlugins: "插件",
        .tabProfile: "我的",
        .tabResources: "资源",
        .tabFiles: "文件",
        .tabDiscover: "教程",

        .commonCancel: "取消",
        .commonSave: "保存",
        .commonDelete: "删除",
        .commonEdit: "编辑",
        .commonDone: "完成",
        .commonClose: "关闭",
        .commonAdd: "添加",
        .commonConfirm: "确认",
        .commonUnknown: "未知",
        .commonNotAvailable: "系统限制，无法读取",
        .commonNotDetected: "未检测",
        .commonNone: "无",
        .commonYes: "是",
        .commonNo: "否",
        .commonViewAll: "查看全部",
        .commonLearnMore: "了解详情",
        .commonRequired: "必需",
        .commonOptional: "可选",
        .commonError: "出错",
        .commonRefresh: "刷新",
        .commonCopied: "已复制",

        .stageTwo: "第二阶段",
        .stageThree: "第三阶段",
        .stageFour: "第四阶段",
        .stageFive: "第五阶段",
        .stageSix: "第六阶段",

        .homeTitle: "首页",
        .homeSubtitle: "设备、环境与风险的本地总览",
        .homeDeviceSection: "设备",
        .homeDeviceModel: "机型",
        .homeDeviceIdentifier: "硬件标识",
        .homeDeviceSystem: "系统版本",
        .homeDeviceEnvironment: "运行环境",
        .homeDeviceSimulator: "模拟器",
        .homeDevicePhysical: "真机",
        .homeSocialSection: "社交应用",
        .homeSocialInstalled: "已安装",
        .homeSocialMissing: "未安装",
        .homeSocialVersionUnavailable: "版本号不可读取",
        .homeSocialNote: "通过 URL Scheme 检测安装状态。iOS 不允许第三方应用读取其他应用的版本号，本应用 不会猜测或编造。",
        .homeStatusSection: "环境状态",
        .homeStatusPlugins: "已导入插件",
        .homeStatusSchemes: "美化方案",
        .homeStatusSigning: "签名环境",
        .homeStatusCompatibility: "兼容性",
        .homeStatusPluginsValue: "%ld 个",
        .homeStatusSchemesValue: "%ld 个",
        .homeRecordsSection: "最近检测记录",
        .homeRecordsEmptyTitle: "还没有检测记录",
        .homeRecordsEmptyMessage: "导入 IPA 后的解析结果会保存在本机，不会上传。",
        .homeRiskSection: "风险提示",
        .homeRiskFootnote: "以上为通用风险说明，不是对你设备的检测结果。",
        .homeQuickSection: "快捷入口",
        .homeQuickBeauty: "美化中心",
        .homeQuickPlugins: "插件管理",
        .homeQuickSigning: "签名中心",

        .beautyTitle: "美化中心",
        .beautySubtitle: "微信与 QQ 的本地美化方案",
        .beautyMySchemes: "我的方案",
        .beautyNewScheme: "新建方案",
        .beautySchemesEmptyTitle: "还没有美化方案",
        .beautySchemesEmptyMessage: "创建方案后可在 本应用 内预览效果，方案只保存在本机。",
        .beautyPreviewBadge: "模拟预览",
        .beautyPreviewCaption: "这是 本应用 内部预览，不会修改微信或 QQ。要影响客户端需要受支持的兼容插件。",
        .beautyEditorTitleNew: "新建美化方案",
        .beautyEditorTitleEdit: "编辑美化方案",
        .beautyEditorName: "方案名称",
        .beautyEditorNamePlaceholder: "例如：淡蓝玻璃",
        .beautyEditorFont: "字体",
        .beautyEditorAccent: "主色",
        .beautyEditorBackground: "背景",
        .beautyEditorRadius: "圆角",
        .beautyEditorReset: "恢复默认",
        .beautyFontSystem: "系统",
        .beautyFontRounded: "圆润",
        .beautyFontSerif: "衬线",
        .beautyFontMonospaced: "等宽",
        .beautyAccentSky: "天蓝",
        .beautyAccentMint: "薄荷",
        .beautyAccentSand: "暖沙",
        .beautyAccentGraphite: "石墨",
        .beautyBackgroundPureWhite: "纯白",
        .beautyBackgroundPaper: "纸感",
        .beautyBackgroundMist: "薄雾",
        .beautyDeleteConfirmTitle: "删除方案？",
        .beautyDeleteConfirmMessage: "该方案将从本机删除，无法恢复。",
        .beautyClientSection: "客户端适配",
        .beautyClientFootnote: "本应用 目前不具备修改微信或 QQ 客户端的能力。以下条目说明各项适配需要什么条件，不代表已经生效。",
        .beautyClientStatusNeedsPlugin: "需要插件",
        .beautyImportExportTitle: "配置导入与导出",
        .beautyImportExportNote: "方案的 JSON 导入导出将在第二阶段开放。",
        .beautySchemeChannel: "客户端",
        .beautySchemeUpdated: "更新于 %@",
        .beautyNameRequired: "请填写方案名称。",
        .beautyAssetsSection: "素材",
        .beautyAssetsEmptyTitle: "还没有素材",
        .beautyAssetsEmptyMessage: "从照片或文件导入壁纸与图标，只保存在本机。",
        .beautyAssetImportPhotos: "从照片导入",
        .beautyAssetImportFiles: "从文件导入",
        .beautyAssetKindWallpaper: "壁纸",
        .beautyAssetKindIcon: "图标",
        .beautyAssetDeleteConfirmTitle: "删除素材？",
        .beautyAssetDeleteConfirmMessage: "图片文件将从本机删除，使用它的方案会回到默认背景。",
        .beautyWallpaper: "背景壁纸",
        .beautyIcon: "应用图标",
        .beautyFontScale: "字号",
        .beautyFullPreview: "全屏预览",
        .beautyExportSection: "导入与导出",
        .beautyExportAll: "导出方案文件",
        .beautyExportReady: "方案文件已生成，可用系统分享保存。",
        .beautyExportNote: "导出为 本应用 JSON，只包含方案参数；不含客户端修改，也不含素材图片。",
        .beautyImportSchemes: "导入方案文件",
        .beautyImportSuccess: "已导入 %ld 个方案。",
        .beautyImportFailedTitle: "方案文件无法导入",
        .beautyColorsSection: "颜色",
        .beautyStyleSection: "样式与尺寸",
        .beautyUnsupportedSection: "该 App 不支持",
        .beautyPreviewNotApplied: "预览只展示 本应用 内的模拟效果，不代表目标 App 已经完成美化。",
        .beautyUndo: "撤销",
        .beautyRedo: "重做",
        .beautyFromImage: "从图片取色",
        .beautyFavorite: "收藏",
        .beautyUnfavorite: "取消收藏",
        .beautyRequirements: "生效条件",
        .beautyTargetSection: "目标 App",
        .beautyPreviewScreenChat: "聊天",
        .beautyPreviewScreenTabBar: "底栏",
        .beautyPreviewScreenSearch: "搜索",
        .beautyPreviewScreenProfile: "资料",
        .adaptationTitle: "适配与验证",
        .adaptationEnvironment: "运行环境",
        .adaptationInjection: "注入可行性",
        .adaptationInjectionPossible: "检测到可注入迹象",
        .adaptationInjectionBlocked: "未发现可注入环境",
        .adaptationIndicators: "越狱迹象",
        .adaptationNoIndicators: "未发现",
        .adaptationSigning: "本应用 签名",
        .adaptationCapabilities: "能力覆盖",
        .adaptationRequiredCapability: "所需能力标识",
        .adaptationCandidates: "候选插件",
        .adaptationExport: "导出适配方案",
        .adaptationExportReady: "适配方案已生成，可用系统分享保存。",
        .adaptationRiskConfirmTitle: "导出前确认风险",
        .adaptationRiskConfirmMessage: "修改客户端属高风险操作，可能破坏签名、触发账号风控或泄露数据。本报告只是评估，不包含任何修改指令。仍要导出吗？",
        .adaptationVerification: "客户端验证记录",
        .adaptationRecord: "记录一次验证",
        .adaptationNoVerifications: "还没有验证记录",
        .adaptationManualDisclaimer: "本应用 无法读取微信/QQ 内部状态，以下结果由你手动确认。",
        .adaptationGeneratedAt: "生成时间",
        .adaptationScheme: "方案",
        .adaptationNote: "备注",
        .adaptationSave: "保存",
        .adaptationIPA: "关联 IPA 分析",
        .adaptationNoMatchingIPA: "还没有与该 App 匹配的 IPA 分析记录。",
        .adaptationIPANote: "按 Bundle ID 前缀匹配，仅用于版本核对；本应用 不会修改或重签该文件。",

        .signingTitle: "签名中心",
        .signingSubtitle: "签名方式说明与本机构建环境",
        .signingEnvironmentSection: "当前构建",
        .signingEnvironmentProfile: "描述文件",
        .signingEnvironmentTeam: "团队标识",
        .signingEnvironmentExpiry: "有效期至",
        .signingEnvironmentDevices: "已登记设备",
        .signingEnvironmentNote: "信息来自应用内嵌的 embedded.mobileprovision；没有内嵌描述文件时无法判断签名方式。",
        .signingKindsSection: "签名方式",
        .signingKindsFootnote: "免费账号与付费账号的开发签名在描述文件层面无法区分，本应用 不会错误归类。",
        .signingDetectedKind: "签名方式",
        .signingCanInstall: "可安装到真机",
        .signingCanDistribute: "可上架 App Store",
        .signingDiagnosticsSection: "IPA 与签名诊断",
        .signingDiagnosticsNote: "导入 IPA 后在本机解析 Info.plist、签名、证书、Entitlements 与动态库依赖。原始文件保留在沙盒内，可随时删除。",
        .signingPlannedChecks: "实际检测项",
        .signingDiagnosticsPlanned: "IPA 完整性 · 证书有效期 · 描述文件匹配 · App Groups · Keychain Groups · 动态库依赖",
        .signingIPASection: "IPA 分析",
        .signingImportIPA: "导入 IPA",
        .signingImportRiskNote: "导入第三方 IPA 属中风险：文件可能被篡改或捆绑未知动态库。分析只读，不会安装、修改或上传文件。",
        .signingNoAnalyses: "还没有分析记录",
        .signingNoAnalysesMessage: "导入一个 IPA（.ipa 或 .zip）后，这里会显示逐项检测结果。",
        .signingDeleteAnalysis: "删除分析记录",
        .signingDeleteAnalysisMessage: "将同时删除沙盒内保留的原始 IPA 副本，无法恢复。",
        .signingAnalysisSummary: "分析摘要",
        .signingFile: "文件",
        .signingSize: "大小",
        .signingSHA256: "SHA-256",
        .signingChecks: "检测项目",
        .signingDylibs: "动态库",
        .signingFrameworks: "Frameworks",
        .signingProfile: "描述文件",
        .signingCertificates: "证书",
        .signingMissing: "缺失内容",
        .signingReason: "原因",
        .signingSolution: "解决方式",
        .signingRisk: "风险",
        .signingRetainedFile: "原始文件副本",
        .signingRetainedYes: "已保留在沙盒",
        .signingRetainedNo: "已清理",
        .signingAnalysisFailedTitle: "IPA 无法分析",
        .signingAnalysisBusy: "正在解析…",
        .signingStatusTitle: "检测结果",

        .pluginsTitle: "插件中心",
        .pluginsSubtitle: "本地插件清单与兼容性",
        .pluginsMySection: "已导入插件",
        .pluginsEmptyTitle: "还没有导入插件",
        .pluginsEmptyMessage: "导入插件清单（JSON）后，本应用 会记录清单并按规则检查兼容性。本应用 不会执行或注入插件代码。",
        .pluginsImportButton: "导入清单",
        .pluginsImportHint: "仅支持本地 JSON 清单；来源审核与签名校验在第四阶段开放。",
        .pluginsManifestFormatTitle: "清单格式",
        .pluginsManifestFormatNote: "清单必须包含插件 ID、名称、版本、作者、来源、支持的系统与客户端版本、依赖、所需权限与风险等级。",
        .pluginsCompatibility: "兼容性",
        .pluginsDependencies: "依赖",
        .pluginsMissingDependency: "缺少依赖：%@（需要 %@ 或更高版本）",
        .pluginsEntitlements: "所需 Entitlements",
        .pluginsAppGroups: "所需 App Groups",
        .pluginsRiskLevel: "风险等级",
        .pluginsIntegrity: "完整性信息",
        .pluginsIntegrityUnverified: "未校验（第四阶段接入来源校验）",
        .pluginsInstallNotes: "安装说明",
        .pluginsUninstallNotes: "卸载说明",
        .pluginsSource: "来源",
        .pluginsAuthor: "作者",
        .pluginsVersion: "版本",
        .pluginsSupportedIOS: "最低 iOS",
        .pluginsWeChatVersions: "支持微信版本",
        .pluginsQQVersions: "支持 QQ 版本",
        .pluginsImportedAt: "导入时间",
        .pluginsDeleteConfirmTitle: "移除插件记录？",
        .pluginsDeleteConfirmMessage: "只删除本机清单记录，不会改动微信或 QQ。",
        .pluginsRemove: "移除记录",
        .pluginsPlannedNote: "插件安装包管理、冲突检测与更新提醒将在第四阶段开放；当前 本应用 不会安装或注入任何插件。",
        .pluginsImportFailedTitle: "清单无法导入",
        .pluginsSourceFile: "清单文件",
        .pluginsCopyExample: "复制示例",
        .pluginsPlannedTitle: "安装包管理与冲突检测",
        .pluginsImportPackage: "导入插件包",
        .pluginsPackageSection: "插件包",
        .pluginsPackageFile: "包文件",
        .pluginsPackageSize: "包大小",
        .pluginsPayloadFiles: "包内文件",
        .pluginsIntegrityVerified: "完整性校验通过",
        .pluginsIntegrityMismatch: "完整性校验失败",
        .pluginsIntegrityUndeclared: "清单未声明摘要，无法校验完整性",
        .pluginsDeletePackage: "删除插件包",
        .pluginsDeletePackageMessage: "将从沙盒删除插件包文件，清单记录保留。",
        .pluginsExportPackage: "导出插件包",
        .pluginsDependents: "被依赖",
        .pluginsConflicts: "冲突",
        .pluginsCycle: "依赖环",
        .pluginsUpdateSection: "更新检查",
        .pluginsImportIndex: "导入更新索引",
        .pluginsIndexSource: "索引来源",
        .pluginsIndexImportedAt: "索引导入时间",
        .pluginsIndexEntries: "索引条目",
        .pluginsUpdateAvailable: "可更新至 %@",
        .pluginsWithdrawn: "已被来源撤回",
        .pluginsWithdrawnMessage: "来源索引把该插件标记为已撤回，建议先移除并核对来源。",
        .pluginsNoUpdateInfo: "未导入更新索引，无法判断是否有新版本。",
        .pluginsRemoveWithDependents: "以下插件依赖它：%@。移除后它们会缺少依赖。",
        .pluginsFilterAll: "全部",

        .profileTitle: "我的",
        .profileAppearance: "外观",
        .profileCertificates: "证书与描述文件",
        .profileSigningSection: "签名与证书",
        .profileSigningNote: "证书、描述文件与签名配置集中在这里；本应用 只解析文件，不会读取密码或私钥。",
        .profileIPARecords: "IPA 处理记录",
        .profileDetectionReports: "主题检测报告",
        .profileVersionHistory: "版本与更新日志",
        .profileRecordsSection: "文件与记录",
        .profileSponsor: "赞助 本应用",
        .profileMoreSection: "更多",
        .profileLanguage: "语言",
        .profilePluginsPolicySection: "插件来源",
        .profilePolicyLocalOnly: "仅本地清单",
        .profileLocalOnlyNote: "本应用 只接受你手动导入的本地清单文件，不访问任何在线插件源。",
        .profileDataSection: "数据",
        .profileDataFiles: "本地数据文件",
        .profileBackup: "备份与导出",
        .profileBackupGenerate: "生成备份文件",
        .profileBackupReady: "备份文件已生成，可通过系统分享保存。",
        .profileBackupNote: "备份包含设置、美化方案、插件清单与操作历史，不包含证书私钥，也不包含素材图片。",
        .profileActivity: "操作历史",
        .profileRiskRecords: "风险记录",
        .profileAbout: "关于 本应用",
        .profileDataFilesEmpty: "暂无本地数据文件",
        .profileStoragePath: "存储位置",
        .profileDeleteFileConfirmTitle: "删除数据文件？",
        .profileDeleteFileConfirmMessage: "该文件删除后对应数据会清空，无法恢复。建议先导出备份。",
        .profileActivityEmpty: "还没有操作记录",
        .profileRiskEmpty: "还没有风险记录",
        .profileAboutVersion: "版本",
        .profileAboutBuild: "构建",
        .profileAboutPrivacyTitle: "隐私",
        .profileAboutPrivacyBody: "本应用采用本地优先：不读取或保存证书私钥，IPA、配置与聊天数据不会在未经你确认的情况下上传。当前版本没有网络请求。",
        .profileAboutStageTitle: "当前阶段",
        .profileAboutStageBody: "第一阶段：原生界面、设计系统与本地数据层。客户端修改、IPA 诊断与插件市场尚未实现。",

        .riskTitle: "风险说明",
        .riskSubtitle: "每项风险都说明后果、可恢复性与备份方式",
        .riskWhatItIs: "风险是什么",
        .riskConsequences: "可能后果",
        .riskRecoverable: "是否可恢复",
        .riskRecoverableYes: "可恢复",
        .riskRecoverableNo: "通常不可恢复",
        .riskRecoverableNote: "恢复方式",
        .riskBackup: "如何备份",
        .riskRecommended: "推荐操作",
        .riskLevelLow: "低风险",
        .riskLevelMedium: "中风险",
        .riskLevelHigh: "高风险",
        .riskLibraryTitle: "风险库",
        .riskLibrarySubtitle: "通用风险说明，不代表对你设备的检测结果",
        .riskBanner: "修改客户端可能导致封号、崩溃或数据丢失。本应用 只做分析与配置，不会自动修改或注入客户端。",

        .compatNotEvaluated: "未检测",
        .compatCompatible: "兼容",
        .compatWarning: "需注意",
        .compatUnsupported: "不兼容",

        .auditSchemeCreated: "创建了美化方案",
        .auditSchemeUpdated: "更新了美化方案",
        .auditSchemeDeleted: "删除了美化方案",
        .auditSchemeDuplicated: "复制了美化方案",
        .auditPluginImported: "导入了插件清单",
        .auditPluginRemoved: "移除了插件记录",
        .auditPluginRejected: "拒绝了无效插件清单",
        .auditSettingsChanged: "修改了设置",
        .auditBackupExported: "导出了备份",
        .auditDataFileDeleted: "删除了数据文件",
        .auditSchemeImported: "导入了美化方案",
        .auditAssetImported: "导入了素材",
        .auditAssetDeleted: "删除了素材",
        .auditIPAAnalyzed: "分析了 IPA",
        .auditThemeDetected: "检测了主题环境",
        .auditThemeProcessed: "处理了 IPA 资源",
        .auditPluginIndexImported: "导入了插件更新索引",
        .auditClientVerified: "记录了客户端验证",

        .errorTitle: "操作失败",
        .errorGeneric: "请稍后重试。",
        .errorInvalidManifest: "插件清单缺少必填字段或格式不正确。",
        .errorFileAccess: "无法访问该文件。",
        .errorStorage: "本地存储不可用，数据不会被保存。",
        .errorPersistence: "保存失败。",
        .errorInvalidScheme: "方案文件缺少字段或版本不受支持。",
        .errorInvalidAsset: "这张图片无法读取。",
        .errorInvalidIPA: "不是有效的 IPA / ZIP 文件。",
        .errorPluginIntegrity: "插件包完整性校验失败，已拒绝导入。"
    ]

    static let english: [L10nKey: String] = [
        .appName: "GlassKit",

        .tabHome: "Home",
        .tabBeauty: "Beauty",
        .tabSigning: "Signing",
        .tabPlugins: "Plugins",
        .tabProfile: "Profile",
        .tabResources: "Resources",
        .tabFiles: "Files",
        .tabDiscover: "Tutorials",

        .commonCancel: "Cancel",
        .commonSave: "Save",
        .commonDelete: "Delete",
        .commonEdit: "Edit",
        .commonDone: "Done",
        .commonClose: "Close",
        .commonAdd: "Add",
        .commonConfirm: "Confirm",
        .commonUnknown: "Unknown",
        .commonNotAvailable: "Not accessible by iOS",
        .commonNotDetected: "Not checked",
        .commonNone: "None",
        .commonYes: "Yes",
        .commonNo: "No",
        .commonViewAll: "View all",
        .commonLearnMore: "Learn more",
        .commonRequired: "Required",
        .commonOptional: "Optional",
        .commonError: "Error",
        .commonRefresh: "Refresh",
        .commonCopied: "Copied",

        .stageTwo: "Phase 2",
        .stageThree: "Phase 3",
        .stageFour: "Phase 4",
        .stageFive: "Phase 5",
        .stageSix: "Phase 6",

        .homeTitle: "Home",
        .homeSubtitle: "A local overview of device, environment and risk",
        .homeDeviceSection: "Device",
        .homeDeviceModel: "Model",
        .homeDeviceIdentifier: "Hardware identifier",
        .homeDeviceSystem: "System version",
        .homeDeviceEnvironment: "Runtime",
        .homeDeviceSimulator: "Simulator",
        .homeDevicePhysical: "Physical device",
        .homeSocialSection: "Social apps",
        .homeSocialInstalled: "Installed",
        .homeSocialMissing: "Not installed",
        .homeSocialVersionUnavailable: "Version unavailable",
        .homeSocialNote: "Installation is detected through URL schemes. iOS does not let third-party apps read another app's version, so this app never guesses it.",
        .homeStatusSection: "Environment",
        .homeStatusPlugins: "Imported plugins",
        .homeStatusSchemes: "Beauty presets",
        .homeStatusSigning: "Signing",
        .homeStatusCompatibility: "Compatibility",
        .homeStatusPluginsValue: "%ld",
        .homeStatusSchemesValue: "%ld",
        .homeRecordsSection: "Recent checks",
        .homeRecordsEmptyTitle: "No checks yet",
        .homeRecordsEmptyMessage: "Import an IPA and its analysis stays on this device; nothing is uploaded.",
        .homeRiskSection: "Risk notices",
        .homeRiskFootnote: "These are general notes about risk, not a scan result for this device.",
        .homeQuickSection: "Shortcuts",
        .homeQuickBeauty: "Beauty center",
        .homeQuickPlugins: "Plugin manager",
        .homeQuickSigning: "Signing center",

        .beautyTitle: "Beauty",
        .beautySubtitle: "Local beauty presets for WeChat and QQ",
        .beautyMySchemes: "My presets",
        .beautyNewScheme: "New preset",
        .beautySchemesEmptyTitle: "No presets yet",
        .beautySchemesEmptyMessage: "Create a preset to preview it inside this app. Presets stay on this device.",
        .beautyPreviewBadge: "Simulated preview",
        .beautyPreviewCaption: "This is a preview inside this app. It does not modify WeChat or QQ; affecting the client requires a supported compatibility plugin.",
        .beautyEditorTitleNew: "New preset",
        .beautyEditorTitleEdit: "Edit preset",
        .beautyEditorName: "Name",
        .beautyEditorNamePlaceholder: "e.g. Soft blue glass",
        .beautyEditorFont: "Font",
        .beautyEditorAccent: "Accent",
        .beautyEditorBackground: "Background",
        .beautyEditorRadius: "Corner radius",
        .beautyEditorReset: "Restore defaults",
        .beautyFontSystem: "System",
        .beautyFontRounded: "Rounded",
        .beautyFontSerif: "Serif",
        .beautyFontMonospaced: "Monospaced",
        .beautyAccentSky: "Sky",
        .beautyAccentMint: "Mint",
        .beautyAccentSand: "Sand",
        .beautyAccentGraphite: "Graphite",
        .beautyBackgroundPureWhite: "Pure white",
        .beautyBackgroundPaper: "Paper",
        .beautyBackgroundMist: "Mist",
        .beautyDeleteConfirmTitle: "Delete preset?",
        .beautyDeleteConfirmMessage: "The preset is removed from this device and cannot be restored.",
        .beautyClientSection: "Client adaptation",
        .beautyClientFootnote: "this app cannot modify the WeChat or QQ client today. The items below describe what each adaptation would require; none of them is active.",
        .beautyClientStatusNeedsPlugin: "Plugin required",
        .beautyImportExportTitle: "Import & export",
        .beautyImportExportNote: "JSON import and export for presets arrive in Phase 2.",
        .beautySchemeChannel: "Client",
        .beautySchemeUpdated: "Updated %@",
        .beautyNameRequired: "Enter a name for the preset.",
        .beautyAssetsSection: "Assets",
        .beautyAssetsEmptyTitle: "No assets yet",
        .beautyAssetsEmptyMessage: "Import wallpapers and icons from Photos or Files. They stay on this device.",
        .beautyAssetImportPhotos: "Import from Photos",
        .beautyAssetImportFiles: "Import from Files",
        .beautyAssetKindWallpaper: "Wallpaper",
        .beautyAssetKindIcon: "Icon",
        .beautyAssetDeleteConfirmTitle: "Delete asset?",
        .beautyAssetDeleteConfirmMessage: "The image is removed from this device and presets using it fall back to the default background.",
        .beautyWallpaper: "Wallpaper",
        .beautyIcon: "App icon",
        .beautyFontScale: "Text size",
        .beautyFullPreview: "Full preview",
        .beautyExportSection: "Import & export",
        .beautyExportAll: "Export presets",
        .beautyExportReady: "Preset file created. Use the share sheet to save it.",
        .beautyExportNote: "Exported as this app JSON with preset values only; it contains no client modifications and no asset images.",
        .beautyImportSchemes: "Import preset file",
        .beautyImportSuccess: "Imported %ld preset(s).",
        .beautyImportFailedTitle: "Preset file rejected",
        .beautyColorsSection: "Colours",
        .beautyStyleSection: "Style & metrics",
        .beautyUnsupportedSection: "Not supported by this app",
        .beautyPreviewNotApplied: "The preview only shows a simulation inside this app; it does not mean the target app has been themed.",
        .beautyUndo: "Undo",
        .beautyRedo: "Redo",
        .beautyFromImage: "Colours from image",
        .beautyFavorite: "Favourite",
        .beautyUnfavorite: "Remove favourite",
        .beautyRequirements: "Requirements",
        .beautyTargetSection: "Target app",
        .beautyPreviewScreenChat: "Chat",
        .beautyPreviewScreenTabBar: "Tab bar",
        .beautyPreviewScreenSearch: "Search",
        .beautyPreviewScreenProfile: "Profile",
        .adaptationTitle: "Adaptation & verification",
        .adaptationEnvironment: "Runtime environment",
        .adaptationInjection: "Injection feasibility",
        .adaptationInjectionPossible: "Injection indicators found",
        .adaptationInjectionBlocked: "No injectable environment",
        .adaptationIndicators: "Jailbreak indicators",
        .adaptationNoIndicators: "None found",
        .adaptationSigning: "this app signing",
        .adaptationCapabilities: "Capability coverage",
        .adaptationRequiredCapability: "Required capability",
        .adaptationCandidates: "Candidate plugins",
        .adaptationExport: "Export adaptation plan",
        .adaptationExportReady: "Adaptation plan created. Use the share sheet to save it.",
        .adaptationRiskConfirmTitle: "Confirm the risk before exporting",
        .adaptationRiskConfirmMessage: "Modifying the client is a high risk operation: it can break signing, trigger account risk controls or leak data. This report is only an assessment and contains no modification instructions. Export anyway?",
        .adaptationVerification: "Client verification records",
        .adaptationRecord: "Record a verification",
        .adaptationNoVerifications: "No verification records yet",
        .adaptationManualDisclaimer: "this app cannot read inside WeChat or QQ; every value below was confirmed by you.",
        .adaptationGeneratedAt: "Generated",
        .adaptationScheme: "Preset",
        .adaptationNote: "Note",
        .adaptationSave: "Save",
        .adaptationIPA: "Linked IPA analyses",
        .adaptationNoMatchingIPA: "No IPA analysis matches this app yet.",
        .adaptationIPANote: "Matched by bundle identifier prefix for version checking only; this app never modifies or re-signs the file.",

        .signingTitle: "Signing",
        .signingSubtitle: "Signing modes and this build's environment",
        .signingEnvironmentSection: "This build",
        .signingEnvironmentProfile: "Provisioning profile",
        .signingEnvironmentTeam: "Team identifier",
        .signingEnvironmentExpiry: "Expires",
        .signingEnvironmentDevices: "Provisioned devices",
        .signingEnvironmentNote: "Read from the app's embedded.mobileprovision. Without an embedded profile the signing mode cannot be determined.",
        .signingKindsSection: "Signing modes",
        .signingKindsFootnote: "Free and paid development signing look identical in a provisioning profile, so this app never labels them incorrectly.",
        .signingDetectedKind: "Signing mode",
        .signingCanInstall: "Installs on device",
        .signingCanDistribute: "App Store distribution",
        .signingDiagnosticsSection: "IPA & signing diagnostics",
        .signingDiagnosticsNote: "Import an IPA and this app parses Info.plist, signature, certificates, entitlements and dynamic libraries on device. The original file stays in the sandbox until you delete it.",
        .signingPlannedChecks: "Checks performed",
        .signingDiagnosticsPlanned: "IPA integrity · certificate validity · profile matching · App Groups · Keychain Groups · dynamic libraries",
        .signingIPASection: "IPA analysis",
        .signingImportIPA: "Import IPA",
        .signingImportRiskNote: "Importing a third-party IPA is medium risk: the file may be tampered with or carry unknown libraries. Analysis is read-only; nothing is installed, modified or uploaded.",
        .signingNoAnalyses: "No analyses yet",
        .signingNoAnalysesMessage: "Import an IPA (.ipa or .zip) and the itemised results appear here.",
        .signingDeleteAnalysis: "Delete analysis",
        .signingDeleteAnalysisMessage: "This also removes the retained IPA copy from the sandbox and cannot be undone.",
        .signingAnalysisSummary: "Summary",
        .signingFile: "File",
        .signingSize: "Size",
        .signingSHA256: "SHA-256",
        .signingChecks: "Checks",
        .signingDylibs: "Dynamic libraries",
        .signingFrameworks: "Frameworks",
        .signingProfile: "Provisioning profile",
        .signingCertificates: "Certificates",
        .signingMissing: "Missing",
        .signingReason: "Reason",
        .signingSolution: "Fix",
        .signingRisk: "Risk",
        .signingRetainedFile: "Original copy",
        .signingRetainedYes: "Retained in sandbox",
        .signingRetainedNo: "Cleaned up",
        .signingAnalysisFailedTitle: "IPA could not be analysed",
        .signingAnalysisBusy: "Analysing…",
        .signingStatusTitle: "Result",

        .pluginsTitle: "Plugins",
        .pluginsSubtitle: "Local manifests and compatibility",
        .pluginsMySection: "Imported plugins",
        .pluginsEmptyTitle: "No plugins imported",
        .pluginsEmptyMessage: "Import a plugin manifest (JSON) and this app records it and checks compatibility by rule. this app never executes or injects plugin code.",
        .pluginsImportButton: "Import manifest",
        .pluginsImportHint: "Local JSON manifests only; source review and signature verification arrive in Phase 4.",
        .pluginsManifestFormatTitle: "Manifest format",
        .pluginsManifestFormatNote: "A manifest must declare plugin ID, name, version, author, source, supported system and client versions, dependencies, required entitlements and a risk level.",
        .pluginsCompatibility: "Compatibility",
        .pluginsDependencies: "Dependencies",
        .pluginsMissingDependency: "Missing dependency: %@ (requires %@ or later)",
        .pluginsEntitlements: "Required entitlements",
        .pluginsAppGroups: "Required App Groups",
        .pluginsRiskLevel: "Risk level",
        .pluginsIntegrity: "Integrity",
        .pluginsIntegrityUnverified: "Not verified (source verification arrives in Phase 4)",
        .pluginsInstallNotes: "Install notes",
        .pluginsUninstallNotes: "Uninstall notes",
        .pluginsSource: "Source",
        .pluginsAuthor: "Author",
        .pluginsVersion: "Version",
        .pluginsSupportedIOS: "Minimum iOS",
        .pluginsWeChatVersions: "WeChat versions",
        .pluginsQQVersions: "QQ versions",
        .pluginsImportedAt: "Imported",
        .pluginsDeleteConfirmTitle: "Remove plugin record?",
        .pluginsDeleteConfirmMessage: "This only removes the local manifest record. WeChat and QQ are untouched.",
        .pluginsRemove: "Remove record",
        .pluginsPlannedNote: "Package management, conflict detection and update alerts arrive in Phase 4. this app does not install or inject plugins today.",
        .pluginsImportFailedTitle: "Manifest rejected",
        .pluginsSourceFile: "Manifest file",
        .pluginsCopyExample: "Copy example",
        .pluginsPlannedTitle: "Package management and conflicts",
        .pluginsImportPackage: "Import plugin package",
        .pluginsPackageSection: "Plugin package",
        .pluginsPackageFile: "Package file",
        .pluginsPackageSize: "Package size",
        .pluginsPayloadFiles: "Files in package",
        .pluginsIntegrityVerified: "Integrity verified",
        .pluginsIntegrityMismatch: "Integrity check failed",
        .pluginsIntegrityUndeclared: "No digest declared, integrity cannot be checked",
        .pluginsDeletePackage: "Delete package",
        .pluginsDeletePackageMessage: "The package file is removed from the sandbox; the manifest record is kept.",
        .pluginsExportPackage: "Export package",
        .pluginsDependents: "Required by",
        .pluginsConflicts: "Conflicts",
        .pluginsCycle: "Dependency cycle",
        .pluginsUpdateSection: "Update check",
        .pluginsImportIndex: "Import update index",
        .pluginsIndexSource: "Index source",
        .pluginsIndexImportedAt: "Index imported",
        .pluginsIndexEntries: "Index entries",
        .pluginsUpdateAvailable: "Update to %@ available",
        .pluginsWithdrawn: "Withdrawn by source",
        .pluginsWithdrawnMessage: "The source index marks this plugin as withdrawn. Remove it and verify the source.",
        .pluginsNoUpdateInfo: "No update index imported, so updates cannot be determined.",
        .pluginsRemoveWithDependents: "These plugins depend on it: %@. Removing it leaves them without a dependency.",
        .pluginsFilterAll: "All",

        .profileTitle: "Profile",
        .profileAppearance: "Appearance",
        .profileCertificates: "Certificates & profiles",
        .profileSigningSection: "Signing & certificates",
        .profileSigningNote: "Certificates, profiles and signing settings live here. this app only parses files; passwords and private keys are never read.",
        .profileIPARecords: "IPA processing records",
        .profileDetectionReports: "Theme detection reports",
        .profileVersionHistory: "Version & changelog",
        .profileRecordsSection: "Files & records",
        .profileSponsor: "Sponsor this app",
        .profileMoreSection: "More",
        .profileLanguage: "Language",
        .profilePluginsPolicySection: "Plugin sources",
        .profilePolicyLocalOnly: "Local manifests only",
        .profileLocalOnlyNote: "this app only accepts manifest files you import manually and never contacts an online plugin source.",
        .profileDataSection: "Data",
        .profileDataFiles: "Local data files",
        .profileBackup: "Backup & export",
        .profileBackupGenerate: "Create backup file",
        .profileBackupReady: "Backup created. Use the system share sheet to save it.",
        .profileBackupNote: "A backup contains settings, beauty presets, plugin manifests and activity history. It never contains private keys or asset images.",
        .profileActivity: "Activity",
        .profileRiskRecords: "Risk records",
        .profileAbout: "About this app",
        .profileDataFilesEmpty: "No local data files",
        .profileStoragePath: "Storage",
        .profileDeleteFileConfirmTitle: "Delete data file?",
        .profileDeleteFileConfirmMessage: "Deleting this file clears the data it holds and cannot be undone. Export a backup first.",
        .profileActivityEmpty: "No activity yet",
        .profileRiskEmpty: "No risk records",
        .profileAboutVersion: "Version",
        .profileAboutBuild: "Build",
        .profileAboutPrivacyTitle: "Privacy",
        .profileAboutPrivacyBody: "This app is local first: it never reads or stores private keys, and IPAs, presets and chat data are never uploaded without your confirmation. This version makes no network requests.",
        .profileAboutStageTitle: "Current phase",
        .profileAboutStageBody: "Phase 1: native UI, design system and local data layer. Client modification, IPA diagnostics and the plugin marketplace are not implemented yet.",

        .riskTitle: "Risk",
        .riskSubtitle: "Every item explains impact, recovery and backup",
        .riskWhatItIs: "What it is",
        .riskConsequences: "Possible impact",
        .riskRecoverable: "Recoverable",
        .riskRecoverableYes: "Recoverable",
        .riskRecoverableNo: "Usually not recoverable",
        .riskRecoverableNote: "How to recover",
        .riskBackup: "How to back up",
        .riskRecommended: "Recommended action",
        .riskLevelLow: "Low risk",
        .riskLevelMedium: "Medium risk",
        .riskLevelHigh: "High risk",
        .riskLibraryTitle: "Risk library",
        .riskLibrarySubtitle: "General guidance, not a scan result for this device",
        .riskBanner: "Modifying a client can cause account bans, crashes or data loss. this app only analyses and configures; it never modifies or injects into a client automatically.",

        .compatNotEvaluated: "Not checked",
        .compatCompatible: "Compatible",
        .compatWarning: "Needs attention",
        .compatUnsupported: "Incompatible",

        .auditSchemeCreated: "Created preset",
        .auditSchemeUpdated: "Updated preset",
        .auditSchemeDeleted: "Deleted preset",
        .auditSchemeDuplicated: "Duplicated preset",
        .auditPluginImported: "Imported plugin manifest",
        .auditPluginRemoved: "Removed plugin record",
        .auditPluginRejected: "Rejected invalid manifest",
        .auditSettingsChanged: "Changed settings",
        .auditBackupExported: "Exported backup",
        .auditDataFileDeleted: "Deleted data file",
        .auditSchemeImported: "Imported beauty presets",
        .auditAssetImported: "Imported asset",
        .auditAssetDeleted: "Deleted asset",
        .auditIPAAnalyzed: "Analysed IPA",
        .auditThemeDetected: "Checked theme environment",
        .auditThemeProcessed: "Processed IPA resources",
        .auditPluginIndexImported: "Imported plugin update index",
        .auditClientVerified: "Recorded client verification",

        .errorTitle: "Something went wrong",
        .errorGeneric: "Please try again.",
        .errorInvalidManifest: "The manifest is missing required fields or is malformed.",
        .errorFileAccess: "The file could not be accessed.",
        .errorStorage: "Local storage is unavailable; changes will not be saved.",
        .errorPersistence: "Saving failed.",
        .errorInvalidScheme: "The preset file is missing fields or uses an unsupported version.",
        .errorInvalidAsset: "This image could not be read.",
        .errorInvalidIPA: "This is not a valid IPA / ZIP file.",
        .errorPluginIntegrity: "The plugin package failed its integrity check and was rejected."
    ]
}
