# GlassKit

iOS 原生第三方 App 美化与分析平台。美化对象是用户手机里的微信、QQ、抖音，而不是 GlassKit 自己：每个 App 有独立适配器、独立主题与独立能力表。已完成的模块包括原生设计系统与五个页面、本地数据层、插件清单与插件包管理、兼容性与依赖分析、签名环境检测、IPA 静态诊断、主题工坊（颜色/圆角/字号/透明度/毛玻璃/壁纸/图标、实时预览、撤销重做、图片取色、导入导出）、适配评估与人工验证记录。

> **构建状态（2026-12-13）**：第一至第六阶段以及第三方 App 美化重构均已通过构建。114 个单元测试 0 失败，未签名 `GlassKit-unsigned.ipa` 构建成功（arm64、`com.glasskit.app`、iOS 17.0+、2.4.0），并已确认 `PrivacyInfo.xcprivacy` 随包分发。仓库：<https://github.com/5mdwt2hyy5-jpg/0121>

---

## 一、第一阶段范围

### 已实现（真实功能，无占位）

| 模块 | 内容 |
|---|---|
| 原生壳 | SwiftUI `TabView` 五栏、`NavigationStack`、系统 `List` / `Form` / `Picker` / `Sheet`、SF Symbols、浅色/深色、安全区 |
| 设计系统 | `GlassTheme`（颜色/间距/圆角/字体）、`GlassCard`、`StatusPill`、`InfoRow`、`SectionHeader`、`EmptyStateView`、`PlannedFeatureNote`；玻璃材质走系统 `glassEffect`（iOS 26 + Swift 6.2），否则回退 `.ultraThinMaterial` |
| 本地化 | 代码内 `L10n` 词典（zh-Hans / en），语言可应用内切换并持久化，单元测试保证两份词典与枚举键完全对齐 |
| 首页 | 真实设备信息（`UIDevice` + `uname`）、微信/QQ 安装状态（URL Scheme）、插件与方案数量、签名环境状态、兼容性汇总、最近记录空态、风险提示、快捷入口 |
| 美化（第三方 App） | 目标为微信 / QQ / 抖音，每个 App 独立主题；`WeChatAdapter` / `QQAdapter` / `DouyinAdapter` 各自声明支持的能力与生效条件（插件 / 重签名 / 不支持），编辑器只为支持项生成控件，不支持项明确列出；颜色（主色、辅助色、导航、背景、气泡、字体）、圆角、字号、透明度、间距、毛玻璃、气泡/按钮样式、壁纸与图标；实时预览、撤销/重做、收藏、图片取色、导入导出主题 |
| 第三方适配 | 每个适配器独立能力表与 `capability` 标识（如 `wechat.appearance`、`douyin.background`）；能力清单里不存在的项目不会出现开关；生效条件与关联 IPA 分析在「适配与验证」中逐项列出 |
| 签名 | 解析应用内嵌 `embedded.mobileprovision` 得出当前构建签名类型；导入 IPA 后在本机做 12 项静态诊断：容器完整性、Info.plist、代码签名、描述文件、有效期、Bundle ID 匹配、Team ID、证书有效期、Entitlements / App Groups / Keychain、加密状态、动态库、系统兼容；每项含结论、缺失内容、原因、解决方式与风险；6 种签名方式说明与「可装真机/可上架」对照 |
| 插件 | 清单与 `.glassplugin` 包导入、sha256 摘要校验（不一致直接拒绝）、包文件列表/导出/删除、依赖图（缺失、版本过低、依赖环、被依赖方向）、清单声明的互斥冲突、按客户端筛选、离线更新索引（可更新与已撤回标记）、移除前提示依赖它的插件 |
| 适配与验证 | 运行环境探测（越狱迹象、`DYLD_INSERT_LIBRARIES`、注入工具 scheme、GlassKit 自身签名类型）、按方案生成五类界面的能力覆盖矩阵（依据插件清单声明的 `wechat.chat` / `qq.tabBar` 等标识）、风险确认后导出适配方案 JSON、手动记录客户端验证结果并明确标注「非自动检测」 |
| 风险库 | 6 条风险说明，每条包含「是什么 / 后果 / 是否可恢复 / 恢复方式 / 如何备份 / 推荐操作」 |
| 我的 | 外观、语言、插件来源策略展示、本地数据文件列表与删除、JSON 备份导出（ShareLink）、操作历史、风险记录、关于 |
| 数据层 | `DataStore` 协议 + `JSONFileStore`（Application Support/GlassKit，原子写入）+ `InMemoryDataStore`（测试/预览）、统一 `AppError`、`os.Logger`、`AuditLogStore` |
| 测试 | 88 个 Swift 文件中的 16 个测试文件（26 个测试类）：本地化完整性、版本比较、兼容性规则、描述文件解析与分类、持久化、方案/插件仓库、素材库、方案文档、ZIP/DEFLATE、Mach-O、证书 DER、IPA 端到端分析、插件包完整性、依赖图、更新索引、运行环境探针、适配矩阵、验证记录、第三方适配器能力表、主题迁移、颜色工具、隐私清单、设置与审计、备份 |
| 发布准备 | `PrivacyInfo.xcprivacy`（无跟踪、无数据收集、声明 FileTimestamp `C617.1`）、版本 1.0.0、隐私/安全/发布三份文档、App Store 元数据草案与审核备注 |

### 明确未实现

- **修改微信/QQ/抖音客户端本身**：GlassKit 不修改、不注入、不重签客户端；主题只保存配置，实际生效必须由受支持的插件或修改版客户端完成，并由你在受控环境中操作
- **仅配置即可生效的美化项**：当前不存在；所有真实生效路径都需要插件或重签名，UI 中已按能力逐项标注
- IPA 重签：不在计划内
- 在线插件市场与网络索引：不做；更新索引只能由用户从本地文件导入，GlassKit 不联网、也无法验证索引作者

---

## 二、目录结构

```
GlassKit/
├── project.yml                 # XcodeGen 工程定义（不提交 .xcodeproj）
├── codemagic.yaml              # 云端 macOS 构建：单元测试 + 未签名 IPA
├── docs/CLOUD-BUILD.md         # Windows → GitHub → Codemagic → Sideloadly 全流程
├── Samples/
│   └── example-plugin-manifest.json
├── GlassKit/
│   ├── App/                    # 入口、TabView、依赖容器、路由
│   ├── Core/
│   │   ├── Audit/              # 操作历史
│   │   ├── Backup/             # JSON 备份
│   │   ├── DesignSystem/       # 主题、玻璃材质、组件
│   │   ├── Device/             # 设备信息、已安装应用检测
│   │   ├── Errors/
│   │   ├── Localization/       # AppLanguage、L10n、LocalizedText
│   │   ├── Logging/
│   │   ├── Persistence/        # DataStore 协议与实现
│   │   ├── Settings/
│   │   ├── Signing/            # mobileprovision 解析
│   │   └── Utilities/
│   ├── Engines/                # Beauty / Compatibility / Plugins / Risk / Signing
│   ├── Features/               # Home / Beauty / Signing / Plugins / Profile / Risk
│   ├── Models/
│   └── Resources/              # Assets.xcassets、生成的 Info.plist
└── GlassKitTests/
```

架构：MVVM + 协议 + 构造注入（`AppContainer` 统一创建，`environment` 下发）。数据模型全部 `Codable`，仓库先落盘再改内存，写失败不会让 UI 与磁盘不一致。

---

## 三、构建

### 方式 A：GitHub Actions（推荐，不需要注册第二个平台）

仓库里已有 `.github/workflows/ios.yml`，推到 GitHub 后自动运行两个 job：

- `Unit tests (simulator)`：安装 XcodeGen → 生成工程 → 在可用的 iPhone 模拟器跑测试，上传 `.xcresult`。
- `Unsigned IPA (Sideloadly)`：`CODE_SIGNING_ALLOWED=NO` 编译 iphoneos Release → 打包 `GlassKit-unsigned.ipa` 并作为 artifact 上传。

在 Actions 页面打开对应 run，页面底部 Artifacts 下载 `GlassKit-unsigned-ipa`，然后回到 Windows 用 Sideloadly 签名安装。私有仓库的 macOS 分钟数按 10 倍折算（免费额度约 2000 分钟/月 → 约 200 分钟 macOS）。

### 方式 B：Codemagic（可选，需要注册）

`codemagic.yaml` 提供同样的两条工作流；Codemagic → Add application → 选仓库 → 使用仓库内 YAML 即可。

### 方式 C：本地 macOS

```bash
brew install xcodegen
xcodegen generate
open GlassKit.xcodeproj
```

真机调试时在 Xcode 的 Signing & Capabilities 里选择自己的 Team，Bundle Identifier 改成你自己的（默认 `com.glasskit.app`，也可在 `project.yml` 的 `PRODUCT_BUNDLE_IDENTIFIER` 修改）。

### 工具链要求

- Xcode 15+（部署目标 iOS 17.0）
- 如果使用 iOS 26 Liquid Glass 分支：Xcode 26 / Swift 6.2+。低于该版本会自动走 `.ultraThinMaterial` 回退，项目仍可编译。
- `codemagic.yaml` 使用 `xcode: latest`，若团队固定版本请改为具体版本号。
- GitHub Actions 使用 `macos-latest`，同样保留回退分支。

---

## 四、测试

```bash
xcodebuild test -project GlassKit.xcodeproj -scheme GlassKit \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

覆盖重点：

- `L10nTests`：每个键在中英文表中都存在且非空，键集合完全一致（防止 UI 出现裸键名）
- `CompatibilityEngineTests`：系统版本过低、缺少依赖、依赖版本过低、客户端版本不可读（必须警告而不是「兼容」）、高风险与权限声明警告、多客户端问题 ID 唯一
- `SigningEnvironmentInspectorTests`：企业/开发/Ad Hoc/App Store 分类，CMS 包裹的 XML plist 提取
- `StoreTests` / `PersistenceTests` / `SettingsAndAuditTests` / `BackupServiceTests`：落盘往返、名称裁剪、去重替换、审计顺序、备份内容

---

## 五、诚实性约束（写进代码的规则）

1. 首页的设备信息只来自 `UIDevice` / `uname`；微信、QQ 只报告「是否安装」，版本号明确显示「系统限制，无法读取」。
2. 兼容性引擎在拿不到客户端版本时输出 warning，不会输出 compatible。
3. 签名类型只从内嵌描述文件推断；免费与付费开发签名不可区分时，直接说明「无法区分」，不猜测。
4. 美化页所有效果都标注「GlassKit 预览，不会修改微信或 QQ」。
5. 未实现的阶段项用 `PlannedFeatureNote` 展示，不可点击，没有假按钮、假检测、假插件列表。
6. 不伪造 Apple 签名、不绕过代码签名、不虚构权限。

---

## 六、下一阶段建议顺序

1. 第六阶段已完成：隐私清单、隐私/安全/发布文档、版本 1.0.0、发布检查清单。
2. 上架仍缺：付费开发者账号、隐私政策与支持页面托管、真机截图、TestFlight 内测。
3. 若将来真要支持客户端修改，应先定义「受支持方案」的边界与回滚流程，并保持原始文件与操作记录不可篡改。

---

## 七、隐私

本地优先，当前版本**没有任何网络请求**，没有第三方 SDK，没有账号体系。

- 隐私清单：`PrivacyInfo.xcprivacy` 随包分发，`NSPrivacyTracking = false`，不收集任何数据类型；仅声明 FileTimestamp `C617.1`。
- 完整数据清单与删除方式：[docs/PRIVACY.md](docs/PRIVACY.md)
- 威胁模型与已知限制：[docs/SECURITY.md](docs/SECURITY.md)
- 上架材料与审核备注：[docs/RELEASE.md](docs/RELEASE.md)
- **自动构建、IPA 校验与爱思签名安装流程：[docs/BUILD.md](docs/BUILD.md)**
- 备份只包含设置、方案、插件清单与操作历史，不含素材图片、插件包、IPA 副本或证书私钥。
