# SWAS 公网 IPv4 TLS 续期方案

任务 `V2-SWAS-BACKEND-DIAGNOSTIC-AND-CUTOVER-PREP-R1-20261129`，2026-11-29。方案待审，续期、签发和 reload 均 `NOT_RUN`。时间使用北京时间。

## 当前证据

| 核查项 | 结论 |
| --- | --- |
| API TLS | 上轮标准 Windows 信任验证通过，叶证书唯一 SAN 为目标 IPv4 的 `iPAddress`，签发者 Let’s Encrypt YE1，验证链 4 张。 |
| WSS TLS | 上轮独立握手结果与 API 叶证书相同，Windows 信任及 IP SAN 通过。Upgrade 返回 404，见根因报告。 |
| 当前叶证书 | 上轮观测的有效期为 2026-11-26 17:23:25 至 **2026-12-03 09:23:24**。核对 E04 与 11 月 23 日 P1 签发原证，叶证书摘要不同，已证入口曾换叶。轮换是定时续期、手动签发或其他切换，仍为 `UNKNOWN`。 |
| 现行主机证据 | 443 选定的证书路径、live lineage 指向、Certbot 版本、续期单元最近与下次运行、hook 结果及挑战可达性 `UNKNOWN`。上轮 TLS 只能识别对外叶证书和链。 |
| 下载 TLS 与文件映射 | 下载源未定，证书、映射和实际文件 `NOT_RUN`。独立域名须独立验 DNS、域名 SAN 与系统信任，IP 下载须用精确 IP SAN。 |
| Android 系统信任 | `ANDROID_SYSTEM_TRUST_PENDING`。 |

历史 P1 采用独立 Certbot 5.4.0 IP lineage、TCP 80 仅开放 ACME challenge 路径、每日四次续期检查（含持久计时与随机延迟）、每半小时健康检查，以及成功的 staging hook 演练和原子链接回退演练。已回核 P1 的签发、激活、续期演练回执摘要。现行 timer、路径和真实告警送达须从可信运维资料或获准的只读主机会话取证。续期应在应用替换之前独立验收。 [历史 P1 回执索引](../../V2_P1_PUBLIC_HTTPS_OWNER_WEB_HANDOFF_20261123.md) · [生产只读证据索引](../production-readonly-20261129/V2_PRODUCTION_READONLY_EVIDENCE_INDEX.md)

## 续期和切换步骤（未来授权）

1. 核实目标 SWAS 与 IPv4 绑定、Nginx 的 443 默认站点、无 SNI 时实际命中的证书、续期配置与 timer。读取配置路径和状态的最小摘要。先确认既有 80 上的 ACME webroot 及与其他 vhost 的优先级。保留源限制、管理和激活路由保护。
2. 如现有 IP lineage、发现的 Certbot 版本及 timer 均正确，沿用独立 lineage。修复时验证客户端支持 IP 签发和 ACME `shortlived` profile（已验证历史版本为 5.4.0）。沿用 `webroot` 和 HTTP-01，TCP 80 仅使 CA 能读取该 IPv4 上的 `/.well-known/acme-challenge/`，其余路由维持原有受限行为。该 IP 验证方式无域名或 DNS 记录前置要求。候选证书 SAN 必须为同一 IPv4 的 X.509 `iPAddress`，独立检查有效期、私钥匹配、链文件顺序和可信根。另选域名或 CA 会改变核验证据，须由 Owner 决定。
3. 先在隔离环境演练验证和部署 hook。生产签发与加载使用已批准的路径和权限，协同处理定时任务与人工变更。候选证书与密钥放入独立版本目录，保留保护权限。完整通过身份、证书链和配置检查后，原子切换证书配对引用，执行 `nginx -t`。通过后使用现机已核管理方式平滑 reload，核实控制进程、旧连接与新 worker。失败时恢复前一组已验证引用，检查配置，必要时平滑加载旧组；若旧证书已过期或身份不符，保持发布阻断，进入独立 TLS 故障处置。
4. 在单独批准的验收窗口分别验证 API、WSS 和下载 HTTPS。对 IP 字面地址验证正常客户端行为及无 SNI 的 443 默认路径，以 Windows 和独立 Android 系统默认信任校验精确 IP SAN、完整链、有效期及新叶摘要。禁止关闭校验或引入 QA CA。另行核验 API 业务 JSON、具名 WSS Upgrade 和下载字节。记录每个入口、校验时刻、结果与受限证据索引。
5. 候选监控阈值为剩余 72 小时告警、48 小时升级、24 小时紧急处置，结合短周期证书和现行告警责任人确认。监控对外实际叶摘要应与经批准的部署摘要相符，覆盖 timer、挑战、hook、平滑加载及证书期限。单次换叶已证，需持续记录每次签发到成功加载的闭环。在到期前优先由 Owner 决定是否授权仅针对证书的核验或续期处置窗口。

[Certbot IP 证书说明](https://letsencrypt.org/2026/03/11/shorter-certs-certbot) · [ACME 验证方式](https://letsencrypt.org/docs/challenge-types/) · [NGINX 平滑加载](https://nginx.org/en/docs/control.html)
