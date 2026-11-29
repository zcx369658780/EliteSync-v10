# EliteSync V2 公网 IPv4 和 TLS 兼容性

## 正式连接约束

- Production Release 的 API 和聊天端点分别要求 `https://<批准的 ECS 公网IPv4>/`、`wss://<同一IPv4>/`。Gradle、Dart 和 Python 均拒绝 DNS 作为正式 API/WSS、明文、userinfo、显式端口、额外路径、查询和 fragment。只接受四段无前导零的规范十进制 IPv4。旧 QA 的回环路由和证书仍留在对应的调试构建。
- 排除当前网、私网、回环、运营商共享、链路本地、基准测试、文档、IANA 特殊用途、组播和高位保留网段。公共格式校验无法证明某地址实际分配给目标 ECS，仍由 Owner 核实云实例和公网地址绑定。测试向量使用公开地址格式样本，测试全程无端点请求。
- APK 下载可用合法公网 IPv4 或另验 DNS 域名。PHP 校验正式下载 URL 语法，允许实际静态路径，禁止查询、fragment、userinfo，以及非标准端口；公网 IPv4 不接受显式端口。工具要求规范下载 origin 和不可变 `/downloads/` 路径。服务器公网 IPv4、SSH 主机指纹与 HTTPS 叶证书分别核验。

## TLS 收据与闭锁

| 端点 | 后续需提供的具名证据 | 构建及运行约束 |
| --- | --- | --- |
| HTTPS API | 当前批准的 origin、真实 X.509 `iPAddress` SAN、叶证书 SHA-256、带时区的有效期、Android 系统信任、API 响应与实际后端标识 | Python 检查收据有效期、服务、SAN 类型、信任及指纹格式。Gradle 要求该服务独立收据引用、精确 IP SAN 和指纹。Android 原生与 Flutter 正式传输保持系统信任、禁止不可信 origin 和降级。 |
| WSS | 同 IPv4 的独立 TLS 收据，加合法会话下的 Upgrade 与应用层授权结果 | Python 要求已核实 Android 系统信任与已授权连通，Gradle 独立校验相同 IP SAN。生产聊天用受限 bearer，继续遵循账号及聊天权限。 |
| HTTPS APK | 独立下载 origin、对应 iPAddress SAN 或经验证 DNS SAN、有效期和系统信任、叶证书 SHA-256、静态路径与 APK 摘要 | Python 在线阶段使用默认系统信任和 TLS 主机校验，匹配批准的叶证书指纹才发送 GET，仅接受直接 200，之后校验 APK SHA-256。证书指纹错误、响应非 200 或 APK 摘要不一致均终止。 |

私有配置保留 `endpointEvidence.status`、`reference`、独立 `apiTls` / `wsTls` / `downloadTls`。每项包含 `origin`、`reference`、`certificateSha256`、`notBefore`、`notAfter`、`systemTrustVerified`。公网 IP 提交 `ipAddressSans`，DNS 下载提交 `dnsSanVerified`。API/WSS 同时要求 `androidSystemTrustVerified`，WSS 要求 `authorizedUpgradeVerified`。收据输入由后续已授权核验产生。Gradle 消费已核收据字段，离线校验不建立 TLS 信任。APK 运行仍由系统验证信任链和地址匹配。

本轮现行 ECS IP、真正证书、Android 系统信任链和 WSS 仍为 `UNKNOWN`。若目标证书只含域名 SAN、IP SAN 不符、过期或系统不信任，正式构建继续阻断，由 Owner 决定修复。旧脚本 IP 未用于产品配置。正式 APK 尚待独立核对二进制、合并 Manifest 和运行时信任。 [测试证据](V2_RELEASE_R2_TEST_EVIDENCE_INDEX.md) · [R1 生产只读计划](../r1-20261129/V2_PRODUCTION_ENDPOINT_AND_BACKEND_PREFLIGHT_PLAN.md)
