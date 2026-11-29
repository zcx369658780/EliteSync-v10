# EliteSync V2 生产只读证据索引

| 编号 | 证据 | 结果 |
| --- | --- | --- |
| E00 | 开工本地与 GitHub 开发分支 | Commit `8bab50cc65638e75fee6362e84b470868e1598a0`、tree `9a66ab538561a474c01fd43aead215c86f7def7d`。固定源码 `576676421522b16d30693b0a261bb375c07880a5`、源码 tree `18bed68a50976a0a9a5e1d7db6b49c8b6edcd1ec`。 |
| E01 | Edge 中访问阿里云官方 ECS 控制台 | 页面跳到登录。未记录账户字段、登录二维码、会话参数或完整实例标识；原事实回执为仓库外 `production-readonly-evidence/preflight-20261129/preflight-stop-receipt.json`。SHA-256 `55ea750ece3b7e417faa3f9e84b088cecf545867e4d826b79542ab86f1c741fe`。 |
| E02 | 固定源码的 V1 健康与版本检查、WS 路由、R2 发布生命周期 | 静态对照完成。线上运行数据、凭据和 APK 字节均未采集。 |
| E03 | 历史本机签名谱系与旧生产部署材料 | 只用于列明对照口径，保持时间和环境限定。 |

固定源码。 [API 路由](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/services/backend-laravel/routes/api.php) · [版本与健康控制器](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/services/backend-laravel/app/Http/Controllers/Api/V1/AppVersionController.php) · [WSS 网关](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/services/backend-laravel/app/Console/Commands/ChatWebsocketServerCommand.php) · [发布服务](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/services/backend-laravel/app/Services/Admin/ReleaseManagement.php) · [发布 CLI](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/services/backend-laravel/app/Console/Commands/AppReleaseUpsertCommand.php)

首次 P0 控制面只读打开 1 次并到登录页。生产应用 HTTP GET、TLS 探查、WSS Upgrade、SSH、直接数据库查询和 APK 下载均 0 次。工作停于只读报告归档，不使用旧发布脚本。 [总报告](V2_PRODUCTION_READONLY_PREFLIGHT_REPORT.md)

## SWAS 续核

| 编号 | 证据 | 结果 |
| --- | --- | --- |
| E04 | 已登录轻量应用服务器控制台与具名网络核验 | 已核当前上海实例、公网 IPv4 及运行状态。API TLS 1 次／GET 2 次（403、403），WSS TLS 1 次／匿名 Upgrade 1 次（404）。两次 TLS Windows 验证通过，精确 IP SAN，验证链各 4 张，叶证书相同。 |
| E05 | 本机只读访问前置条件 | 当前地址命中 known_hosts 三条。独立现行主机指纹、具名非 root 只读 SSH 账号和独立 DB 只读授权仍待核。SSH、DB 和历史 APK 下载均 0 次。 |

E04 私有回执位于仓库外 `production-readonly-evidence/preflight-20261129/swas-resume-receipt.json`，SHA-256 `72969623d795ca051f9b87e35ae1d40d6ecaf18a65f1515c394abf49c208dac2`。含实例与公网地址绑定、TLS Subject/SAN、颁发者、有效期、指纹及验证链摘要。Android 系统信任、下载 TLS、数据库版本和发布元数据均无现场证据。
