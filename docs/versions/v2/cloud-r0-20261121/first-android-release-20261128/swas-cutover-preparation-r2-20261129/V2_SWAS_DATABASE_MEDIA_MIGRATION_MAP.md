# SWAS 数据库与媒体迁移映射

本轮未发现独立核验的只读数据库身份，SQL 查询 0。现行真实 schema、migration ledger、索引、发布记录和账号数据保持 `UNKNOWN`。服务归属与运行版本只能由服务、容器和挂载证据支持。 [服务盘点](V2_SWAS_CURRENT_SERVICE_AND_RESOURCE_INVENTORY.md)

| 来源或数据域 | 现有证据 | 目标映射与验收 |
| --- | --- | --- |
| 退役的旧业务数据 | 旧宿主 MariaDB 停用，历史双 schema、逻辑归档和媒体回执保留。当前 datadir/归档角色见私有索引。 | 以单独批准的配对备份恢复到隔离目标，对比 table/column/index、排序规则、引擎、外键及迁移账。当前旧库 schema 差未证。 |
| V2 Beta 与历史隔离库 | Beta 独立 MariaDB 容器、配置目标 schema 和启动 server_id 已私有入账。FPM/queue 共用 Beta 私有 storage。具名历史隔离恢复容器已退出。 | 绑定正式候选专属 DB/schema、最小权限账户与独立媒体映射。保护 Beta 中既有受控记录及历史隔离卷，避免覆盖或掺入合成账号。 |
| DevPilot DB/Redis | 独立管理单元和回环 listener，当前与 Beta 归属可区分。 | 保持服务与私有数据，实际 DB server_id、Redis 资源及消费者待具名核对。禁止用 DevPilot 数据填充正式库。 |
| `users`、资料、凭据 | 本轮未读用户 ID、个人资料、密码或哈希。R1 有旧库历史恢复与有限具名管理员映射。 | 优先保留原 ID、身份约束、停用/撤回、所有权。若 ID、手机等唯一键冲突，冻结该组并以授权映射处理。只对算法/字段合同在隔离环境做兼容核验，必要时要求用户重新登录。Sanctum token 与 device/session 的代际、撤销、权限和到期分别验收。 |
| 会话、文字、图片、媒体 | 固定 V2 含对话、消息、附件、资产及上传幂等字段。现场旧键/文件映射和完整性待证。 | 保留消息和附件 ID、参与者、关联键、disk/object key、时间、删除状态、幂等键及私有读权。先核复合唯一索引冲突和孤立引用，验证对端读回及发送端状态。媒体保持私有，公开下载目录独立。 |
| 权限与协议 | 固定源码有 Connection、Messaging Consent、好友、拉黑、隐藏与 R04-A 门禁。Beta revision 较早。 | 按原始状态、撤销及代际迁移，冲突和缺失权限保持受限。固定候选验证普通注册门禁、本人访问和越权拒绝。禁止凭旧登记推断新增授权。 |
| 发布及审计 | 回环健康里的版本字段来自应用配置，活动 stable、历史 code、审计和制品 SHA 尚待证。 | 仅用独立只读账户查看具名发布结构和最小必要字段，保留唯一性、审计修订及已发布谱系。正式激活另行批准。 |

兼容性演练使用 PHP 8.4、Laravel 13、MariaDB 10.11 的固定候选，校对 PDO/InnoDB、锁、磁盘及索引重入。三盘引擎另核 PHP 依赖、Node 和 CPython 锁、内核文件、挂载权限、出站禁用或受控合同。隔离端先使用合成数据验证迁移和恢复，再按 Owner 具名批准校对业务备份。 [既有依赖与迁移清单](../r1-20261129/V2_PRODUCTION_ENDPOINT_AND_BACKEND_PREFLIGHT_PLAN.md) · [固定功能范围](../scope-closeout-20261129/V2_PRODUCTION_FEATURE_AVAILABILITY_MATRIX.md)
