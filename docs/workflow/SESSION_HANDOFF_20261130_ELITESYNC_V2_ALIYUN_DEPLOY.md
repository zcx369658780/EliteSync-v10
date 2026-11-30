# EliteSync V2 10.1.18 阿里云部署交接

2026-11-30，北京时间。已验证隔离环境中的通信、数据恢复和首发元数据流程。真实阿里云正式后端切换、公网 App 直连及 APK 发布待完成。

## Owner 决定与工作流

- 正式工作区使用本地 `clean` 跟踪 GitHub `main`。继续执行项目规则 V2.0。Owner 决定产品、真实数据和发布。本地 Codex 负责工程方案、实现、测试、构建和工程验收。GPT 产品顾问提供产品方向、视觉与交互建议，按实际候选评估体验。 [项目规则](PROJECT_OPERATING_RULES_V2.md) · [当前工作流](CURRENT_WORKFLOW.md)
- 首发版本名为 `10.1.18`，正式 Android 包名为 `com.elitesync`，使用 Owner 已确认的新签名谱系。VersionCode `1011804` 仍为候选。首发暂缓 RTC 和原生语音留言。更新 Flutter、Android、Laravel 配套源码及 APK 备份以实际发布结果为准。
- 首发聊天限 Owner 批准的具名账号。四名管理员已在 Beta 启用，首发名单已由 Owner 确认并保存在本机。Connection、双方 Messaging Consent、撤权与私有媒体权限继续生效。账号恢复以签署的自我声明和一次性激活为依据，独立号码挑战未执行。
- Owner 要求先完成模拟器通信验证，再用实体手机。首次安装正式 APK 的确认由 Owner 在手机上完成。生产部署、测试与发布分别保留回执。

## 已验证的工程进度

| 项目 | 结果 |
| --- | --- |
| 当前候选 | 本机源码 `62e27e76e10683daaf77b785d3a2edc9330f444b`，Laravel tree `075150b605281ce80e625f7f3d7501fd44e27c7b`。该后端已构建固定候选镜像。16 项发布工具测试通过。 |
| 恢复与迁移 | 四名管理员启用后建立了数据库与私有媒体同点备份，并核验本机加密副本。隔离恢复 SQL 逐字节匹配，两项迁移成功，四名获准账号通过准入，两条媒体记录均有对应对象。 |
| 上传 APK 前的元数据 | MariaDB 隔离演练通过首发暂存、激活、旧签名客户端保护和暂停。演练事务已回滚。 |
| 双模拟器 | 当前源码的 QA 包 `com.elitesync.v2uis4qa / 1011818` 经固定回环 TLS 和私有 SSH 转发访问阿里云独立 Laravel。两个账号登录、双向文字、私有图上传与预览、冷启动读回、撤权后关闭预览和旧图 404 均通过。测试环境已停，Beta 健康回读 200。 |
| WebSocket | 相同后端镜像在隔离 Production 模式验证双端 Workerman 握手和 `connected`、名单外拒绝、撤权断连与拒绝重连。模拟器 QA 包通过 HTTPS 刷新。公网 App WSS 仍待复验。 |
| 其他产品能力 | 上一轮隔离场景验证社区可见性与撤权、问卷、慢约入口、通知及紫微斗数一个独立对照样本。真实供应商和计算全口径仍待各自验证。 |

## 下轮真实部署

1. 核对本机与远端提交、候选镜像、活跃数据库和媒体卷。记录切换前恢复点、资源余量、既有站点和保留服务。保持 Beta、DevPilot、LiveKit 和共用组件的保护边界。 [切换与回滚计划](../versions/v2/cloud-r0-20261121/first-android-release-20261128/swas-cutover-preparation-r2-20261129/V2_SWAS_CUTOVER_EXECUTION_AND_ROLLBACK_PLAN.md)
2. 按真实源和审批范围部署固定候选，确认两项增量迁移、队列、Workerman 及日志。现存明文端口返回 410；HTTPS 健康和版本检查从当前未放行来源返回 403，边缘拒绝 WebSocket Upgrade。手机公网来源、Android 系统 TLS、公网授权 WSS 和 APK 下载入口仍待核验。
3. 在受限入口先以模拟器验证 Android 登录、双向文字、私有图与授权 WSS，含撤权拒绝。随后请 Owner 在实体机确认首次安装与体验。签名、包身份、摘要、HTTPS 下载和首发元数据复核完成后再发布，最后备份同版 APK 和配套源码。 [首发激活与回滚](../versions/v2/cloud-r0-20261121/first-android-release-20261128/r2-20261129/V2_FIRST_RELEASE_ACTIVATION_AND_ROLLBACK_DESIGN.md)

当前 GitHub 变更是交接文档。待发布工程提交、设备回执、访问来源、恢复材料及签名凭据均在本机。
