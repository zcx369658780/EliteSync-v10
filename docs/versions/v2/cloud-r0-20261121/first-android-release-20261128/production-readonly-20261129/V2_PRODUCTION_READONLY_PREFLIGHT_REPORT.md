# EliteSync V2 首个正式 Android APK 生产只读核验

任务 `V2-FIRST-ANDROID-PRODUCTION-READONLY-PREFLIGHT-20261129`，2026-11-29。

## 续核结论

**PARTIAL / PUBLIC_ENDPOINTS_NOT_READY。** Owner 更正目标为阿里云轻量应用服务器（SWAS），并打开已登录的正确控制台。当前核验已越过旧 P0 登录停点。正式 APK `NOT_BUILT`，发布 `PRODUCTION_PUBLISH_NOT_AUTHORIZED`。

| 检查 | 状态 | 本轮观察 |
| --- | --- | --- |
| 工程和源码 | PASS | 续核开始时活动分支为 `codex/v2-function-completion-20261121`，本地与 GitHub 起点 commit `d95251dea4f3cbbb69d5fb464144e55f0e252e4c`，tree `123b53d7f99058c501d3043b9e1b829370279f53`。工作树和暂存区干净。固定源码维持 `576676421522b16d30693b0a261bb375c07880a5`。 |
| P0 实例与地址 | PASS | 已登录 SWAS 控制台在华东 2（上海）显示唯一实例，状态运行中。实例与历史记录匹配，公开 IPv4 明示绑定到该实例。精确身份与地址见本机 E04。 |
| P1 TLS API | PASS（Windows 信任） | 以已核公网 IPv4 连接 443，标准验证成功；唯一 SAN 为精确匹配的 `iPAddress`。Let’s Encrypt 证书，Windows 验证链 4 张含叶证书。 |
| P1 API 健康 | FAIL | `GET /api/v1/app/health` 1 次，HTTP 403，响应非 JSON。数据库 `SELECT 1` 和返回应用版本 `UNKNOWN`。 |
| P1 Android 版本检查 | FAIL | 具名 Android stable 请求（`10.1.18 / 1011804`）1 次，HTTP 403，响应非 JSON。活动版本、强更、下载地址及摘要未取得。 |
| P1 TLS WSS | PASS（Windows 信任） | 同一已核公网 IPv4 独立握手 1 次，标准验证成功，精确匹配 IP SAN，叶证书与 API 相同，验证链 4 张。 |
| P1 匿名 WSS Upgrade | FAIL | 源码约束路径的匿名 Upgrade 发送 1 次，HTTP 404，未升级。使用不对应业务用户的路径参数，未发送业务帧，未重试。 |
| P1 证书复核 | PARTIAL | 两条连接均读取 Subject、SAN 类型、颁发机构、有效期、叶证书及验证链摘要，保留在 E04；证书有效至 2026-12-03 09:23:24（北京时间）。Android 系统信任仍为 `ANDROID_SYSTEM_TRUST_PENDING`。独立下载证书及实际 HTTPS 映射 `NOT_RUN`。 |
| P2 SSH／DB | NOT_RUN | 当前 IP 命中本机 known_hosts 三条，不能替代独立现行主机指纹和具名非 root 只读账户。未得到该账户的可信绑定，以及独立数据库只读身份／授权证据。未连接服务器、未执行 `SHOW GRANTS`。 |
| P3 历史 Apk | NOT_RUN | 版本接口未返回发布记录引用，未下载、未验签。线上 APK 与 R1 本地 Debug 签名谱系的关系 `UNKNOWN`，`INSTALLED_USER_VERSION_COVERAGE_UNKNOWN`。 |
| P4 兼容性／P5 参数 | PARTIAL | 本地已有合同和回滚设计继续有效。线上 PHP/Laravel/MariaDB、部署目录、schema、R04-A、消息/图片、权限合同、发布管理、stable revision 和首发审计均未证明。 |

API 403 与 WSS 404 的现场根因未核实。后续发布准备仍须核对应用入口路由、实际部署代码和只读数据；TLS 通过只证明本次到指定服务的 Windows 信任链与地址匹配。候选 `1011804` 保持，线上最高版本与重号、最低支持版、正式签名、下载源及 stable 首发条件待决。具名邀请也须完成连接兼容与访问控制核验。 [Owner 参数](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS.md) · [证据索引](V2_PRODUCTION_READONLY_EVIDENCE_INDEX.md)

## 首次核验记录（历史）

**首次核验结果 PARTIAL / BLOCKED_AT_CONSOLE_LOGIN。** 官方 ECS 控制台在当前 Edge 会话跳转至阿里云登录页。按任务单，生产核验停止在 P0。当前 ECS 绑定、公网 IPv4、地域及实例状态均 `UNKNOWN`。本轮只交付脱敏记录与决策表。正式 APK `NOT_BUILT`，生产发布 `PRODUCTION_PUBLISH_NOT_AUTHORIZED`。

## 核验账

| 项目 | 状态 | 证据与限制 |
| --- | --- | --- |
| P0 工程与线上源码审阅基线 | PASS | 活动 Git 根 `D:/EliteSync/development/v2-cloud-r0-20261121`，分支 `codex/v2-function-completion-20261121`，origin `git@github.com:zcx369658780/EliteSync-v10.git`。开工本地和 GitHub 开发分支为 `8bab50cc65638e75fee6362e84b470868e1598a0`，tree `9a66ab538561a474c01fd43aead215c86f7def7d`。工作树和暂存区干净。固定待比对源码见索引。 |
| P0 控制台会话 | FAIL | E01。官方控制台到登录页，当前浏览器未显示有权读取的实例详情。没有提交密码、验证码及 MFA。 |
| P0 当前 ECS 身份 | UNKNOWN | 11 月 22 日历史证据能绑定当时实例及地址，首次核验时当前绑定尚未获证。旧脚本地址只保留历史。 |
| P0 SSH 独立身份 | PARTIAL | 本机 `known_hosts` 存在。未核实现行 ECS 对应条目、独立可信指纹或合适的非 root 只读身份。SSH 连接 `NOT_RUN`。 |
| P1 API / WSS / TLS | NOT_RUN | 首次 P0 关闭，两个业务 GET、API/WSS/TLS 探查和匿名 Upgrade 均 0 次。生产 API 可用性、后端与数据库健康、Android 版本检查字段、所有证书及实际 WSS 均 `UNKNOWN`。Android 信任 `ANDROID_SYSTEM_TRUST_PENDING`。 |
| P2 生产运行环境和数据库 | NOT_RUN | 生产部署目录、commit/工作树、PHP CLI/FPM、Laravel、Nginx、MariaDB、schema 和索引当前均 `UNKNOWN`。独立只读数据库账户及其 `SHOW GRANTS` 未验证。 |
| P3 下载与签名 | NOT_RUN | 有效下载 origin、真实静态映射、内容长度、线上字节摘要及证书谱系均 `UNKNOWN`。APK 下载 0 件。装机覆盖 `INSTALLED_USER_VERSION_COVERAGE_UNKNOWN`。 |
| P4 后端兼容 | PARTIAL | 固定本地源码合同已对照。生产部署码、迁移及权限运行实证待核。 |
| P5 发布参数 | PARTIAL | 维持 `com.elitesync / 10.1.18 / 1011804`。VersionCode 仍为候选，线上最高及重号未核。最低支持版、签名及渠道待定。 |

[证据索引](V2_PRODUCTION_READONLY_EVIDENCE_INDEX.md) · [更新后的 Owner 参数](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS.md)

## 发布历史与签名

- **本地历史证据**。R1 的 10 件本机同包名 `com.elitesync` 归档中，8 件验签通过并使用同一 Android Debug 证书。已查同包名本机归档最高 code 为 `80400`。该范围内 `1011804` 未冲突。线上活动版本、历史最高、实际用户安装版本、线上签名谱系和文件／元数据是否一致为 `UNKNOWN`。独立 QA 包的 code 不进入正式序列。 [R1 本地签名报告](../r1-20261129/V2_RELEASE_SIGNING_LINEAGE_REPORT.md)
- **生产记录情形**。A 存在活动版本、B 无活动且无发布历史、C 无活动但有发布历史、D 已有首发审计、E 已有暂停记录，均 `UNKNOWN`。stable revision、强更、最低支持版和所引 APK 摘要也均 `UNKNOWN`。R2 的 `first-activate` 须核实 B，且无 D，另需批准并绑定 revision 和制品。已有发布历史、活动旧包或暂停回执，均需按实际状态审查对应正常激活、暂停后恢复或独立的迁移方案。 [首次激活设计](../r2-20261129/V2_FIRST_RELEASE_ACTIVATION_AND_ROLLBACK_DESIGN.md)
- 若线上活动或用户安装的是 Debug 谱系，换用独立正式签名的 APK 无法普通原位覆盖。首次公开更新在兼容和回滚未证前保持阻断，邀请体验需有实际访问控制并保全旧安装。两个渠道都未获发布授权。

## 后端兼容性

| 命题 | 当前判定 | 证据边界 |
| --- | --- | --- |
| 生产现行后端可正常运行 | UNKNOWN | 平台控制台和业务 URL 没有得到当前观察。历史旧站快照记录 PHP 8.4.18、Laravel 11.48.0、MariaDB 10.11.14，采用历史口径，不能代表本轮现场。 |
| 生产已经支持固定 V2 APK | UNKNOWN | 当前源码目标为 PHP 8.4 / Laravel 13，历史隔离参考为 MariaDB 10.11。需比对实际部署版本、R04-A 注册协议中间件、消息／图片、Connection、Messaging Consent、WSS 网关与 Nginx 转发；实际版本、schema 和 API 联通未验证。 |
| 生产已经支持 R2 发布管理 | UNKNOWN | 本地存在 `AppVersionController`、`AppReleaseUpsertCommand`、`ReleaseManagement`。实际线上实现、环境、`app_release_versions`、`admin_versions`、`admin_operation_audits` 和 `migrations` 结构/迁移及审计待比对。 |

固定 V1 健康接口调用 `SELECT 1`。其 `app_version` 字段来自 Android 更新配置，只能按配置版本采信；运行 commit 与真实依赖需单独取证。V2 静态健康接口不能证明数据库可用。固定 Android stable 在无活动记录或查询失败时应返回 `source=unavailable`、无下载/摘要、无更新/强更。即使观测到这类响应，也需要只读 DB 区分空记录与查询故障。 [历史部署报告](../../V2_EXISTING_ALIYUN_BACKEND_DEPLOY_AND_TEST_ADMIN_RESTORE_REPORT.md) · [本地源码证据](V2_PRODUCTION_READONLY_EVIDENCE_INDEX.md)

## 首次停止点（历史）

首次核验会话未提供有效的 Owner 控制台登录。当时要求已登录会话、当前可信实例资料，以及符合任务单的 SSH/DB 只读身份。首次停止前，业务 GET、匿名 WSS、SSH、DB、APK 下载未消耗尝试。生产状态无工程写入，实体手机与正式构建均未执行。
