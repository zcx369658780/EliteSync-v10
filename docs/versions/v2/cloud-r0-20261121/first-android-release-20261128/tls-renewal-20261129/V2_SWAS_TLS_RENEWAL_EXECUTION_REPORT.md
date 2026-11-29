# SWAS 公网 IPv4 TLS 续期执行报告

任务 `V2-SWAS-IP-TLS-RENEWAL-20261129`，北京时间 2026-11-29。

**`V2_SWAS_TLS_RENEWAL_PASS`。** 续核确认目标 SWAS 已在 11 月 26 日通过现有机制完成自然续期及加载。当前叶证书由 Let’s Encrypt YE1 签发，有效至 **2026-12-03 09:23:24**。本轮复验现有续期路径及应用状态，正式签发、Nginx reload、restart 均为 0 次。

| 阶段 | 判定与证据 |
| --- | --- |
| P0 生产和维护身份 | PASS。已登录 SWAS 控制台的华东 2（上海）实例与公网 IPv4 匹配 E04。Owner 从当前实例的 Workbench 读取的 ED25519 和 RSA 指纹与本机 `known_hosts` 精确匹配。本机已有维护密钥及 ACL 通过。收到 Owner 的既有 root 维护入参后，用 ED25519、`StrictHostKeyChecking=yes`、禁用额外身份及自动更新主机密钥完成连接，实际维护 UID 为 0。 |
| P1 当前机制 | PASS。现机 Certbot 5.4.0，既有独立 IP lineage、原受信 CA、`shortlived`、HTTP-01 webroot 与 80 验证路由一致。Nginx 单一 IPv4 443 站点引用原受保护证书路径。当前 lineage、受保护证书和线上叶证书摘要一致，证书与私钥配对通过。 |
| P2 预演 | PASS。现有 lineage ACME staging dry-run 退出 0，确认模拟续期成功。活跃证书链接、leaf、续期配置和 Nginx 站点摘要前后一致。预演未执行生产 deploy hook。六个现行续期/部署/验证脚本的摘要与既有批准版一致，当前 hook 在 11 月 26 日实载新叶成功。 |
| P3 正式签发 | `SKIPPED_ALREADY_AUTORENEWED`。11 月 26 日 18:22 续期和新叶加载的日志已核。11 月 29 日 12:27 计划运行成功，Certbot 判定尚未到下次续期。 |
| P4 安装与 Nginx | PASS。现有证书和密钥路径、配对、上游 TLS 验证、`nginx -t -q`、运行状态和无 SNI 握手均通过。现行 Nginx 已加载并对外服务，当前任务以安装状态读回验收。 |
| P5 证书信任 | PASS。Windows API/WSS 两次独立 TLS 握手通过。隔离 Android 36 模拟器通过本机透明 TCP 中继做两次 Android 默认 trust 校验，证书标识仍为目标公网 IPv4，叶摘要与 Windows 一致。该 AVD 的直接路由报 `ENETUNREACH`，中继未终止 TLS。 |
| P6 调度及回退 | PASS（当前机制核验）。续期和健康 timer 均启用并正常运行，OnFailure 单元已加载。历史真实成功加载、历史回退演练及告警回执保留。本轮未注入生产故障重演。 |
| API 403 与 WSS 404 | 继承历史观察，根因 `UNKNOWN`，本轮业务 GET 与 Upgrade 均为 0 次。TLS 实证不证明 Laravel 或 Workerman 业务可用。 |

活动 Git 根 `D:/EliteSync/development/v2-cloud-r0-20261121`，origin `git@github.com:zcx369658780/EliteSync-v10.git`，分支 `codex/v2-function-completion-20261121`。本次续核以首次停点提交 `428a605d3502ea60ae8832dfe80fb4c4c90064a6` 为父基线。固定产品源码 `576676421522b16d30693b0a261bb375c07880a5`，tree `18bed68a50976a0a9a5e1d7db6b49c8b6edcd1ec`。只更新脱敏文档。正式 APK `NOT_BUILT`，生产后端切换、APK 上传及版本激活 `NOT_AUTHORIZED`。待网页 GPT 独立审阅。

## 首次 P0 停点（历史）

主机身份通过。Workbench 账户 `admin` 使用本机既有密钥的独立 SSH 尝试被拒绝，返回 `Permission denied (publickey)`，退出 255。首次停在认证请求，未执行生产命令。续核使用 Owner 明示的既有维护路径通过。私有 E04 和 P0 续核回执保留精确地址与身份信息。

[证书回执](V2_SWAS_TLS_CERTIFICATE_RECEIPT.md) · [自动续期与回退](V2_SWAS_TLS_AUTO_RENEWAL_AND_ROLLBACK_REPORT.md)
