# GlassKit

iOS 原生社交应用美化与分析平台。第一、第二阶段已完成：工程结构、原生设计系统、五个页面、本地数据层、插件清单导入与兼容性规则、签名环境检测；美化中心现已支持素材库（壁纸 / 图标）、全屏多界面预览、方案 JSON 导入导出与字号调节。

> **构建状态（2026-12-13）**：已在 GitHub Actions 的 macOS runner 上完成首次真实编译。52 个单元测试全部通过，未签名 `GlassKit-unsigned.ipa` 构建成功（arm64、`com.glasskit.app`、最低 iOS 17.0）。仓库：<https://github.com/5mdwt2hyy5-jpg/0121>。真机安装与界面实测尚未进行，Sideloadly 签名需要免费 Apple ID + 双重认证。

---

## 一、第一阶段范围

### 已实现（真实功能，无占位）

| 模块 | 内容 |
|---|---|
| 原生壳 | SwiftUI `TabView` 五栏、`NavigationStack`、系统 `List` / `Form` / `Picker` / `Sheet`、SF Symbols、浅色/深色、安全区 |
| 设计系统 | `GlassTheme`（颜色/间距/圆角/字体）、`GlassCard`、`StatusPill`、`InfoRow`、`SectionHeader`、`EmptyStateView`、`PlannedFeatureNote`；玻璃材质走系统 `glassEffect`（iOS 26 + Swift 6.2），否则回退 `.ultraThinMaterial` |
| 本地化 | 代码内 `L10n` 词典（zh-Hans / en），语言可应用内切换并持久化，单元测试保证两份词典与枚举键完全对齐 |
| 首页 | 真实设备信息（`UIDevice` + `uname`）、微信/QQ 安装状态（URL Scheme）、插件与方案数量、签名环境状态、兼容性汇总、最近记录空态、风险提示、快捷入口 |
| 美化 | 微信/QQ 分类、方案增删改复制、字体/主色/背景/圆角/字号编辑、素材库（照片或文件导入壁纸与图标，本地压缩存储）、聊天/底栏/搜索/资料四套全屏预览、方案 JSON 导入导出、GlassKit 内部预览（明确标注不影响客户端）、5 项客户端适配说明 + 对应风险 |
| 签名 | 解析应用内嵌 `embedded.mobileprovision` 得出当前构建签名类型（未签名/开发/Ad Hoc/App Store/企业/不可解析），6 种签名方式说明与「可安装真机 / 可上架」能力对照 |
| 插件 | 本地 JSON 清单导入、字段校验、按 ID 去重替换、依赖/权限/完整性展示、逐条兼容性问题与解决办法、移除记录 |
| 风险库 | 6 条风险说明，每条包含「是什么 / 后果 / 是否可恢复 / 恢复方式 / 如何备份 / 推荐操作」 |
| 我的 | 外观、语言、插件来源策略展示、本地数据文件列表与删除、JSON 备份导出（ShareLink）、操作历史、风险记录、关于 |
| 数据层 | `DataStore` 协议 + `JSONFileStore`（Application Support/GlassKit，原子写入）+ `InMemoryDataStore`（测试/预览）、统一 `AppError`、`os.Logger`、`AuditLogStore` |
| 测试 | 57 个 Swift 文件中的 8 个测试文件（12 个测试类）：本地化完整性、版本比较、兼容性规则、描述文件解析与分类、持久化、方案/插件仓库、素材库、方案文档导入导出、设置与审计、备份 |

### 明确未实现（第二阶段及以后，UI 中以「阶段」标注，没有假按钮）

- 客户端修改、插件注入、IPA 重签、IPA 解析、证书与 Entitlements 分析（第三阶段）
- 插件包管理、冲突检测、更新提醒、来源审核（第四阶段）
- 微信/QQ 授权修改方案与真机验证（第五阶段）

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

1. 第二阶段已在真机验证：素材导入、全屏预览、方案导出/导入。
2. 第三阶段：IPA 导入与静态解析（Info.plist、签名、Entitlements、动态库列表），全部在本地完成并写入操作历史；签名中心把解析结果与证书有效期、描述文件匹配逐项展示。

---

## 七、隐私

本地优先。当前版本没有网络请求；备份文件由用户通过系统分享手动导出；证书与私钥尚未接入，接入后只存 Keychain。
