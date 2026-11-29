# SWAS 公网 IPv4 TLS 证书回执

任务 `V2-SWAS-IP-TLS-RENEWAL-20261129`。所有日期使用北京时间。

| 项目 | 实际观察 |
| --- | --- |
| 续期前一代证书 | 保留两组保护权限和配对均通过的副本。两组叶摘要相同，且与 11 月 23 日的 P1 原证相同。有效至 2026-11-29 22:03:00。 |
| 自然续期后证书 | 摘要与上一代不同。与上轮 E04、当前 Certbot lineage、Nginx 受保护引用、主机无 SNI 及本轮 Windows/Android 握手完全一致。当前任务在已生效状态下开始并结束。精确叶 SHA-256 留在私有回执。 |
| 生效期间 | 2026-11-26 17:23:25 至 **2026-12-03 09:23:24**。 |
| 身份和信任 | Let’s Encrypt YE1，Subject 为空，SAN 的 `iPAddress` 精确匹配目标 IPv4。服务器无 SNI 握手通过标准证书验证，并接收到四张链证书。Windows `SslStream` 默认信任、IP 端点验证和 X.509 链构建通过，两次握手均为 TLS 1.3，验证链各四张。 |
| Android | API 36 隔离模拟器的 Android 平台默认 TLS 工厂、HTTPS 端点校验和叶证书有效期检查通过。分别完成两次 TLS 1.3 握手，四张链证书，精确 IP SAN，叶摘要一致。 |
| Android 验证路径 | AVD 直接接公网时在 TCP 层返回 `ENETUNREACH`。经临时本机 ADB TCP 字节中继后，初次独立 ART 启动缺少 Android JNI，随后以 `app_process` 完成。TLS 仍由 Android 与同一 SWAS 公网端点端到端完成，证书与公开 CA 信任由 Android 自行验证。短时探针及中继已撤除，隔离模拟器已停止。 |
| 业务状态 | API 403、WSS 404 为上轮观察。TLS 检查没有发送 HTTP GET 或 WebSocket Upgrade。下载服务证书 `NOT_RUN`。 |

私有证据含 `p1-server-tls-inventory.json`、`p1-windows-tls.json`、`p4-installed-chain-and-nginx.json`、`p5-android-system-trust-app-process.json` 及独立中继收发回执。历史 E04 及首次 P0 阻断记录继续保留。 [E04 索引](../production-readonly-20261129/V2_PRODUCTION_READONLY_EVIDENCE_INDEX.md) · [执行报告](V2_SWAS_TLS_RENEWAL_EXECUTION_REPORT.md)
