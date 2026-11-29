# SWAS API 403 与 WSS 404 根因

## API 403

**宿主 Nginx 来源 allowlist 直接拒绝。** 唯一 IPv4 443 站点为 IP 字面 Host 入口，Host 不符的规则返回 421。TLS 专项证实无 SNI 端点命中该站点，本轮站点摘要相同，运行 worker 启动晚于该文件最新修改。两个公开 API 路由均判定为 APP，`$es_v2_app_source` 根据 `$realip_remote_addr` 匹配一个私有来源条目，默认 0。来源判定为 0 时直接 403。配置解析未发现该路径的额外 auth、代理来源覆盖或 WAF 模块指令。云侧有无其他 WAF 关联仍为 `UNKNOWN`。 [固定源路由](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/services/backend-laravel/routes/api.php)

E04 客户端执行时间 11:03:05。宿主最小化 access log 在 11:03:07 记录两条 `route=app, source=denied, status=403, upstream=none`，耗时 0.000 秒。日志格式保留时间、路由类别、来源结果、状态、上游分类、耗时，无法独立给出每条具体 URI 和请求 ID。与 E04 同一时间及两条响应交叉对应，直接拒绝在 Laravel 和 PHP-FPM 之前。

一次具名回环校验于 **14:32:51** 通过既有信任证书与预期 Host 请求 `GET /api/v1/app/health`，curl 退出 0，HTTP 200、JSON `status=ok`，更新配置字段 `app_version=0.07.04`。宿主放行路径为标准 HTTPS 回环代理，Beta Nginx 普通 location 转 FastCGI。该检查佐证当时上游健康，不能据此确定运行 Git 版本或数据库发布记录。公网新增 GET 0。

## WSS 404

**归类 E。宿主 Nginx 的全站 Upgrade 拒绝规则先于转发。** 同秒日志有 `route=closed, source=unclassified, status=404, upstream=none`，与 E04 唯一匿名 Upgrade 及路径相符。该站点还会对闭合路由直接 404，普通代理清空 Upgrade/Connection。它不会把这次请求转给 Beta、Workerman 或 Laravel Stub。

**另经盘点确认 A。当前 V2 Beta 无 Workerman 容器，配置的能力开关为 false，未见 Laravel 配置缓存。** Beta 内层 Nginx 具名数字用户路径由专用规则匹配，有 HTTP/1.1 和 Upgrade、Connection、Authorization 转发，代理超时连接 3 秒、发送 30 秒、读 75 秒。当前内层规则未被这次公网请求走到。现行 DevPilot 网关在独立服务和回环端口运行，与 Beta 不共用。固定 Flutter 与 Workerman 的主路径均为 `/api/v1/messages/ws/{userId}?peer_id={peerId}`，客户端发送 Bearer，服务端验证账号和聊天权限。源码合同一致，当前生产候选尚未有具名认证握手证据。新增 Upgrade、真实 Token 和真实会话均为 0。 [客户端实现](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/features/chat/data/datasource/chat_socket_data_source.dart) · [Workerman 实现](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/services/backend-laravel/app/Console/Commands/ChatWebsocketServerCommand.php)

未来仅在固定候选隔离环境配置最小 APP 路由与具名 WSS 入口，保留管理来源限制及媒体鉴权。验证公开路径和鉴权路径的独立合成正反例后提交变更单。现行来源名单与业务路由未改。 [切换方案](V2_SWAS_CUTOVER_EXECUTION_AND_ROLLBACK_PLAN.md)
