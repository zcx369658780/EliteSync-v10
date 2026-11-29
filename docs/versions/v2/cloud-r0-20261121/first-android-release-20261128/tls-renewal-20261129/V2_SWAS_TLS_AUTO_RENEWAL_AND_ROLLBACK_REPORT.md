# SWAS 自动续期与回退核验报告

任务 `V2-SWAS-IP-TLS-RENEWAL-20261129`。现行机制 `UNKNOWN`，检查和演练 `NOT_RUN`，停点是 P0 维护账户认证。

| 检查项 | 历史 P1 证据 | 本次证据 |
| --- | --- | --- |
| 客户端及 lineage | Certbot 5.4.0、独立 IP SAN lineage 和短周期签发 | 主机版本、现用 lineage 与 renewal 配置 `UNKNOWN` |
| ACME | HTTP-01 webroot、80 challenge-only；历史 staging 演练通过 | 实际 webroot、现有 vhost 与挑战可达性 `UNKNOWN` |
| 自动调度 | 独立续期 timer 每日四次，最多 15 分钟随机延时且持久化；健康 timer 每半小时 | 启用状态、上次结果、下次执行 `UNKNOWN` |
| Deploy hook | 校验 SAN、配对、链和旧叶；证书链接原子切换；配置检查通过后平滑 reload；验证实际新叶，异常时回退 | 实际 hook 内容、保护路径、当前链接、加载及回退能力 `UNKNOWN` |
| 告警和回退 | 历史 staging hook、隔离回退和 OnFailure 测试告警有回执 | 本轮无告警触发、无回退演练 |

接续时先核实当前计划执行时点、最近日志摘要、现用证书应否续期和前一有效证书的可恢复性。只在配置与边界均满足时，用现有 lineage 做 staging dry-run。先审 hook，确保预演行为不会改变当前对外证书；如失败保留原证并停止正式签发。正式续期交由既有策略，无强制重复签发。Nginx 仅允许在配置检查通过后平滑 reload。若安装或加载失败，按已验证的旧有效证书引用及现有保护权限恢复，重新检查配置后才加载，随后回读对外摘要。历史记录尚不能批准使用旧叶。timer 或 hook 必须改动时提交具名差异，等待 Owner 决策。

[历史签发、续期与告警索引](../../V2_P1_PUBLIC_HTTPS_OWNER_WEB_HANDOFF_20261123.md) · [既有续期方案](../swas-cutover-preparation-20261129/V2_SWAS_TLS_RENEWAL_PLAN.md) · [执行报告](V2_SWAS_TLS_RENEWAL_EXECUTION_REPORT.md)
