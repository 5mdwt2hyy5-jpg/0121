# 构建与安装（Windows + 爱思助手）

> 目标：改代码 → GitHub Actions 自动编译与校验 → 下载标准未签名 IPA → 爱思用你自己的免费 Apple ID 签名安装。

## 1. 整条流水线

```
git push
   │
   ├─ Unit tests (simulator)         114 项测试，失败即停
   │
   └─ Unsigned IPA
        xcodegen generate
        xcodebuild Release (iphoneos, 不签名)
        zip Payload → GlassKit-unsigned.ipa
        verify_ipa.py ── 结构 / Bundle ID / 版本 / Build / 资源 / CRC / SHA-256
        上传 artifact：IPA + ipa-report.txt
   │
   ▼
Windows: scripts\fetch-latest-ipa.ps1
   下载最新成功 artifact → 本地再校验 → 复制到桌面
   │
   ▼
爱思助手 → IPA 签名（复用已保存的 Apple ID）→ 安装
```

每次 push 到 `main` 自动触发；也可在 Actions 页面手动 `Run workflow`。

## 2. 应用身份与版本策略

| 项目 | 值 | 说明 |
|---|---|---|
| Bundle ID | `com.glasskit.app` | 固定，CI 会校验；改它会导致本地数据丢失 |
| 应用名 | `GlassKit` | 固定 |
| Marketing Version | `project.yml` 的 `MARKETING_VERSION`（当前 1.0.3） | 只在发布功能时手动改 |
| Build Number | GitHub Actions `GITHUB_RUN_NUMBER` | **每次构建自动递增**，CI 写入 IPA，不修改源码 |
| 最低系统 | iOS 17.0 | 校验脚本会检查 |

**为什么这样能保留数据**：iOS/爱思覆盖安装以 Bundle ID 为身份。只要 Bundle ID 不变、Build Number 变大，覆盖安装会替换 App 而保留 `Application Support` 与 `UserDefaults`。**不要卸载旧版再装**，卸载会清数据。

## 3. IPA 校验内容

CI 与本地脚本使用同一个 `scripts/verify_ipa.py`：

- ZIP 可读、CRC 无损坏、无绝对路径 / `..` 穿越；
- `Payload/` 下只有一个 `.app`，路径为 `Payload/GlassKit.app`；
- `Info.plist` 可解析，`CFBundleIdentifier == com.glasskit.app`；
- `CFBundleShortVersionString` 等于 `project.yml` 的 MARKETING_VERSION；
- `CFBundleVersion` 等于本次 run number；
- `CFBundleExecutable` 指向真实可执行文件且大小合理；
- 必须包含 `Assets.car`、`PrivacyInfo.xcprivacy`、至少一个 `AppIcon*.png`；
- 最低 iOS ≥ 17.0；
- **确认没有 `_CodeSignature/` 与 `embedded.mobileprovision`**——它是给爱思签名的未签名包，报告会明确写 `unsigned as expected`，不会伪造成“已签名”；
- 输出 SHA-256、体积、条目数。

失败时 CI 直接红叉，Actions 日志里显示具体 `[fail]` 行；本地脚本会打印同样的报告并中止。

## 4. 在 Windows 上取包

前置：安装 GitHub CLI 并登录（只登录 GitHub，与 Apple ID 无关）：

```powershell
gh auth login
```

然后：

```powershell
cd C:\path\to\GlassKit
powershell -ExecutionPolicy Bypass -File scripts\fetch-latest-ipa.ps1
```

脚本会：

1. 找最近一次成功构建；
2. 下载 `GlassKit-unsigned-ipa`；
3. 校验 Bundle ID / 版本 / Build / 资源；
4. 复制为桌面 `GlassKit-<版本>-<Build>-unsigned.ipa`；
5. 同时更新 `dist\GlassKit-unsigned.ipa`，报告写到桌面 `GlassKit-ipa-report.txt`。

也可以手动：Actions → 最新成功 run → Artifacts → `GlassKit-unsigned-ipa`。

## 5. 爱思签名与安装

1. 手机插线、解锁、信任电脑。
2. 爱思助手 → 工具箱 → IPA 签名。
3. 选择桌面上的 `GlassKit-<版本>-<Build>-unsigned.ipa`。
4. 选择你**已经保存过的 Apple ID**（免费账号即可），必要时输入密码/验证码——这一步只在爱思里完成。
5. 开始签名 → 安装到设备。
6. 首次打开：设置 → 通用 → VPN 与设备管理 → 信任；iOS 16+ 开启开发者模式。

免费 Apple ID 的限制：证书 7 天、最多 3 个自签 App。到期后重新签名安装即可，**覆盖安装**仍然保留数据。

## 6. 签名边界（不做的事）

- 仓库、CI 日志、脚本中**没有** Apple ID、密码、验证码、p12、mobileprovision 或任何密钥。
- 构建阶段 `CODE_SIGNING_ALLOWED=NO`，不加 Entitlements、不注入描述文件、不伪造签名状态。
- 不绕过 Apple 的签名验证；不提供“免签安装”。
- 爱思是否记住账号由爱思自身管理，GlassKit 不读取也不保存。

## 7. 版本升级

- **每次构建**：Build Number 自动 +1（run number），无需改文件。
- **功能发布**：手动把 `project.yml` 的 `MARKETING_VERSION` 改成新版本，并同步 `GlassKitTests/ReleaseReadinessTests.swift` 的断言（CI 会用 project.yml 校验 IPA）。
- 不要改 `PRODUCT_BUNDLE_IDENTIFIER`。

## 8. 常见问题

| 现象 | 原因 / 处理 |
|---|---|
| Actions 15 分钟后 `job was not acquired by Runner` | GitHub macOS 容量问题。工作流已切到 `macos-15-intel` 并直接用 XcodeGen release zip，不再依赖 Homebrew。稍后重跑即可。 |
| `xcodegen: command not found` | 工作流会自动下载；本地不需要 XcodeGen。 |
| IPA 校验 `bundle id ... != com.glasskit.app` | 有人改了 project.yml，恢复固定值。 |
| 校验 `build ... != N` | artifact 不是最新 run，重新取包。 |
| 爱思签名失败 | 免费 ID 达上限 / 证书 7 天过期 / 设备未信任。按爱思提示重试，与本仓库构建无关。 |
| 安装后数据没了 | 一定发生了“卸载”而不是覆盖安装；Bundle ID 未变时覆盖安装不会清数据。 |

## 9. 本机构建（可选，需要 macOS）

```bash
xcodegen generate
xcodebuild -project GlassKit.xcodeproj -scheme GlassKit -configuration Release -sdk iphoneos \
  CODE_SIGNING_ALLOWED=NO MARKETING_VERSION=1.0.3 CURRENT_PROJECT_VERSION=1
python3 scripts/verify_ipa.py --ipa build/GlassKit-unsigned.ipa --expected-version 1.0.3
```

Windows 上没有 Xcode，无法本地编译；CI 是唯一构建路径。
