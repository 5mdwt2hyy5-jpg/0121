# 远程签名（macOS GitHub Actions）

GlassKit 本身运行在 iOS 沙盒里，**不能签名**。这个工作流让你在 GitHub 的 macOS 机器上，用你自己的 `.p12` 证书和 `.mobileprovision` 描述文件给未签名 IPA 重签。

> 如果你一直用爱思助手签名，可以完全忽略这个工作流；爱思仍然是默认方式。

## 需要准备

1. 一个能覆盖 `com.glasskit.app` 的 **描述文件**（`.mobileprovision`）。
2. 对应的 **签名证书与私钥**（`.p12`）及其密码。
3. `Team ID`（描述文件 `application-identifier` 的前缀）。

免费 Apple ID 也能生成证书和描述文件，但通常需要 Mac + Xcode 或能在开发者后台创建；只靠爱思助手一般拿不到可导出的 `.p12`。拿不到就继续用爱思。

**不要准备 Apple ID 密码**：工作流不需要，也不接受它。

## 配置 Secrets（仓库 Settings → Secrets and variables → Actions）

| Secret | 内容 |
|---|---|
| `IOS_P12_BASE64` | `cert.p12` 的 Base64 |
| `IOS_P12_PASSWORD` | p12 密码 |
| `IOS_PROVISIONING_PROFILE_BASE64` | `.mobileprovision` 的 Base64 |
| `IOS_TEAM_ID` | 10 位 Team ID |

Windows 生成 Base64：

```powershell
$b = [Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\cert.p12"))
$b | gh secret set IOS_P12_BASE64 -R 5mdwt2hyy5-jpg/0121
gh secret set IOS_P12_PASSWORD -R 5mdwt2hyy5-jpg/0121
$p = [Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\profile.mobileprovision"))
$p | gh secret set IOS_PROVISIONING_PROFILE_BASE64 -R 5mdwt2hyy5-jpg/0121
gh secret set IOS_TEAM_ID -R 5mdwt2hyy5-jpg/0121
```

Secrets 只在这次运行的临时 keychain 中使用，结束后删除 keychain；工作流不会打印密码或私钥。

## 触发

先拿到包含未签名 IPA 的 run id（Actions 页面 URL），然后：

```powershell
gh workflow run sign-ipa.yml -R 5mdwt2hyy5-jpg/0121 -f run_id=<整数 run id>
gh run list -R 5mdwt2hyy5-jpg/0121 --workflow sign-ipa.yml -L 1
```

成功后下载：

```powershell
gh run download <sign run id> -R 5mdwt2hyy5-jpg/0121 -n GlassKit-signed-ipa -D signed
```

得到 `GlassKit-signed.ipa` 和 `signed-report.txt`（包含签名身份、Team、校验值）。

## 工作流实际做了什么

1. 校验四个 secrets 是否存在，缺一个就失败，不会假签。
2. 下载指定 run 的 `GlassKit-unsigned-ipa`。
3. 导入 p12 到临时 keychain；解码描述文件，检查 `application-identifier` 是否匹配 `Team.com.glasskit.app`。
4. 用描述文件里的 Entitlements 给 App 及嵌套 framework/dylib/appex 签名。
5. `codesign --verify --deep --strict` 验证。
6. 重新打包并再次解包验证，上传 `GlassKit-signed-ipa`。
7. 无论成功失败，最后删除临时 keychain 与 p12。

## 限制与安全边界

- **不更改** App ID、Bundle ID 或 Entitlements；Entitlements 完全来自你的描述文件。导入普通证书不会凭空获得 App Groups 或目标 App 的权限。
- 免费 Apple ID 的证书/描述文件 7 天过期；过期后重新跑签名。
- 签名的是 **GlassKit 自身**（`com.glasskit.app`），不是微信/QQ/抖音；也不处理其他 App 的签名。
- 目标 App 的签名/重签仍不在 GlassKit 范围内。
- 工作流只接收 `.p12` 与 `.mobileprovision`，不接收 Apple ID 密码或验证码；不绕过 Apple 签名验证。
- 使用它需要 macOS runner 与 GitHub Secrets；仓库默认不保存任何证书文件。

## 与爱思的关系

- 爱思：手动、无需 p12 导出，使用已保存的 Apple ID。
- 本工作流：自动、可复现，但需要你提供 p12 与描述文件。
- 两条路径互不替代；无 p12 时继续用爱思。
