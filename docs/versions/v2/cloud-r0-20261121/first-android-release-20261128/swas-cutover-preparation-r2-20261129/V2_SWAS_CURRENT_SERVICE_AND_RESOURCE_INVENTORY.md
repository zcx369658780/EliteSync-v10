# SWAS 当前服务、资源及备份库存

2026-11-29 14:31–14:34（北京时间）。进程、运行账户、精确部署目录、地址、日志路径、容器标识和持久卷映射保存在受限本机回执。已区分主机、V2 Beta 容器和 DevPilot 独立进程。

| 归属 | 现状、依赖与处置 |
| --- | --- |
| A 旧 EliteSync Laravel | 历史目录存在且 Composer lock 为 Laravel 11.48.0。旧宿主 PHP 8.4 FPM、旧 Workerman、宿主 MariaDB、Redis 均 inactive/disabled。未见单独运行的旧队列，具名旧队列 unit 和积压仍待证。历史旧发布目录及 DB/媒体保留。 |
| B 共用基础设施 | 宿主 Nginx、Docker、SSH 与 TLS 调度运行中。Nginx 持有 80/443，443 指向回环 Beta Nginx，经 FastCGI 到 Beta FPM。边缘日志记录最小化决策，按具名路径检查未发现独立 logrotate 条目。共享入口及 TLS 保持。 |
| C DevPilot | 独立 PHP、队列、Nginx、MariaDB、Redis、RTC、RTC authority、Workerman 均 active。HTTP/WebSocket/DB/Redis 使用各自回环监听，未与 Beta 混用。MariaDB、Redis、Workerman 主进程 RSS 分别约 94、7、34 MiB。配置数据与卷保持。 |
| C LiveKit | 容器运行且进程存在，保留原 TCP/UDP 监听。采样约 34 MiB，无新业务探测。 |
| D V2 Beta | `staging-app`、`staging-db`、`staging-worker`、`staging-edge` 与三盘地名入口辅助容器运行。DB 容器健康检查为 healthy。FPM 和 queue 主进程均为 www-data，DB 使用独立容器数据卷，FPM/queue 共用具名 storage 挂载。核心容器日志驱动 local，10 MiB × 3。Workerman profile 无运行容器，开关 false。两件历史隔离 DB 容器 exited，保留。 |
| 待归属 | PHP 8.3 FPM 与 FastAPI 目前 active，后者 RSS 约 91 MiB。未证明与新旧正式路径的归属，纳入保护对象。 |

Beta 的 PHP CLI 8.4.28、composer.lock Laravel 13.39.0、容器 MariaDB 10.11.19。Beta FPM、Worker 与三盘地名辅助容器 OCI revision 为 `7e0009df4fe69e48967c4fbc111717626c85ed80`，目标为 `576676421522b16d30693b0a261bb375c07880a5`。以命令、挂载与 OCI revision 衡量当前身份，目标整体部署和动态依赖尚未验收。 [版本比较](https://github.com/zcx369658780/EliteSync-v10/compare/7e0009df4fe69e48967c4fbc111717626c85ed80...576676421522b16d30693b0a261bb375c07880a5)

## 资源和备份

- SWAS 规格 2 vCPU／2 GiB／40 GiB。主机可用内存三次均约 497 MiB，总可见内存 1,613 MiB，swap 0。采样负载 0.32／0.24／0.26。根盘和 Docker 同盘，可用约 21.4 GiB，inode 可用 2,339,414。
- Beta FPM、队列、数据库、边缘内存约 34／34／147／11 MiB，对应上限 320／110／224／48 MiB。FPM 当时只见一个进程。DB 实际 buffer、连接、队列积压和高峰、FPM 并发及第三方请求能力未证。当前容量为截面观察，生产并发和长期余量保持阻断。
- 具名目录过滤到 19 件归档、SQL 或摘要文件，共 377,549,294 字节。最新观察到的 DB 文件为 11 月 23 日 22:07，39,311 字节。读到 11 月 22 日退役配对归档的 DB 3,440,493 字节及媒体归档。部分现有 sidecar 声明摘要已入私有回执，未读取备份内容、未重新核验归档字节。文件 mtime 与历史回执中的逻辑恢复点分开使用。
- 控制台明确显示当前实例快照 0。异故障域副本与可用隔离恢复目标未证，历史隔离恢复仅覆盖历史点。现行 DB/媒体配对和恢复资格 `CURRENT_MATCHED_RESTORE_NOT_VERIFIED`。 [历史备份与恢复](../swas-cutover-preparation-20261129/V2_SWAS_BACKUP_AND_RECOVERY_READINESS.md)
