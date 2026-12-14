# GlassKit 发布准备

## 1. 当前状态

- 代码：GitHub `5mdwt2hyy5-jpg/0121`，主分支每次 push 自动构建。
- 构建：GitHub Actions 产出**未签名** `GlassKit-unsigned.ipa`（arm64，`com.glasskit.app`，iOS 17.0+）。
- 真机：通过 Sideloadly + 免费 Apple ID 安装，7 天需重签。
- 版本：`MARKETING_VERSION = 1.3.1`，`CURRENT_PROJECT_VERSION = 10`。

## 2. 上架硬性条件

| 条件 | 现状 |
|---|---|
| Apple Developer Program（99 美元/年） | **缺**，没有它无法提交 App Store |
| 隐私政策 URL（可公开访问） | 文案已写（`docs/PRIVACY.md`），**缺托管** |
| 支持 URL | **缺**，可用 GitHub 仓库 Issues 页面占位 |
| App 图标 1024×1024 | 已有（`Assets.xcassets/AppIcon`） |
| 截图（6.9" / 6.5" / 5.5"） | 需真机截图 |
| 隐私清单 `PrivacyInfo.xcprivacy` | 已加入并在 CI 校验 |
| 出口合规 | `ITSAppUsesNonExemptEncryption = false`（仅标准哈希，无自定义加密） |

## 3. 元数据草案

**名称**：GlassKit
**副标题**：本地优先的社交美化与诊断工具
**类别**：工具（Utilities）
**年龄分级建议**：17+（内容涉及客户端修改、账号风险与安全讨论；不含成人内容）
**关键词**：美化,主题,插件,IPA,签名,诊断,微信,QQ,抖音

**描述（中文草稿）**

> GlassKit 是一个本地优先的 iOS 分析与美化工具。
>
> · 为微信、QQ 设计配色、字体、圆角与壁纸方案，并在 GlassKit 内预览效果
> · 导入 IPA 做只读静态诊断：Info.plist、代码签名、描述文件、证书有效期、Entitlements 与动态库
> · 导入插件清单与 `.glassplugin` 包，校验 sha256 摘要，检查依赖、冲突与版本兼容
> · 记录运行环境与手动验证结果，导出适配方案
>
> GlassKit 不修改、不注入、不重签微信或 QQ，也不会把你的文件上传到任何服务器。所有分析都在设备本地完成。

**描述（English draft）**

> GlassKit is a local-first iOS analysis and theming toolkit.
>
> · Design colour, type, radius and wallpaper presets for WeChat, QQ and Douyin, previewed inside GlassKit
> · Import an IPA for read-only static diagnostics: Info.plist, code signature, provisioning profile, certificate validity, entitlements and dynamic libraries
> · Import plugin manifests and `.glassplugin` packages with sha256 verification, dependency, conflict and compatibility checks
> · Record runtime environment and manual verification results, export an adaptation plan
>
> GlassKit never modifies, injects into or re-signs WeChat or QQ, and never uploads your files. All analysis happens on device.

## 4. 审核备注（提交时填写）

> GlassKit is a local analysis and design tool. It does not modify, patch, inject into or re-sign any third-party app. It has no network access and contains no third-party SDKs.
>
> - IPA analysis is read-only: the archive is parsed in memory, files are never executed, and the user can delete the retained copy at any time.
> - Plugin "packages" are stored as files with a sha256 check; GlassKit never loads or runs them.
> - The adaptation screen reports environment facts and user-entered verification notes; it does not perform client modification.
> - All data stays in the app sandbox; export only happens through the system share sheet at the user's request.

## 5. 签名与上传（拿到付费账号后）

1. 在 Xcode 中选择 Team，Bundle Identifier 改为自己的（默认 `com.glasskit.app`）。
2. `xcodegen generate` → `xcodebuild archive` → `xcodebuild -exportArchive` 使用 App Store 分发描述文件。
3. 用 Transporter 或 `xcrun altool` 上传到 App Store Connect。
4. TestFlight 内测通过后再提交审核。

> 免费 Apple ID 只能本机 7 天签名，**不能**上架；付费账号才能创建分发证书。

## 6. 测试矩阵（发布前）

| 设备 | 系统 | 必测项 |
|---|---|---|
| iPhone 17 / 16 / 15 | iOS 26 / 18 / 17 | 五个 Tab、深色模式、素材导入、全屏预览、IPA 导入、插件包导入、适配页 |
| 小屏（SE 类） | 最低支持版本 | 布局不截断、长文本换行 |
| 无越狱真机 | 最新 | 环境探测显示「未发现可注入环境」 |
| 有越狱设备（可选） | — | 探测显示路径/dylib，结论仍为「可行性」 |

## 7. 发布检查清单

- [ ] 付费开发者账号与 Team ID
- [ ] 隐私政策与支持页面托管，URL 填入 App Store Connect
- [ ] 6.9" / 6.5" / 5.5" 截图
- [ ] 年龄分级问卷（建议 17+）
- [ ] 出口合规问卷（无自定义加密）
- [ ] `PrivacyInfo.xcprivacy` 随包上传并在 App Store Connect 显示
- [ ] TestFlight 内测至少一轮
- [ ] 审核备注按第 4 节填写
- [ ] 版本号与构建号递增
