import Foundation

/// Static reference content for the risk library. These items describe general
/// risk; they are not the result of scanning this device.
enum RiskCatalog {
    static let items: [RiskItem] = [
        RiskItem(
            id: "local-theme",
            level: .low,
            category: .theme,
            title: LocalizedText(zhHans: "本地主题与素材", en: "Local themes and assets"),
            whatItIs: LocalizedText(
                zhHans: "在 GlassKit 内编辑颜色、字体、壁纸与图标素材，只写入本机存储。",
                en: "Editing colours, fonts, wallpapers and icons inside GlassKit; everything is written to local storage."
            ),
            consequences: LocalizedText(
                zhHans: "影响仅限 GlassKit 自身的预览，不会改变微信或 QQ。误删方案需要重新创建。",
                en: "Changes only affect GlassKit's own preview, never WeChat or QQ. A deleted preset has to be recreated."
            ),
            isRecoverable: true,
            recovery: LocalizedText(
                zhHans: "从备份文件恢复，或重新创建方案。",
                en: "Restore from a backup file or recreate the preset."
            ),
            backupAdvice: LocalizedText(
                zhHans: "在「我的 → 备份与导出」生成 JSON 备份。",
                en: "Create a JSON backup in Profile → Backup & export."
            ),
            recommendedAction: LocalizedText(
                zhHans: "批量修改前先导出一份备份。",
                en: "Export a backup before bulk edits."
            )
        ),
        RiskItem(
            id: "third-party-ipa",
            level: .medium,
            category: .ipa,
            title: LocalizedText(zhHans: "导入第三方 IPA", en: "Importing a third-party IPA"),
            whatItIs: LocalizedText(
                zhHans: "导入他人提供的 IPA 进行分析，文件可能被篡改、捆绑未知动态库或替换签名。",
                en: "Importing an IPA from someone else for analysis; the file may be tampered with, bundled with unknown libraries or re-signed."
            ),
            consequences: LocalizedText(
                zhHans: "分析本身不改动文件，但后续安装或重签可能运行恶意代码，或泄露账号凭据。",
                en: "Analysis alone does not alter the file, but installing or re-signing it later may run malicious code or leak credentials."
            ),
            isRecoverable: true,
            recovery: LocalizedText(
                zhHans: "删除导入的文件与已安装应用；如果登录过账号，立即修改密码并检查登录设备。",
                en: "Delete the imported file and the installed app; if you signed in, change the password and review active sessions."
            ),
            backupAdvice: LocalizedText(
                zhHans: "保留原始 IPA 与校验值，并备份聊天记录。",
                en: "Keep the original IPA with its checksum, and back up chat history."
            ),
            recommendedAction: LocalizedText(
                zhHans: "只分析来源可信的文件，不要安装未经核验的 IPA。",
                en: "Only analyse files from a trusted source and never install an unverified IPA."
            )
        ),
        RiskItem(
            id: "third-party-plugin",
            level: .medium,
            category: .plugin,
            title: LocalizedText(zhHans: "安装第三方插件", en: "Installing third-party plugins"),
            whatItIs: LocalizedText(
                zhHans: "导入第三方插件清单，后续阶段可能涉及安装插件包。",
                en: "Importing third-party plugin manifests; later phases may involve installing plugin packages."
            ),
            consequences: LocalizedText(
                zhHans: "插件通常运行在目标应用进程内，可能读取聊天数据、注入界面或上传信息。",
                en: "Plugins usually run inside the host app's process and can read chat data, inject UI or upload information."
            ),
            isRecoverable: true,
            recovery: LocalizedText(
                zhHans: "移除插件并重装官方客户端；已被上传的数据无法收回。",
                en: "Remove the plugin and reinstall the official client; data already uploaded cannot be recalled."
            ),
            backupAdvice: LocalizedText(
                zhHans: "备份聊天记录，并记录插件版本与来源。",
                en: "Back up chats and record the plugin version and source."
            ),
            recommendedAction: LocalizedText(
                zhHans: "只使用来源可核验、带完整性信息的插件；高风险插件先在备用设备测试。",
                en: "Use plugins with a verifiable source and integrity data, and test high risk ones on a spare device."
            )
        ),
        RiskItem(
            id: "client-binary",
            level: .high,
            category: .client,
            title: LocalizedText(zhHans: "修改客户端程序", en: "Modifying the client binary"),
            whatItIs: LocalizedText(
                zhHans: "直接修改微信或 QQ 的可执行文件或其资源文件。",
                en: "Directly modifying the WeChat or QQ executable or its resources."
            ),
            consequences: LocalizedText(
                zhHans: "破坏代码签名，导致无法启动或闪退；可能触发账号风控、封号或凭据泄露；客户端更新会覆盖修改。",
                en: "Breaks code signing, causing launch failures or crashes; may trigger account risk controls, bans or credential theft. Client updates overwrite the change."
            ),
            isRecoverable: false,
            recovery: LocalizedText(
                zhHans: "重装官方客户端可以恢复应用本身，但账号处罚与数据泄露不可逆。",
                en: "Reinstalling the official client restores the app, but account penalties and data leaks are irreversible."
            ),
            backupAdvice: LocalizedText(
                zhHans: "修改前完整备份原始 IPA 与聊天记录，并保留未修改的副本。",
                en: "Fully back up the original IPA and chats, and keep an untouched copy."
            ),
            recommendedAction: LocalizedText(
                zhHans: "不要在主力账号或主力设备上修改客户端。",
                en: "Never modify the client on your primary account or primary device."
            )
        ),
        RiskItem(
            id: "re-signing",
            level: .high,
            category: .signing,
            title: LocalizedText(zhHans: "重新签名", en: "Re-signing an IPA"),
            whatItIs: LocalizedText(
                zhHans: "使用自己的证书与描述文件对 IPA 重新签名。",
                en: "Re-signing an IPA with your own certificate and provisioning profile."
            ),
            consequences: LocalizedText(
                zhHans: "签名配置错误会导致无法安装或启动即崩溃；为他人应用重签可能侵犯版权；免费账号签名 7 天过期。",
                en: "A wrong signing setup causes install failures or immediate crashes; re-signing someone else's app may infringe copyright; free account signatures expire after 7 days."
            ),
            isRecoverable: true,
            recovery: LocalizedText(
                zhHans: "修正证书与描述文件后重新签名；保留原始 IPA 以便回退。",
                en: "Fix the certificate and profile and sign again; keep the original IPA to fall back."
            ),
            backupAdvice: LocalizedText(
                zhHans: "备份原始 IPA、证书与描述文件；私钥只保存在系统 Keychain。",
                en: "Back up the original IPA, certificate and profile; keep private keys in the system Keychain only."
            ),
            recommendedAction: LocalizedText(
                zhHans: "只对自己的 IPA 使用自己的证书。",
                en: "Only sign your own IPA with your own certificate."
            )
        ),
        RiskItem(
            id: "unknown-dylib",
            level: .high,
            category: .library,
            title: LocalizedText(zhHans: "未知来源动态库", en: "Unknown dynamic libraries"),
            whatItIs: LocalizedText(
                zhHans: "加载来源不明的 .dylib 或 .framework 到目标应用。",
                en: "Loading a .dylib or .framework of unknown origin into a host app."
            ),
            consequences: LocalizedText(
                zhHans: "动态库与主应用同权限运行，可读取 Keychain、聊天记录与登录态，且难以被界面发现。",
                en: "The library runs with the host app's privileges and can read the Keychain, chats and sessions while being hard to spot in the UI."
            ),
            isRecoverable: false,
            recovery: LocalizedText(
                zhHans: "删除动态库并重装应用；已经外泄的数据无法追回。",
                en: "Remove the library and reinstall the app; leaked data cannot be recovered."
            ),
            backupAdvice: LocalizedText(
                zhHans: "安装前备份设备与聊天记录，并保留动态库文件用于溯源。",
                en: "Back up the device and chats before installing, and keep the library file for tracing."
            ),
            recommendedAction: LocalizedText(
                zhHans: "拒绝加载未签名或来源不明的动态库。",
                en: "Refuse to load unsigned or unknown libraries."
            )
        )
    ]

    static func item(id: String) -> RiskItem? {
        items.first { $0.id == id }
    }

    static func items(at level: RiskLevel) -> [RiskItem] {
        items.filter { $0.level == level }
    }

    /// A small set of high risk reminders for the home screen.
    static var highlights: [RiskItem] {
        Array(items(at: .high).prefix(2))
    }
}
