# 从 Windows 到 iPhone 的第一次构建

本文件是一份可照做的清单。目标：在没有任何 Mac 的情况下，用 Codemagic 编译出 `GlassKit-unsigned.ipa`，再用免费 Apple ID 在 Windows 上签名安装。

---

## 0. 前置条件

- GitHub 账号
- Codemagic 账号（用 GitHub 登录即可，macOS 构建有免费额度）
- Windows 上的 iTunes（或 Microsoft Store 的「Apple 设备」应用），用于给 Sideloadly 提供驱动
- 免费 Apple ID（必须开启双重认证）
- iPhone，iOS 17 或更高

---

## 1. 推到 GitHub

本目录目前不是 git 仓库，且当前机器没有安装 git。装好 Git for Windows 后：

```powershell
cd C:\Users\16844\Documents\deepseek-harness\default-workspace\GlassKit
git init
git add .
git commit -m "GlassKit phase 1"
git branch -M main
git remote add origin https://github.com/<你的账号>/GlassKit.git
git push -u origin main
```

`.gitignore` 已经排除了 `GlassKit.xcodeproj/`（由 XcodeGen 生成）、证书、描述文件和构建产物。

---

## 2. Codemagic 首次构建

1. Codemagic → **Add application** → 选 GitHub → 选 `GlassKit` 仓库。
2. 构建配置选 **Use codemagic.yaml from repository**（仓库里已有 `codemagic.yaml`）。
3. 先跑 **GlassKit · 单元测试**：
   - 这会是这个项目的第一次真实编译，编译器可能报出 1～N 个类型错误。
   - 把 `xcodebuild` 的报错原文贴回来即可，按文件与行号修。
4. 测试通过后再跑 **GlassKit · 未签名 IPA**，在 Artifacts 里下载 `GlassKit-unsigned.ipa`。

### 常见失败与对策

| 现象 | 原因 | 处理 |
|---|---|---|
| `xcodegen: command not found` | brew 安装失败 | 在脚本前加 `export HOMEBREW_NO_AUTO_UPDATE=1`，或改用 `brew install xcodegen` 重试 |
| `no iPhone simulator available` | runner 上没有 iPhone 机型 | 把脚本里的 `name.startswith('iPhone')` 改成 `iPhone` 之外的匹配，或指定 `OS=latest` |
| `cannot find 'glassEffect' in scope` | runner 的 Xcode 低于 26 | 代码已有 `#if compiler(>=6.2)` 回退，若仍报错说明 Xcode 版本判断异常；把 `xcode: latest` 改为明确版本 |
| `Signing for "GlassKit" requires a development team` | 构建参数没生效 | 确认命令里保留了 `CODE_SIGNING_ALLOWED=NO` 与 `CODE_SIGNING_REQUIRED=NO` |
| 单元测试 `TEST_HOST` 相关错误 | XcodeGen 生成的 test host 路径不匹配 | 在 `project.yml` 里把 `TEST_HOST` 改成 `$(BUILT_PRODUCTS_DIR)/GlassKit.app/GlassKit`（当前已是该值） |

---

## 3. Windows 上签名安装

1. 安装 iTunes（Apple 官网版）或 Microsoft Store 的「Apple 设备」。
2. 安装 [Sideloadly](https://sideloadly.io/)。
3. iPhone 用数据线连接，信任此电脑；iOS 16+ 还要在 **设置 → 隐私与安全性 → 开发者模式** 打开并重启。
4. Sideloadly 里选择 `GlassKit-unsigned.ipa`，Apple ID 填你的免费账号，点 Start。
5. 首次安装后到 **设置 → 通用 → VPN 与设备管理** 里信任你的开发者证书。

### 免费账号的硬限制

- 证书 **7 天**过期，到期重新用 Sideloadly 覆盖安装（保留数据）。
- 同一设备同时最多 **3 个**自签应用。
- 每 7 天大约能新建 **10 个** App ID。
- 不支持 Push、CloudKit、App Groups、iCloud 等能力；GlassKit 第一阶段没有使用这些能力，所以可以安装。
- 应用名旁边会显示开发者账号，属正常现象。

---

## 4. 之后每次改动

```
改代码 → git push → Codemagic 自动/手动构建 → 下载新 IPA → Sideloadly 覆盖安装
```

第一次编译通过后，建议在 Codemagic 里打开该分支的自动构建，这样每次 push 都会跑测试并产出新的未签名 IPA。
