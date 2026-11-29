# EliteSync V2 首个正式 Android APK 首发范围收口

任务 `V2-FIRST-ANDROID-RELEASE-SCOPE-CLOSEOUT-20261129`，2026-11-29。

**V2_RELEASE_SCOPE_CLOSEOUT_DELIVERED / ADVISOR_SOURCE_REVIEW_PENDING**

正式 APK `NOT_BUILT`，生产发布 `PRODUCTION_PUBLISH_NOT_AUTHORIZED`。Owner 已接受 R2 阶段性交付，并确定首发暂不提供实时音视频和语音留言。文字、图片、已有消息及聊天历史继续使用既有权限路径。 [功能矩阵](V2_PRODUCTION_FEATURE_AVAILABILITY_MATRIX.md) · [Owner 参数与发布说明](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_SCOPE_CLOSEOUT.md)

## 代码和状态

- 活动 Git 根 `D:/EliteSync/development/v2-cloud-r0-20261121`，origin `git@github.com:zcx369658780/EliteSync-v10.git`，分支 `codex/v2-function-completion-20261121`。开工 HEAD `e46974d4093520ea44c383979ebfe244b4faaba7`，工作树和暂存区干净。R2 源码 `8c3c74b73d7ad6c6a8b8b59399d0175c9f082029` / tree `49b7b84da3a5d7f2934d66dc2219e3abf484ae2d` 是其祖先。远端开发分支开工 tip 为 R1 文档 `8695f70326f3e2b4e612b9c223b50247b389805a`。
- 首发范围源码 `576676421522b16d30693b0a261bb375c07880a5` / tree `18bed68a50976a0a9a5e1d7db6b49c8b6edcd1ec`，直系父提交为上述 R2 文档。待审范围包括 R2 源码和本轮增量。保护 `D:/EliteSync-v10` 脏 main 及 UI-S4 固定源码和原证据。 [远端固定源码](https://github.com/zcx369658780/EliteSync-v10/commit/576676421522b16d30693b0a261bb375c07880a5) · [源码及证据索引](V2_RELEASE_SCOPE_CLOSEOUT_SOURCE_EVIDENCE_INDEX.md)
- 修改集中于 Android 构建、Manifest、Flutter 路由与聊天 UI，后端接口、数据库及历史业务数据保持。UI-S4 `PARTIAL`、D01/D10、R04-A、数据权利及真实 KYC/Push 边界保留。

## 定向验收

- **Production Flutter** 5 项运行通过。覆盖来电冷启动、通话中／结果／权限旧路径、旧会话入口、通知标记已读、录放组件直接挂载时无 native/权限调用、文字和图片历史及发送。
- **UI-S4 配置 Flutter** 128 项通过，4 项 Production 专属用例按配置跳过。开发 RTC／语音的权限、录放和既有消息回归通过。另两个通用路由恢复用例在 UI-S4 视觉开关下仍断言旧首页 key，已在隔离 R2 冻结源码复现相同失败。
- **后端定向** PHP 8.5.3 / SQLite，9 项 95 断言通过，含普通注册协议和消息通路的拒绝路径。现有 R2 测试账和 R2 身份保留。
- **Android** Production `:app:processReleaseManifestForPackage` 与 UI-S4 QA `:app:processDebugManifestForPackage` 均完成。生产没有 `RECORD_AUDIO` / `CAMERA`，有粗略和精确位置权限，没有广泛存储权限；QA 保留原记录权限。Manifest-only 执行未走编译、签名或打包。另三项配置负测覆盖审计入口拒绝打包、正常 Production 仍要求签名、拒绝 Production 与 QA 混用。 [测试和 Manifest 摘要](V2_RELEASE_SCOPE_CLOSEOUT_SOURCE_EVIDENCE_INDEX.md)

待网页 GPT 复核 R2 与首发范围源码，再由 Owner 决定正式构建。线上活动与装机 `1011804` 核验、生产 ECS 与 TLS/WSS、正式签名、最低支持版、渠道及回滚前置仍待确认。最终候选还须独立核对 APK 权限、签名、运行与消息链。
