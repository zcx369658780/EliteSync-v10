# EliteSync V2｜2026-11-29 SWAS 后端诊断 R2 与新会话交接

## 0. 当前停点

**顾问已接受 SWAS 后端诊断 R2 阶段性交付，生产切换仍有硬性阻断。**

当前状态：
- \`V2_SWAS_BACKEND_DIAGNOSTIC_R2_ADVISOR_ACCEPTED_WITH_BLOCKERS\`
- \`CURRENT_MATCHED_RESTORE_NOT_VERIFIED\`
- \`PRODUCTION_CUTOVER_NOT_AUTHORIZED\`
- 正式 APK：\`NOT_BUILT\`
- APK 上传、版本激活：\`NOT_AUTHORIZED\`

本交接只保存状态和 Owner 决策，不下达下一张工程任务单。下一会话应先完成首读和真实状态核对，再向 Owner 提出集中任务单。

## 1. Git 与工程身份

仓库：\`zcx369658780/EliteSync-v10\`

开发分支：\`codex/v2-function-completion-20261121\`

当前 GitHub HEAD：\`6024f4677358f43c01949f26112c9258c15b1009\`

当前 Git tree：\`b5b92ab9b0f450ffb638fe1fab86fe4472fdef52\`

本地工程根（Codex 报告）：\`D:\\EliteSync\\development\\v2-cloud-r0-20261121\`

固定首发产品源码：\`576676421522b16d30693b0a261bb375c07880a5\`

固定产品源码 tree：\`18bed68a50976a0a9a5e1d7db6b49c8b6edcd1ec\`

当前 V2 Beta 镜像 revision：\`7e0009df4fe69e48967c4fbc111717626c85ed80\`，早于固定首发源码，不能把 Beta 当前运行状态等同于固定候选已部署。

最近关键提交：
- SWAS 只读续核：\`cc8ca34a7ed651243ca067d424a3b8f128e5a47b\`
- TLS 续期复核：\`bd63ab652b754313df786bb085b98dc35d404f6c\`
- SWAS 后端诊断 R2：\`6024f4677358f43c01949f26112c9258c15b1009\`

GitHub 是脱敏备份与审阅基线，不代表本机实时状态。新会话必须先核对本地 Git 根、origin、分支、HEAD、工作区和暂存区；保护所有未提交成果。

## 2. Owner 决策（持续有效）

1. **产品体验**：Owner 已亲自使用 UI-S4 本地 APK，结论“合格，体验大幅度改善，可以准备开会讨论”。这是 Owner 的实际体验接受，不改变 UI-S4 工程验收仍为 PARTIAL 的记录。
2. **首发版本**：VersionName 按当前产品路线图确定为 \`10.1.18\`；\`VersionCode=1011804\` 仍是候选，必须核对线上发布历史和实际安装兼容性后才能批准。最低支持版本、渠道、下载参数、正式签名仍未批准。
3. **首发功能范围**：Production 首个正式 APK 暂不提供 LiveKit 实时音视频通话和原生语音留言。通话入口隐藏，旧通话路由给出不可用说明；历史语音条目可查看但不可播放。文字消息、图片消息、聊天历史和既有权限保留。RTC/语音留言后端接口及历史数据保留。Production Manifest 移除 RECORD_AUDIO、CAMERA；保留粗略/精确位置权限；UI-S4 QA 权限不变。
4. **旧服务替换方向**：Owner 允许旧版 EliteSync 专属应用服务在计划切换时停止并由 V2 替换，不要求永久保留旧业务服务。必须保护数据库、用户资料、关系、聊天、私有媒体、审计和必要备份。DevPilot、LiveKit、Nginx、SSH、TLS、Docker 等共享/独立基础设施不得误停。
5. **切换方案**：Owner 接受方案 B——先隔离验收，再在现有 SWAS 计划内切换。不是直接覆盖 Beta，也不是清空旧数据库重装。
6. **生产只读核验**：Owner 授权过指定范围的 SWAS 只读诊断；R2 中 Owner 单独授权既有 root 维护入口执行只读检查。该授权不扩展为一般生产写入权限。
7. **TLS**：Owner 单独授权了限定 TLS 续期、安装、Nginx 配置检查、平滑 reload 与失败恢复。任务已验收 PASS。该授权已经完成，不构成后续证书、Nginx 业务路由、部署或停服的通用授权。
8. **后续任务**：Owner 同意下一阶段集中做“V2 固定候选隔离部署、数据库/媒体配对恢复验证和资源容量验收”。下一张任务单必须在新会话下达；本交接不提前下达、不执行该任务。

## 3. UI-S4 与首发产品状态

UI-S4：
- Owner 实际体验接受。
- 工程结论保持 \`UI_S4_QUANTITATIVE_ACCEPTANCE_PARTIAL\`。
- D01 社区长列表恢复、D10 图片消息客户端待确认状态及文案/无障碍/Profile 剩余覆盖继续保留。
- 不因 Owner 体验接受而把工程 PARTIAL 改成 PASS。

首发范围：
- Production 隐藏 RTC 和语音留言不可用入口。
- 文字、图片、历史和现有权限合同保留。
- 普通注册继续受 R04-A 协议门禁；TEST_ONLY 不得冒充普通注册。
- 真实 Push、KYC、供应商和对象数据权利流程没有因此获准。
- 不启动 UI-S5，不做额外大规模 UI 改造。

## 4. SWAS 与生产网络已知事实

目标为阿里云轻量应用服务器 SWAS，华东 2（上海）。Owner 控制台已确认实例运行中及公网 IPv4 绑定。精确公网 IP、SSH 指纹和私有回执留在本机受限证据，不写入公开文档。

### TLS
- \`V2_SWAS_TLS_RENEWAL_PASS\` 已由顾问接受。
- Certbot 5.4.0，既有独立公网 IPv4 IP SAN lineage、Let’s Encrypt 正式 CA、shortlived profile、HTTP-01 webroot。
- 11 月 26 日 18:22 已自动续期并加载；本轮未重复签发、未 reload Nginx。
- Windows 与 Android 36 系统默认信任验证通过；Android 通过临时 TCP 字节中继完成，TLS 仍由 Android 与 SWAS 端到端建立。
- 续期/健康 timer enabled/active，历史 hook 与回退演练有证据。
- 本轮报告记录的叶证书有效期至 **2026-12-03 09:23:24（北京时间）**。新会话必须重新核对当前证书和 timer 状态，不能假设旧收据永久有效。
- TLS PASS 只证明证书身份/信任，不证明 API、Laravel 或 Workerman 业务可用。

### API 403
- 固定源码中 \`GET /api/v1/app/health\` 与 \`GET /api/v1/app/version/check\` 是公开 GET。
- 两次外部请求被宿主 Nginx 来源 allowlist 直接拒绝：\`route=app, source=denied, status=403, upstream=none\`。
- 请求未进入 Laravel/PHP-FPM。
- 一次受信回环健康 GET 返回 JSON 200，显示应用配置 \`app_version=0.07.04\`；该字段不能证明容器 Git revision 或 DB 发布记录。
- 云侧 WAF 关联仍 UNKNOWN。不要直接放开所有来源，也不要关闭整体防护。

### WSS 404
- 宿主 Nginx 全站 Upgrade 拒绝规则在转发前返回404；普通代理清空 Upgrade/Connection。
- V2 Beta 当前没有 Workerman 容器，\`websocket_capability_enabled=false\`。
- Beta 内层 Nginx 已有具名路径和 Upgrade/Authorization 转发规则，但当前公网请求没有进入该层。
- 客户端和 Workerman 固定主路径均为 \`/api/v1/messages/ws/{userId}?peer_id={peerId}\`，需要 Bearer，并由服务端验证账号和聊天权限。
- 不得用随机 userId 或真实用户 Token 反复探测；未来须在隔离环境用合成身份验成功和拒绝路径。

## 5. SWAS 当前服务与资源盘点

R2 现场观察（2026-11-29）：
- SWAS：2 vCPU / 2 GiB / 40 GiB。
- 三次主机采样可用内存约 497 MiB，无 swap；根盘/Docker 同盘，可用约 21.4 GiB。
- Beta 容器当时内存约：FPM 34 MiB、queue 34 MiB、DB 147 MiB、edge 11 MiB；容器上限分别 320/110/224/48 MiB。该数据是截面，不代表峰值或生产容量通过。
- 旧版 EliteSync Laravel、旧宿主 PHP 8.4 FPM、旧 Workerman、宿主 MariaDB、Redis 当时均 inactive/disabled；历史目录和数据仍保留。不要重复停用已经停止的服务。
- 宿主 Nginx、Docker、SSH、TLS 调度运行中。
- V2 Beta：staging-app、staging-db、staging-worker、staging-edge 和三盘地名辅助容器运行。PHP CLI 8.4.28、Laravel 13.39.0、MariaDB 10.11.19。Beta FPM/queue/geo revision 为旧的 \`7e0009df...\`，目标固定源码更晚。
- Beta Workerman 不存在/未启用。
- DevPilot 的 PHP、队列、Nginx、MariaDB、Redis、RTC authority、Workerman 等独立运行，必须保护。
- LiveKit 容器运行，必须保护。
- PHP 8.3 FPM / FastAPI 等服务归属未确认，必须保护。
- 以上是 11 月 29 日采样；新会话须按任务重新核实，不能直接当成实时状态。

## 6. 数据库、媒体和备份硬阻断

- 没有独立核实的只读 DB 账户；R2 SQL 查询/元数据采集为0。
- 当前真实 schema、migration ledger、索引、发布记录、server_id 等未知。
- 当前旧业务库、Beta DB 和媒体卷的配对关系需要进一步核实。
- 控制台当前实例快照为0。
- 归档盘点发现19件归档/SQL/摘要文件，合计约377,549,294 bytes；最新观察到的 DB 文件为 11 月 23 日 22:07、39,311 bytes。没有重新核验归档字节，不得视为当前完整备份。
- 11 月 22 日历史隔离恢复只证明历史恢复点，不证明当前数据库与私有媒体可从同一恢复点恢复。
- 当前状态：\`CURRENT_MATCHED_RESTORE_NOT_VERIFIED\`。
- 正式切换前必须完成当前 DB+私有媒体配对备份、异故障域副本、SHA-256、隔离恢复、用户/消息/媒体引用和权限读回，并由 Owner 确认 RPO/RTO。
- 禁止清空旧数据库后安装 V2，禁止混用 DevPilot 数据或 Beta 合成账号数据。

## 7. 既定后端替换路线

采用方案 B：先隔离验收，再计划内切换。
- 先固定 V2 目标源码/镜像/配置身份，确认实际运行 revision。
- 在隔离目标验证 PHP/Laravel/MariaDB、FPM、queue、Workerman、三盘依赖、消息、媒体、权限和容量。
- 先取得当前 DB 与私有媒体同一恢复点并完成隔离恢复。
- 完成资源容量和峰值余量验证。
- 未来切换仅调整具名业务入口；旧版专属服务可以停止，Nginx、SSH、TLS、Docker、DevPilot、LiveKit 等共享/独立服务继续运行。
- 任何正式停机、数据库迁移、Nginx 修改、服务启动/停止、后端部署均须新的具名任务单及 Owner 授权。
- 当前不需要永久维持完整旧版业务后端，但必须保留必要数据、代码归档和恢复材料。

## 8. 正式 APK 发布参数与门禁

- applicationId：\`com.elitesync\`
- VersionName：\`10.1.18\`（Owner 已确定）
- VersionCode：\`1011804\`（候选，线上历史/装机版本覆盖 UNKNOWN）
- MinSupportedVersionName：UNKNOWN，未批准。
- Channel：未决定。
- ForceUpdate：建议 false，未批准；必须与最低支持版本一起评估。
- 下载 URL / APK SHA-256：未生成。
- 正式签名 keystore/证书谱系：UNKNOWN；本机旧8份 APK 为 Android Debug 证书，线上旧包签名尚未核实。
- QA 包 \`com.elitesync.v2uis4qa / 1011818\` 不可冒充正式包。
- 正式 Release 构建、上传、stage、activate、first-activate、stable 发布分别独立授权。
- 旧 Debug 签名包不能作为新正式签名包的同签名升级/回滚基线。
- 旧服务切换、数据库迁移与 APK 构建/上传/激活是不同变更，不可捆绑默认为已授权。

## 9. 工作流与权限规则

- LOCAL-FIRST：Owner 决定产品方向、重大不可逆事项和生产授权；本地 Codex 自治执行已批准工程任务、测试、常规 Git 和本地文档；网页 GPT 作为独立顾问和集中验收者。
- 不得声称网页 GPT 能接管已有本地 Codex 会话。
- GitHub 开发分支仅作脱敏归档与审阅基线，不代表本机工作树。
- 新会话先读 \`AGENTS.md\`、\`ACTIVE_STATE.md\` 顶部、\`CURRENT_WORKFLOW.md\` 顶部、本交接全文，再核对本机真实 Git 状态。
- 只按具名任务授权执行；TLS 续期的 root 维护授权已完成，不可泛化为未来所有生产操作授权。
- 保留历史 PASS/PARTIAL/FAIL/UNKNOWN/NOT_RUN；不把自测、顾问验收、Owner 接受、生产切换和发布混为一谈。
- 保护脏工作树和暂存区；不盲目 reset/clean/rebase/stash，不 force push，不合 main。
- 下一任务单由新会话下达；本交接不启动固定候选隔离部署、数据库/媒体恢复或资源容量验收。

## 10. 下一会话首读与任务出口

首读：
1. \`AGENTS.md\`
2. \`docs/workflow/ACTIVE_STATE.md\` 顶部当前条目
3. \`docs/workflow/CURRENT_WORKFLOW.md\` 顶部当前条目
4. 本文件全文
5. [SWAS R2 总报告](../versions/v2/cloud-r0-20261121/first-android-release-20261128/swas-cutover-preparation-r2-20261129/V2_SWAS_BACKEND_DIAGNOSTIC_R2_REPORT.md)
6. [API 403 / WSS 404 根因](../versions/v2/cloud-r0-20261121/first-android-release-20261128/swas-cutover-preparation-r2-20261129/V2_SWAS_API_403_WSS_404_FINAL_DIAGNOSIS.md)
7. [服务与资源库存](../versions/v2/cloud-r0-20261121/first-android-release-20261128/swas-cutover-preparation-r2-20261129/V2_SWAS_CURRENT_SERVICE_AND_RESOURCE_INVENTORY.md)
8. [数据库与媒体迁移映射](../versions/v2/cloud-r0-20261121/first-android-release-20261128/swas-cutover-preparation-r2-20261129/V2_SWAS_DATABASE_MEDIA_MIGRATION_MAP.md)
9. [切换与回滚计划](../versions/v2/cloud-r0-20261121/first-android-release-20261128/swas-cutover-preparation-r2-20261129/V2_SWAS_CUTOVER_EXECUTION_AND_ROLLBACK_PLAN.md)
10. [TLS 续期执行报告](../versions/v2/cloud-r0-20261121/first-android-release-20261128/tls-renewal-20261129/V2_SWAS_TLS_RENEWAL_EXECUTION_REPORT.md)

下一会话目标：在核对最新本机状态和 Owner 决策后，向 Owner 下达一张集中任务单，主题为“V2 固定候选隔离部署、当前数据库/私有媒体配对恢复验证、资源容量验收”。本轮不要提前执行该任务，也不要触碰生产写操作。

最终发布状态继续保持：
\`V2_SWAS_BACKEND_DIAGNOSTIC_R2_ADVISOR_ACCEPTED_WITH_BLOCKERS / CURRENT_MATCHED_RESTORE_NOT_VERIFIED / PRODUCTION_CUTOVER_NOT_AUTHORIZED / APK_NOT_BUILT\`
