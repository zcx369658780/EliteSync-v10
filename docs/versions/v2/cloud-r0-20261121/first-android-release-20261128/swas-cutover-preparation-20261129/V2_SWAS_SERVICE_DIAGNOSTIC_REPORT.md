# SWAS 服务诊断与取证状态

任务 `V2-SWAS-BACKEND-DIAGNOSTIC-AND-CUTOVER-PREP-R1-20261129`，2026-11-29。

交付状态 `V2_SWAS_CUTOVER_PREPARATION_DELIVERED / ADVISOR_REVIEW_PENDING`。现机诊断 `PARTIAL`，API 403 和 WSS 404 现场根因均 `UNKNOWN`。正式 APK `NOT_BUILT`，生产写入 `NOT_AUTHORIZED_IN_THIS_TASK`。

| 现场与源码 | 核验 |
| --- | --- |
| 工程 | 活动 Git 根为 `D:/EliteSync/development/v2-cloud-r0-20261121`，origin `git@github.com:zcx369658780/EliteSync-v10.git`，分支 `codex/v2-function-completion-20261121`。开工工作树和暂存区干净。独立旧根的脏 main 受保护。 |
| 进入本轮的本地和远端 | commit `cc8ca34a7ed651243ca067d424a3b8f128e5a47b`，tree `f9c1183395932f40f6c90b1f4940d84415babe23`。 |
| 固定产品祖先 | commit `576676421522b16d30693b0a261bb375c07880a5`，tree `18bed68a50976a0a9a5e1d7db6b49c8b6edcd1ec`。本交付仅增加文档。 |
| 控制面 | 上轮 E04 显示华东 2（上海）目标为 SWAS、运行中，公网 IPv4 已绑定对应实例。本轮浏览器无可接续的 SWAS 标签页。当前规格、快照库存未复核。 |
| SSH 目标身份 | 上轮本机同地址 known_hosts 三条。历史只读 SSH 日志未找到可独立核对的现行主机公钥指纹。控制面实例/IP 绑定与 SSH 主机指纹是不同证据，指纹 `UNKNOWN`。 |
| SSH 非 root 只读账户 | 可信具名绑定和可读取范围 `UNKNOWN`。历史部署身份不满足本轮只读账户条件。SSH 连接 `NOT_RUN`。 |
| DB 身份 | 独立只读账户、有效授权、schema 和实例归属 `UNKNOWN`。数据库连接、`SHOW GRANTS`、真实记录读取 `NOT_RUN`。 |

E04 的实例标识、地址与证书摘要留在本机。续核时由 Owner 登录控制台或由经验证的运维来源提供实例绑定和当前主机公钥指纹。将相同算法的指纹与目标地址对应的 known_hosts 记录离线比较，确认非 root 只读账户后才允许 `StrictHostKeyChecking=yes` 会话。核对权限时仅需服务/监听只读状态、配置摘要和指定时间段脱敏日志。生产 DB 另核独立只读身份。 [上轮证据索引](../production-readonly-20261129/V2_PRODUCTION_READONLY_EVIDENCE_INDEX.md)

## P3 服务盘点与 P7 未来停用边界

| 候选归属 | 具名逻辑组件 | 历史或源码证据 | 未来动作 |
| --- | --- | --- | --- |
| 旧应用 | 旧站 EliteSync Laravel / PHP-FPM 请求池 | 11 月 22 日早期旧站 Laravel 11.48.0、PHP 8.4.18；同日稍后旧站入口返回 410，旧宿主 FPM 当时已停用 | 核实该站是否使用专属 pool 或共享 FPM。仅替换旧站入口及专属 pool，保留共享 FPM 实例及其他 pool。 |
| 旧应用 | 旧站 EliteSync 队列 Worker | 与 DevPilot Worker 的真实 unit/CGroup 关系未证 | 确认队列及执行路径，停写后排空或按队列状态交接，仅暂停旧站专属 Worker。 |
| 旧应用 | 旧站 EliteSync Workerman | 旧 `elitesync-ws` 退役时为 inactive/disabled；DevPilot 历史有独立实例 | 核实代码根、端口、PID、配置及消费者，确认专属后切换。 |
| 共用基础设施候选 | Nginx、共享 PHP-FPM、MariaDB、Redis | 历史 Nginx 1.24.0、MariaDB 10.11.14、Redis 7.0.15。退役时旧宿主 MariaDB、Redis 停用，DevPilot 的独立实例保留 | 优先复用，按站点、pool、schema、队列隔离，核实其他消费者。维持共享进程。 |
| 受保护的并存服务 | DevPilot、LiveKit、未归属的 PHP 8.3/FastAPI | DevPilot 历史有独立 PHP-FPM、Worker、Workerman、MariaDB、Redis 和媒体。LiveKit 为独立容器。退役未动未归属服务 | 保留进程及数据，记录健康基线。Owner 单独批准具名变更后才调整。 |
| V2 | 受限入口及隔离 Laravel、MariaDB、队列、私有媒体；Workerman 可选服务 | P1 历史受限入口与上游隔离证据。退役后已具名启动历史 Beta 的 FPM、队列、MariaDB 与 Nginx，Workerman profile 当时关闭。仓库的 shared-staging Compose 仅为历史参考。 | 查明是否启动、部署源码、容量、数据归属及访问策略。正式实例重新绑定，防止合成数据或隔离身份进入正式环境。 |
| 必须保留 | SSH、操作系统、系统网络和 TLS/ACME | SWAS 控制面身份已有历史回执 | 保留管理路径、续期和告警。与切换操作独立核验。 |

11 月 22 日退役前历史可用内存约 637 MiB、无 swap、系统盘约 24 GiB 可用。稍后退役回执确认停用和初次 V2 Beta 部署。当前先核旧栈是否仍停用、是否另有后续部署，以及 443 实际映射。这些是当时观察，当前 vCPU、内存与峰值、盘和 inode、持久卷体积、备份和恢复临时空间均 `UNKNOWN`。所有行的**当前** unit/container、PID/状态、实际代码根、运行用户、TCP/UDP 监听与绑定、存储挂载、DB/schema/server_id、日志轮转、启动方式及依赖均待主机只读取证。现场命令须在具名变更单中绑定核实后的 unit 或容器、执行顺序、反向依赖、健康验收和恢复命令。本轮没有具备可直接执行的停服清单。 [历史主机盘点](../../V2_EXISTING_ALIYUN_BACKEND_DEPLOY_AND_TEST_ADMIN_RESTORE_REPORT.md) · [随后退役与部署回执](../../V2_LEGACY_STACK_RETIREMENT_AND_BETA_CUTOVER_20261122.md) · [V2 替换方案](V2_SWAS_OLD_TO_V2_CUTOVER_PLAN.md)

本轮目标主机 SSH、DB 会话、新增业务 HTTP/WSS 请求、生产变更均为 0，未创建备份或快照。产品源码、原有历史证据和受保护工作树未动。

## 交付索引

- [API 403 与 WSS 404](V2_SWAS_API_403_AND_WSS_404_ROOT_CAUSE_REPORT.md)
- [证书续期](V2_SWAS_TLS_RENEWAL_PLAN.md)
- [服务替换与迁移](V2_SWAS_OLD_TO_V2_CUTOVER_PLAN.md)
- [备份恢复](V2_SWAS_BACKUP_AND_RECOVERY_READINESS.md)
- [Owner 发布参数](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_SWAS.md)
