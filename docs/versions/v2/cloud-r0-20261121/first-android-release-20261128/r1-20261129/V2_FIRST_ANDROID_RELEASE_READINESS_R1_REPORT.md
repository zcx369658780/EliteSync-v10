# EliteSync V2 首个正式 Android APK 发布前置条件 R1 报告

任务 `V2-FIRST-ANDROID-RELEASE-READINESS-R1-20261129`，2026-11-29。

**V2_RELEASE_READINESS_R1_DELIVERED / ADVISOR_SOURCE_REVIEW_PENDING / OWNER_PARAMETERS_PENDING**

正式 Android APK 为 `NOT_BUILT`，发布为 `PRODUCTION_PUBLISH_NOT_AUTHORIZED`。Owner 已接受 UI-S4 实际体验和发布工程准备阶段。顾问已接受设计和原报告的具名自测范围，新增源码独立复核待完成。 [Owner 原话与决定](../../../../../decisions/OWNER_V2_UI_S4_EXPERIENCE_AND_RELEASE_READINESS_R1_20261129.md)

## 交付与身份

| 项目 | 结果 |
| --- | --- |
| Git 现场 | 活动真实 Git 根 `D:/EliteSync/development/v2-cloud-r0-20261121`，分支 `codex/v2-function-completion-20261121`，origin `git@github.com:zcx369658780/EliteSync-v10.git`。开工本地 `0bbca542c9f760183aff7206e9ae59047a41da2a`，工作树和暂存区干净。外层 `D:/EliteSync` 是独立旧仓库；`D:/EliteSync-v10` 脏 main 受保护，HEAD `4bebc8f394248e254c1368a06fbdee5d2c883301`，暂存区为空。 |
| 脱敏开发分支 | 同步前远端 `1a02568169440c6aebade435e7edc64a6b7b267f`。核查至 `0bbca542` 的 36 个变更文件，均为文本。扫描私钥、令牌、签名配置、真实数据及数据库等模式。唯一手机号形态命中来自原基线已在的合成 fixture，无新增个人信息。具名同步执行普通快进，Git 回读 `0bbca542` 及源码父链和 tree，并经 GitHub 文件接口回读关键 Blob。 |
| 固定源码 | 发布准备源码 `30e8162acc9bc05ef0009d92544b67aa842bbc59`，tree `2ede724373034d9e1ea44688a4f9f3328e5e79b9`。本轮提交仅含核查与决策文档。 |
| 勘误 R1-02 | UI-S4 固定源码 `0ca97a15c35e9730a3c1c68a03fbdc5c09afd0f9` 的正确 tree 为 `8c1adbd7ee1b15a6b2c04565b6cc4b6da9cb125a`。Git 对象、目前的补充报告及发布准备报告均已是正确值。早期材料如另载其他 tree，以本勘误为准。历史报告和试验结论原样保存。 |
| QA 登录口径 | 固定 QA `com.elitesync.v2uis4qa / 1011818` 使用回环 HTTPS、本地 TLS 与隔离 Laravel/MariaDB，供本地功能验收。固定源码中的本地 QA API 为 `https://127.0.0.1:18444/`。该候选没有接入阿里云生产登录。此配置不能用来判断阿里云当前可用性。 |
| 签名证据 | 83 份本机 APK 中识别同包名 10 份，8 份有效签名均为同一 Android Debug 证书，2 份验签失败。旧包本地结论为 B，当前线上签名及可继承正式密钥 UNKNOWN。 |
| 生产与参数 | 当前生产 API/WSS、TLS、下载、后端版本、schema 和活动 APK 均 UNKNOWN。建议条件值 `10.0.0 / 10000000`，`ForceUpdate=false`，先考虑受认证的具名体验，须由 Owner 批准。 |

[源码审阅与变更清单](V2_RELEASE_SOURCE_REVIEW_INDEX.md) · [签名谱系](V2_RELEASE_SIGNING_LINEAGE_REPORT.md) · [生产预检与迁移清单](V2_PRODUCTION_ENDPOINT_AND_BACKEND_PREFLIGHT_PLAN.md) · [Owner 参数建议](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_R1.md)

## 正式构建前验收

- 固定源码的 `beforeVariants` 保留 Function/QA 只开 Debug，独立生产参数只开 Release。目标是 `com.elitesync`、minSdk 26、targetSdk 35、arm64-v8a、无 Debuggable。正式 Flutter 入口打开现行导航、进度和 UI-S4 设计开关，更新渠道单独注入。主网络 XML 禁止明文，采用系统 TLS。打包身份、实际 DEX/AOT 端点、证书/ABI/合并 Manifest、UI-S4 视觉与运行入口仍须待正向候选验证。
- 发布准备源码自测沿用 2026-11-28 具名结果。PHP 8.5.3 / SQLite 20 项、157 断言，Dart 3 项、Python 5 项；Gradle 确认 QA-only 与缺签名、混用 QA 的拒绝。R1 未重跑。目标 PHP 8.4 / MariaDB 的并发、唯一性、事务、激活和回滚、真实目标连接均待验。 [原报告与产物清单](../V2_FIRST_ANDROID_RELEASE_READINESS_REPORT.md)
- 正向 Build 前需独立审查精确提交、核实同源 HTTPS/WSS 和目标后端兼容，取得仓库外受保护签名及证书指纹，并由 Owner 确认版本、最低支持、渠道和构建授权。在隔离 ARM64 模拟器核正式包、启动、登录入口、更新检查、业务路由和授权范围内的后端连接。确认无 QA 专属入口、测试绕过或权限、开发端点和调试信任覆盖，验证现有注册、匹配、隐私和消息门禁。产物名称、字节大小、证书及 APK SHA-256 依实际产物填报。
- 首发前需确认升级用户的实际签名身份。旧 Debug APK 不能满足新谱系的同签名回滚。现行工具的首次激活要求及内部渠道的认证分发限制，均已列入 Owner 决策与独立复审。 [渠道方案](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_R1.md)

## 保留项与下一节点

UI-S4 仍为 `UI_S4_QUANTITATIVE_ACCEPTANCE_PARTIAL`。D01 回到长列表后原作品偏移 74 px，补充资料已定位列表缺少恢复 controller。D10 服务端单条已持久化并可读，发送端重试或冷启动仍待确认，根因 UNKNOWN。文案、完整 TalkBack/键盘覆盖与性能余证仍在原矩阵。普通注册 R04-A、真实 KYC、Push 及对象数据权利边界保留，整体状态为 `R1_PARTIAL / CLOSED_BETA_NO_GO / PRODUCTION_NO_GO`。 [UI-S4 补充报告](../../ui-s4-20261128/V2_UI_S4_ADVISOR_SUPPLEMENTAL_REVIEW_REPORT_20261128.md)

网页 GPT 下一步独立复核源码。Owner 集中决定是否批准 `V2-PRODUCTION-READONLY-PREFLIGHT-20261129`、签名谱系及发布参数。本轮的生产访问、正式签名创建或构建、实体设备读取、上传、部署、线上迁移和发布均为 `NOT_RUN`。
