# SWAS 方案 B 切换执行与回滚

状态 `PRODUCTION_CUTOVER_NOT_AUTHORIZED`。方案 B 先在隔离目标证明固定候选的迁移、权限和容量，再在计划窗口将既有 SWAS 入口交给 V2。当前宿主已有 DevPilot、LiveKit、受限 Beta 及其他活动进程，避免让整套候选和旧服务无限期同驻。

## 未来执行顺序

1. 冻结固定代码、制品及配置身份，确认独立只读 DB 账户。对照当前 schema、媒体归属、发布历史和在用旧客户端。批准维护窗口、操作人、依赖、风险、RPO/RTO 和停写规则。
2. 取当前 DB、私有媒体与配置的同一恢复点，清点行、外键和媒体对象，记录 SHA-256、大小及备份时点。验异故障域副本、空白隔离恢复目标、恢复耗时、关键用户和媒体引用。通过后冻结恢复点。现场 snapshot 0，历史恢复不可代替当前资格。
3. 先在隔离目标验证迁移，确认实际版本、FPM/DB/队列/Workerman、初始容量和流量峰值。批准小范围入口后在窗口冻结写入并排空具名旧队列。已 inactive 的旧服务无需再停。Beta、DevPilot 与 LiveKit 保留独立身份。
4. 按已经审阅的源和目标身份执行批准的迁移/接入。依次确认数据库版本/读权和 schema，启动固定 V2 FPM、队列及需具名启用的 Workerman，最后核对入口和证书状态。只切获批站点，保留原配置和可逆链接。
5. 用隔离合成身份验健康、登录、文字/图片收发和历史、关系权限、R04-A、WSS 成功及拒绝、旧客户端兼容、DevPilot 和 LiveKit 健康。达到窗口阈值再开放正式写入。APK 构建、上传、激活各自批准。

## 具名操作与反向步骤模板

下表是将来变更单中的命令模板。执行前须由私有盘点绑定具体 unit、Compose project、制品和配置，核对需要启动/停止的真实实例。未归属或共享服务无停用命令。

| 对象 | 前置、依赖与检查 | 未来反向步骤 |
| --- | --- | --- |
| A 旧 Laravel/旧 FPM、旧队列、旧 Workerman | 先核当前写入口与专属 unit。记录 `systemctl show <old-unit>` 各项。若真实仍运行且归属证明完成，入口先停写，再查批准的队列计数和归属，单独确认后用 `systemctl stop <old-unit>`。 | 仅恢复切换前原为 active 的旧专属 unit，`systemctl start <same-old-unit>`，恢复旧入口并验同版登录、权限与依赖。当前已 inactive 的服务保持退役态。 |
| B 宿主 Nginx / Docker / SSH / TLS | 先核所选 vhost、代理和 TLS 配对。窗口内变更仅限已批准的站点引用，`nginx -t` 通过后由既有管理方式 `systemctl reload nginx`。Docker、SSH、TLS 调度继续运行。 | 恢复已核摘要的原站点引用，再执行 `nginx -t` 与平滑 reload，回读原站点和专属入口。不得重启共用进程。 |
| B MariaDB 和 Redis | 旧宿主单元目前 inactive。正式候选选用既有基础设施或专属进程由容量和所有权决定。先核最小权限、实际库身份、资源和恢复点。 | 停止新写并按保护界限恢复原 DB/队列绑定。只有获得覆盖授权及可恢复性证据后才恢复配对备份。共享或保留库禁停。 |
| C DevPilot、LiveKit 和未归属服务 | 前后读回保留进程、监听和健康基线。PHP 8.3 FPM/FastAPI 等随同保护。 | 若受影响，先撤销本次入口/新候选变更，再按保护对象原运行身份由 Owner 决策。 |
| D 正式 V2 FPM、DB、队列、Workerman、边缘 | 固定候选使用独立项目和卷，验证 DB 上游后按依赖启用。Compose 路径经验证时使用 `docker compose -p <approved-project> -f <approved-file> up -d <named-service>` 逐个启动并检查真实状态。WSS 单独验证鉴权和证书。 | 停止候选写入后用 `docker compose -p <approved-project> -f <approved-file> stop <same-service>` 回收具名新增服务，保留卷。恢复原已签收入口，避免双写和旧 APK 错误推荐。 |

开放写入前发现失败，恢复原配置、入口和经验证的 DB 绑定。已开放后先保存新写入与审计，隔离比对增量和媒体，Owner 单独批准任何覆盖式回滚。首发没有可用同签名回滚 APK 时采用暂停更新及高版本修复包策略。 [数据迁移映射](V2_SWAS_DATABASE_MEDIA_MIGRATION_MAP.md) · [R2 首发和回滚](../r2-20261129/V2_FIRST_RELEASE_ACTIVATION_AND_ROLLBACK_DESIGN.md)
