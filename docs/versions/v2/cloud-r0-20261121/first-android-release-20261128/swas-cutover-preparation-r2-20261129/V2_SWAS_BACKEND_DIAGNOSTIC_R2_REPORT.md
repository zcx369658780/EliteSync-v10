# SWAS 后端诊断与替换准备 R2

任务 `V2-SWAS-BACKEND-DIAGNOSTIC-R2-20261129`，北京时间 2026-11-29。

**`V2_SWAS_BACKEND_DIAGNOSTIC_R2_DELIVERED / ADVISOR_REVIEW_PENDING`。** 已证实历史 APP 403 由宿主 Nginx 来源规则直接返回。历史 WSS 404 由同一入口在转发前拒绝 Upgrade，V2 Beta 当前也没有启用 Workerman。固定发布源码尚未部署。方案 B 保持切换前阻断。

| 项目 | 现场结果 |
| --- | --- |
| R2-01 身份 | Owner 为本轮单独授权既有 root 只读。上海 SWAS 控制台与 E04 绑定一致，ED25519/RSA 本机摘要精确匹配已由可信控制台核实的主机指纹。连接使用 `StrictHostKeyChecking=yes`、ED25519 和既有具名本机密钥。 |
| R2-02/03 根因 | 11:03:07 同批日志，两条 `app / denied / 403 / none`，一条 `closed / unclassified / 404 / none`。Nginx 站点摘要与 TLS 专项一致，运行 worker 晚于配置修改。在唯一允许的一次内部健康 GET 中，受信回环 Beta 返回 JSON 200。 |
| R2-04 现机 | V2 Beta FPM、DB、队列、边缘与既有三盘地名辅助容器运行。旧专属 WebSocket 与旧宿主 PHP 8.4 FPM、MariaDB、Redis 仍停用。DevPilot、LiveKit 和待归属服务存续。主机三次采样约 497 MiB 可用内存、无 swap，未证明生产容量。 |
| R2-05 数据 | 没有独立核验的只读数据库账户。SQL 会话与 SQL 元数据采集为 0，现行库结构差和发布历史 `UNKNOWN`。已通过容器元数据识别 V2 Beta 数据与媒体归属。 |
| R2-06 请求 | 1 次内部 HTTPS health GET，0 次公网业务 GET，0 次 Upgrade，0 次真实用户或 Token 使用。精确目标和退出码留私有回执。 |
| R2-07 TLS | `V2_SWAS_TLS_RENEWAL_PASS`，当前证书到期 12 月 3 日 09:23:24。续期和健康 timer 均 enabled/active，上次都成功。未触发续期或 reload。 |
| R2-08 候选与方案 | Beta FPM 与队列镜像 revision 为 `7e0009df4fe69e48967c4fbc111717626c85ed80`。目标固定源码 `576676421522b16d30693b0a261bb375c07880a5`，tree `18bed68a50976a0a9a5e1d7db6b49c8b6edcd1ec`。先隔离验收，收齐迁移、容量和恢复证据后再决定切换。 |
| R2-09/10 恢复及切换 | 控制台当前实例快照 0。主机归档及部分摘要声明存在。当前配对恢复、异故障域副本及隔离恢复目标未签收，仍为 `CURRENT_MATCHED_RESTORE_NOT_VERIFIED`。 |

开工 Git 根 `D:/EliteSync/development/v2-cloud-r0-20261121`，分支 `codex/v2-function-completion-20261121`，origin `git@github.com:zcx369658780/EliteSync-v10.git`。本地/远端 HEAD `bd63ab652b754313df786bb085b98dc35d404f6c`，tree `a4c7788780cf887a29f0b4984ed8f9f4947f5fc1`，工作树和暂存区干净。独立旧仓 dirty main 受保护。

## 交付索引

- [API 与 WSS 根因](V2_SWAS_API_403_WSS_404_FINAL_DIAGNOSIS.md)
- [现机服务、资源及备份库存](V2_SWAS_CURRENT_SERVICE_AND_RESOURCE_INVENTORY.md)
- [数据库和媒体迁移映射](V2_SWAS_DATABASE_MEDIA_MIGRATION_MAP.md)
- [具名切换与回滚](V2_SWAS_CUTOVER_EXECUTION_AND_ROLLBACK_PLAN.md)
- [Owner 参数](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_SWAS_R2.md)

私有原证按顺序保留控制台与授权、TLS/入口、服务资源、备份与日志、请求关联和运行配置六份 JSON。正式 APK `NOT_BUILT`。生产部署、旧版停服和生产迁移 `NOT_AUTHORIZED`。本轮没有变更生产配置、服务、DB、备份和版本。 [R1 诊断](../swas-cutover-preparation-20261129/V2_SWAS_SERVICE_DIAGNOSTIC_REPORT.md) · [TLS 执行报告](../tls-renewal-20261129/V2_SWAS_TLS_RENEWAL_EXECUTION_REPORT.md)
