# SWAS 公网 IPv4 TLS 证书回执

任务 `V2-SWAS-IP-TLS-RENEWAL-20261129`，2026-11-29。P0 维护账户认证阻断。证书数据仅有前一任务 E04，日期为北京时间。

| 验收项 | 上轮 E04 | 本轮 |
| --- | --- | --- |
| 变更前叶证书 SHA-256 | API 和 WSS 的叶证书摘要相同，精确值保留在私有 E04 | 现场变更前证书 `UNKNOWN`，未握手 |
| 变更后叶证书 SHA-256 | — | `NOT_RUN`，本任务未产生新叶证书 |
| iPAddress SAN 和颁发机构 | 精确匹配控制台所核的 IPv4，Let’s Encrypt YE1 | `NOT_RUN` |
| notBefore / notAfter | 2026-11-26 17:23:25 / **2026-12-03 09:23:24** | 当前对外有效期 `UNKNOWN` |
| 信任链 | 上轮 API 与 WSS 分别通过 Windows 主机的证书验证，验证链各 4 张含叶证书 | Windows 新握手、无 SNI 对照与链核验 `NOT_RUN` |
| Nginx 路径及证书和私钥配对 | — | `UNKNOWN` |
| Android 默认信任 | 待验 | `ANDROID_SYSTEM_TRUST_PENDING` |
| 下载服务证书 | — | `NOT_RUN`，独立发布前置 |

E04 叶证书摘要与 11 月 23 日原叶不同，证明之前公网入口曾换叶。当前证书、自然续期、旧证书是否还能回退均待现场证据。恢复后对同一 IP 分别验证 API 和 WSS 的 TLS，校验完整公开 CA 信任链、证书有效期、精确 IP SAN 和已安装摘要。Android 使用隔离模拟器及系统默认信任。业务 GET 与匿名 Upgrade 沿用上轮 403/404 记录。 [E04 索引](../production-readonly-20261129/V2_PRODUCTION_READONLY_EVIDENCE_INDEX.md) · [执行报告](V2_SWAS_TLS_RENEWAL_EXECUTION_REPORT.md)
