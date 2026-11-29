# SWAS 诊断后首发 Owner 参数

2026-11-29。延续上轮参数。当前待顾问独立复审和 Owner 发布决策。 [上轮参数](../production-readonly-20261129/V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS.md)

| 参数 | 当前记录 |
| --- | --- |
| applicationId | `com.elitesync` |
| VersionName | `10.1.18`，Owner 已定 |
| VersionCode | `1011804` 候选。本机已核同包名历史最高 80400，线上最高、是否重号和在用安装序列 `UNKNOWN`。独立 QA 的 1011818 不计入。 |
| MinSupportedVersionName | `UNKNOWN`，由旧客户端兼容、签名谱系及线上发布记录支持 Owner 决定。 |
| Changelog | 待正式候选和后端验收后签收。建议写明通过验收的文字、图片消息与历史能力，以及实时音视频通话和原生语音留言暂不可用。 |
| Channel | 待 Owner 选择具名邀请或 stable。具名邀请须证明登录身份和制品权限。stable 须证明安装覆盖、服务可用、活动状态、元数据权限及回退能力。 |
| ForceUpdate | 建议 `false`，待核准。最低支持版也影响最终强更行为。 |
| HTTPS API / WSS | 同一 SWAS 公网 IPv4，精确值在本机 E04。Windows TLS 通过，Android 信任待验，业务 GET 403、匿名 Upgrade 404。证书到期北京时间 **2026-12-03 09:23:24**。 |
| Download URL | 待核准，HTTPS TLS、静态映射、实际 bytes 和历史 APK 未核。 |
| APK SHA-256 / 正式签名身份 | APK `NOT_BUILT`。正式 keystore 可用性、证书指纹与线上证书谱系待证。 |
| 固定源码 | `576676421522b16d30693b0a261bb375c07880a5`，tree `18bed68a50976a0a9a5e1d7db6b49c8b6edcd1ec`。仍需独立审阅与 Owner 的精确构建授权。 |

正式构建前需闭合 **当前生产身份 → 续期与 Android 信任 → API/WSS 业务实证 → 固定 V2 服务与数据兼容 → 可恢复备份和切换 → 签名、渠道与发布参数**。补证期间正式 APK `NOT_BUILT`，生产写入 `NOT_AUTHORIZED_IN_THIS_TASK`。具体下一窗口优先由 Owner 决定可信 SSH 证据来源、TLS 是否需要独立处置，以及 B 方案的隔离验收目标。APK 首次上传和激活分别批准。 [续期](V2_SWAS_TLS_RENEWAL_PLAN.md) · [后端切换](V2_SWAS_OLD_TO_V2_CUTOVER_PLAN.md) · [首发激活设计](../r2-20261129/V2_FIRST_RELEASE_ACTIVATION_AND_ROLLBACK_DESIGN.md)
