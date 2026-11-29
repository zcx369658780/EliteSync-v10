# EliteSync V2 首个正式 Android 发布参数确认表

任务 `V2-FIRST-ANDROID-APK-RELEASE-READINESS-20261128`。由 Owner 确认以下值并记录批准依据。

| 参数 | 批准值 | 核对事项 |
| --- | --- | --- |
| VersionName | 待确认 | 结合正式活动、历史及已装版本核对。 |
| VersionCode | 待确认 | Android 正整数，与正式旧包和现有发布记录保持可升级顺序。 |
| MinSupportedVersionName | 待确认 | 不得高于 VersionName，明确影响仍在使用的旧版用户。 |
| Changelog | 待确认 | 对应本批实际候选和产品范围。 |
| Channel | 待确认 | 同一正式渠道写入原生和 Flutter 更新检查。 |
| ForceUpdate | 待确认 | 由 Owner 显式选择 true 或 false。 |
| Download URL | 待确认 | 先批准 HTTPS 下载域名及不可变文件命名方案，产物后核准准确 URL。 |
| APK SHA-256 | 待构建后确认 | 本机候选和未来服务器文件、HTTPS 下载读回三方一致。 |

正式 Build 前请登记 `approvalReference`、`sourceCommit`、`apiOrigin`、`wsOrigin`、`downloadOrigin`、`signerSha256`，以及 `endpointEvidence` 中的 `status`、`reference`、`apiOrigin`、`wsOrigin`。各版本字段在工具私有 JSON 中使用 lower camel case。端点证据应包含独立核实的 API HTTPS、WSS Upgrade、有效期、SAN 与系统信任链。签名密钥、口令及 SSH 凭据单独保存在本机仓库外。

之后核准远端阶段时，按该阶段补充 APK 摘要、下载 URL、当前动作及审核理由、渠道修订与活动 versionCode、主机地址、已核准 known_hosts 指纹、最小权限操作人及已验证回滚文件。上传、暂存、激活、回滚、清理各自审批。 [准备报告](V2_FIRST_ANDROID_RELEASE_READINESS_REPORT.md)
