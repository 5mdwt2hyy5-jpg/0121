# 从 Windows 到 iPhone：最短路径

> **当前状态**：仓库已就绪（<https://github.com/5mdwt2hyy5-jpg/0121>），首次构建已通过：52 个测试通过，`GlassKit-unsigned.ipa` 已产出。后续只需 `git push`，Actions 会自动重新编译。剩下的一步是第 4 节：在本机用 Sideloadly 签名安装。

目标：在 Windows 上，用 GitHub Actions 的 macOS runner 编译出 `GlassKit-unsigned.ipa`，再用免费 Apple ID 在本机签名安装。

> 关于账号安全：本文里的每一次登录都由你本人在浏览器/应用里完成。不要把自己的 Apple ID 密码发给任何人（包括 AI），也不要把密码写进代码、脚本或仓库。

---

## 0. 前置条件

- GitHub 账号（没有就注册一个，免费）
- 本机已安装 Git（本机已由助手安装 Git 2.56）
- iTunes 或 Microsoft Store 的「Apple 设备」（给 Sideloadly 提供驱动）
- 免费 Apple ID（需开启双重认证）
- iPhone，iOS 17 或更高

---

## 1. 在 GitHub 创建一个空仓库

浏览器打开 <https://github.com/new>：

- Repository name：`GlassKit`
- 选 **Private**（推荐）或 Public
- **不要**勾选 README / .gitignore / license（保持空仓库）

创建后页面会显示仓库地址，例如 `https://github.com/<你的账号>/GlassKit.git`。

---

## 2. 把本地代码推上去（只需你登录一次）

本目录已经是 git 仓库，第一次提交已完成。只需要添加远程地址并推送：

```powershell
cd C:\Users\16844\Documents\deepseek-harness\default-workspace\GlassKit

git remote add origin https://github.com/<你的账号>/GlassKit.git
git push -u origin main
```

推送时会出现浏览器登录窗口（Git Credential Manager），**由你本人**登录 GitHub 并授权即可。之后不需要再输入密码。

> 如果提示 `remote origin already exists`，先执行 `git remote set-url origin <地址>`。

---

## 3. GitHub Actions 自动编译

推送成功后，打开仓库的 **Actions** 标签：

1. `iOS Build` 会立即开始运行。
2. 两个 job：
   - `Unit tests (simulator)` —— 第一次真实编译 + 单元测试
   - `Unsigned IPA (Sideloadly)` —— 编译并打包 ipa
3. 任一 job 失败时，点进去看红色步骤的日志，把报错贴回给助手。
4. 成功后在该次 run 页面底部 **Artifacts** 下载 `GlassKit-unsigned-ipa`（zip，解压出 `.ipa`）。

私有仓库的免费额度：2000 分钟/月，macOS 按 10 倍计费，也就是约 200 分钟 macOS，够跑很多次。

### 常见失败与对策

| 现象 | 原因 | 处理 |
|---|---|---|
| `xcodegen: command not found` | brew 安装失败 | 重跑 job；或把安装步骤换成 `brew install xcodegen` 单独一步 |
| `no iPhone simulator available` | runner 镜像里没有 iPhone 设备 | 把选择脚本改成匹配 `iPhone` 之外的前缀，或指定 `OS=latest` |
| `cannot find 'glassEffect' in scope` | runner 的 Xcode 低于 26 但 `compiler(>=6.2)` 判断为真 | 把 `macos-latest` 固定为带 Xcode 26 的镜像，或临时删掉该分支只用材质回退 |
| `Signing for "GlassKit" requires a development team` | 签名参数没生效 | 确认命令保留 `CODE_SIGNING_ALLOWED=NO` 与 `CODE_SIGNING_REQUIRED=NO` |
| 测试 `TEST_HOST` 找不到 | XcodeGen 生成的宿主路径不匹配 | 改 `project.yml` 的 `TEST_HOST` 为 `$(BUILT_PRODUCTS_DIR)/GlassKit.app/GlassKit`（当前已是该值） |

---

## 4. 在 Windows 上签名安装（密码只在 Sideloadly 里输入）

1. 安装 iTunes（Apple 官网版）或 Microsoft Store 的「Apple 设备」。
2. 安装 [Sideloadly](https://sideloadly.io/)。
3. iPhone 用数据线连接并「信任此电脑」；iOS 16+ 到 **设置 → 隐私与安全性 → 开发者模式** 打开并重启。
4. 打开 Sideloadly，选择 `GlassKit-unsigned.ipa`，Apple ID 填你的账号，点 Start。
5. 弹出双重认证时，在 iPhone 上确认并输入验证码。
6. 安装完成后到 **设置 → 通用 → VPN 与设备管理** 信任你的开发者证书。

### 免费账号的硬限制

- 证书 **7 天**过期，到期用 Sideloadly 覆盖安装（保留数据）。
- 同一设备同时最多 **3 个**自签应用。
- 每 7 天大约能新建 **10 个** App ID。
- 不支持 Push、CloudKit、App Groups、iCloud 等能力；GlassKit 第一阶段没有使用这些能力。

---

## 5. 之后每次改动

```
改代码 → git push → Actions 自动编译 → 下载新 IPA → Sideloadly 覆盖安装
```
