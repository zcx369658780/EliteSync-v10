# EliteSync V2 首个正式 Android APK 发布准备 R2

任务 `V2-FIRST-ANDROID-RELEASE-READINESS-R2-20261129`，2026-11-29。

**V2_RELEASE_READINESS_R2_DELIVERED / ADVISOR_REVIEW_PENDING / OWNER_PARAMETERS_PENDING**

正式 APK `NOT_BUILT`。生产发布 `PRODUCTION_PUBLISH_NOT_AUTHORIZED`。本轮交付本地代码、测试和 Owner 决策材料。

## 完成情况

- 活动 Git 根 `D:/EliteSync/development/v2-cloud-r0-20261121`，分支 `codex/v2-function-completion-20261121`，origin `git@github.com:zcx369658780/EliteSync-v10.git`。开工工作树及暂存区干净，本地及已同步的 tracking ref 为 `8695f70326f3e2b4e612b9c223b50247b389805a`。R1 发布准备源码维持 `30e8162acc9bc05ef0009d92544b67aa842bbc59` / tree `2ede724373034d9e1ea44688a4f9f3328e5e79b9`。
- R2 待审源码 `8c3c74b73d7ad6c6a8b8b59399d0175c9f082029` / tree `49b7b84da3a5d7f2934d66dc2219e3abf484ae2d`，提交保存在本地开发分支。保护 `D:/EliteSync-v10` 的脏 main，HEAD `4bebc8f394248e254c1368a06fbdee5d2c883301`，暂存区为空。本轮范围为本地工程，远端同步尚未执行。
- 正式 API/WSS 采用同一经核准 ECS 公网 IPv4。发布下载兼容 IPv4 或经核验 DNS，并按服务分别验 TLS。正式更新停止推荐的路径已加入独立首次激活、暂停和恢复，修订与审计维持。 [IPv4/TLS 报告](V2_RELEASE_IPV4_TLS_COMPATIBILITY_REPORT.md) · [首发与回滚](V2_FIRST_RELEASE_ACTIVATION_AND_ROLLBACK_DESIGN.md)
- `VersionName=10.1.18` 按 Owner 决定覆盖 R1 建议，`1011804` 仍为候选。方案 A 需身份验证的制品交付，方案 B 为公开 stable。当前无新分发服务。 [Owner 参数表](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_R2.md)
- 定向 Python 13 项、Dart 3 项、PHPUnit 24 项 242 断言通过。Gradle 8.14 共享地址向量及真实工程四项离线配置门禁通过。测试为合成数据、SQLite、离线 Gradle 配置和本机静态，MariaDB 目标事务、Android 真实二进制与生产联通均待验。 [测试证据及源码索引](V2_RELEASE_R2_TEST_EVIDENCE_INDEX.md)

## Production 功能开关源码审查

| 范围 | 当前正式入口与用户影响 |
| --- | --- |
| LiveKit RTC | `main_prod.dart` 明确关闭 `useLiveKitRtc`，来电 watcher 不启用。真实 RTC 依赖独立信令、媒体网关和供应商授权，待单独验收。聊天中通话按钮仍可能显示并调用后端获准的呼叫逻辑，真实音视频连通不在本轮交付。 |
| 原生语音留言 | `MainActivity` 在 Production 和本地 Function 分支均关闭 `NativeVoiceMemo` handler，维持上一轮未经正式验证的录制、权限、媒体和播放链边界。聊天仍有“语音留言”按钮，进入后原生录制、预览或播放可能不可用。Owner 须确认正式版是否接受入口现状，或另授权收口。 |
| 聊天 WebSocket | Production 支持 WSS，走批准的同 IP，系统信任不使用 QA 证书；服务器会话、双方身份和聊天权限仍需通过。实际端到端 Upgrade、收发和撤权待验。 |
| UI-S4 视觉与导航 | Production 开启当前设计、集成导航、进度和真实页面入口，mock 开关关闭。固定原 UI-S4 `0ca97a15` / `com.elitesync.v2uis4qa / 1011818` 与新候选独立。正式包身份、视觉和路由需重新验收。 |
| 普通注册 R04-A | `RequireVerifiedRegistrationAgreement` 仍约束注册 API。普通注册不可因正式构建而解除门禁。 |
| 匹配、Connection、Messaging Consent | 当前真实后端路由保留，分别核账号、双方匹配/连接权威和私信同意。继续使用服务端有效授权，路由存在不代表已取得上线证据。 |
| TEST_ONLY 与合成数据 | Production 拒绝混合 QA 或自定义 Dart defines，宿主忽略 QA bootstrap、合成默认地址与初始路由，正式 AppEnv 不启用 mock。待核最终 APK 和服务端实际合成能力配置。 |
| 真实 Push、KYC | 本轮无真实启用、送达或外部核验授权，产品运行 `NOT_RUN`。资料、通知界面及注册规则沿既有合同。 |
| 调试与测试权限 | Production 只开 Release，禁止 Debuggable、调试 TLS、混合 QA；Debug 的独立通知权限声明不进入主 Manifest。主 Manifest 仍有麦克风、相机和位置等权限，待正式 APK 对合并权限和用户提示实读。 |

本轮保留 UI-S4 PARTIAL，D01/D10、现有隐私/数据权利边界、KYC/Push 限制、`R1_PARTIAL / CLOSED_BETA_NO_GO / PRODUCTION_NO_GO`。如 Owner 要求 V10.1.18 含可用真实 RTC 或语音留言，当前候选准备存在范围差异，须先裁定。

## 停点

等待网页 GPT 独立审查 R2 源码，以及 Owner 对实际 ECS IPv4、IP SAN 与 Android 信任、生产 WSS、签名、线上活动与版本历史、回滚、最低支持版本和渠道的批准。待精确源码批准后才进入本机正式构建。生产访问、生产数据库、发布动作、正式 APK、实体手机均 `NOT_RUN`。
