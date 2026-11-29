# EliteSync V2 首个 Android 正式版 Owner 参数

2026-11-29 · 轻量应用服务器控制面身份已核。Windows TLS 通过，API 两次 403、WSS 404。Owner 的首发范围决定继续有效。 [首发参数和说明](../scope-closeout-20261129/V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_SCOPE_CLOSEOUT.md)

| 参数 | 当前值或状态 |
| --- | --- |
| applicationId / VersionName | `com.elitesync / 10.1.18` |
| VersionCode | `1011804` 候选。本机已核历史正式包序列最高为 80400，线上历史重号和目标用户装机序列 UNKNOWN。维持原候选。 |
| MinSupportedVersionName | UNKNOWN。待查有效活动记录、旧版兼容和签名迁移范围。 |
| ForceUpdate | 建议 `false`，维持既有产品决定。客户端低于最低支持版本仍可能被返回强更。 |
| Channel | 待 Owner 决定。受控邀请需身份验证和制品访问控制；stable 受当前记录、同包名签名兼容及恢复方案约束。 |
| HTTPS API / WSS | 同一经控制台核实的轻量应用服务器公网 IPv4。精确 IP SAN 和 Windows 信任通过；Android 系统信任待验，WSS Upgrade 404。精确值保存在本机回执。 |
| Download / APK SHA-256 | 下载 origin 和线上历史文件未核。正式候选摘要 `NOT_BUILT`。 |
| Signer SHA-256 | 正式签名待确认。线上旧包证书谱系 UNKNOWN。 |
| Source Commit | `576676421522b16d30693b0a261bb375c07880a5`，独立复审和构建授权仍待完成。 |

首发暂不提供实时音视频通话和原生语音留言。当前验收包与实际生产 APK 的身份独立。 [核验账](V2_PRODUCTION_READONLY_PREFLIGHT_REPORT.md)
