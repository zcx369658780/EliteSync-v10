# SWAS API 403 与 WSS 404 根因调查

## 观察与判定

| 请求 | 上轮已观察 | 此轮结论 |
| --- | --- | --- |
| `GET /api/v1/app/health` | 一次 403，非 JSON | `UNKNOWN`。固定 V2 为公开 GET，未取得 Laravel JSON 或 DB 查询结果。 |
| `GET /api/v1/app/version/check` | 一次 403，非 JSON | `UNKNOWN`。固定 V2 为公开 GET，未取得 stable 记录。 |
| 匿名 WSS Upgrade | 一次 404，未升级，未发送业务帧 | `UNKNOWN`。无法区分 Workerman 未运行、转发错误、进 HTTP Stub、服务或路径不匹配、其他现场原因。 |

本轮没有重发请求。两个 API 和 WSS 的证书观察只证明当时握手与 Windows 信任链。 [生产只读核验](../production-readonly-20261129/V2_PRODUCTION_READONLY_PREFLIGHT_REPORT.md)

## 历史机制与固定源码

1. **403 首要核对项**。固定仓库的受限 edge 模板把两个 GET/HEAD 归为 APP 路由。根据底层来源地址查 allowlist 后，来源标志为 0 时直接返回 403。历史 P1 配置确有受限来源机制。当前命中的 443 server/Host、实际来源判定、Nginx 生成或上游返回以及 WAF/代理状态仍 `UNKNOWN`。 [固定受限入口模板](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/services/backend-laravel/docker/shared-staging/restricted-edge/nginx.conf.in) · [历史 P1 交接](../../V2_P1_PUBLIC_HTTPS_OWNER_WEB_HANDOFF_20261123.md)
2. **404 首要核对项**。同一历史模板在 server 层直接拒绝任何带 Upgrade 的请求，转发块也清空 Upgrade/Connection。若当前选中的站点仍是该配置，增加 Workerman location 前需处理该限制的精确作用域。固定 V2 Laravel 的同路径 GET 是 HTTP 兼容 Stub。匿名 404 无法区分上述入口或 Workerman 状态。 [固定 HTTP Stub](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/services/backend-laravel/app/Http/Controllers/Api/V1/MessageController.php)
3. **路径合同**。Flutter 的 `resolveChatSocketBaseUrl` 使用发布 WSS origin，数据源构造 `/api/v1/messages/ws/{selfId}?peer_id={peerId}` 和 Authorization Bearer。Workerman 的 `chat:ws` 识别该路径并校验双方账号、令牌及聊天权限，命令入口受 `websocket_capability_enabled` 门控。默认仅回环监听，实际监听与 Nginx path rewrite 未取得。 [客户端数据源](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/features/chat/data/datasource/chat_socket_data_source.dart) · [Workerman 命令](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/services/backend-laravel/app/Console/Commands/ChatWebsocketServerCommand.php)

## 关联取证与待审修正

- 身份门通过后，以 E04 已有请求时点为界只读核实 Nginx 已加载站点、443 默认 vhost 和 IP Host 匹配，按生效顺序核查 `/api/`、WSS、FastCGI、反代、allow/deny、auth_basic、real-IP 信任、WAF、路由及来源映射。读取已脱敏的配置摘要和目标处日志，过滤 Cookie、Token、来源 IP、完整请求 URL/查询和账户标识。
- 关联当时请求的时间、状态、路由类别、request ID、upstream_status 和脱敏 upstream 标识。结合 WAF 判决、Nginx 规则、PHP-FPM 与 Laravel 同时点状态识别返回层，区分直接拒绝、上游拒绝及应用返回。历史 edge 默认关闭 access log，日志缺失无法证明请求没有到达。若留存不足，先明确证据缺口，再为具名窗口申请最小关联观测。
- Workerman 核实当前 unit/container、真实执行命令摘要、PID、监听、能力开关、退出记录和最小日志。对照 443 实际 location 优先级、路径保留、HTTP/1.1、Upgrade/Connection、Authorization 透传、超时和回环上游。分别验证正向授权对和匿名、过期令牌、无权关系拒绝。未来运行验收须单独授权隔离身份；本轮保持零新增请求、零 Token 使用和零数据写入。
- 如果后续证实是历史隔离规则生效，先选定并验收发布访问模型。仅调整批准的健康、版本、登录等 APP 路由与具名 WSS 转发范围，保留管理、激活、私有附件鉴权和未知路由拒绝。WSS 根据实际网关绑定在精确路径保留 Upgrade、路径和认证语义，避免命中 PHP Stub；回环上游不公开直连。 [NGINX WebSocket 转发](https://nginx.org/en/docs/http/websocket.html)

本轮 SSH 前置证据不足，生效配置及具名日志均 `NOT_RUN`，未向现机提出配置变更。 [SSH 状态](V2_SWAS_SERVICE_DIAGNOSTIC_REPORT.md)
