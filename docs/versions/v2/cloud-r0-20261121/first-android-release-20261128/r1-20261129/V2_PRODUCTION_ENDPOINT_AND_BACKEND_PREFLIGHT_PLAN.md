# EliteSync V2 生产端点与后端预检计划

任务 `V2-FIRST-ANDROID-RELEASE-READINESS-R1-20261129`。记录 2026-11-29 本地证据。下一轮需 Owner 单独批准生产只读核验。

## 已知与未知

| 对象 | 已有本地证据 | 当前生产 |
| --- | --- | --- |
| API、WSS | 旧默认值 `https://slowdate.top/`、`wss://slowdate.top/`。2026-11-22 历史旧站没有可复用 HTTPS listener，当时找到的旧证书已过期。后续受限 V2 有 IP SAN 到回环 18446 的记录，隔离 FPM，边缘会拒绝 Upgrade。 | 域名归属、DNS、HTTPS、证书续期及系统信任、实际 WSS 均 UNKNOWN。 |
| 下载域名与路径 | 旧脚本按服务器 IP 拼 HTTP 下载地址，文件放 `/opt/elitesync/services/backend-laravel/public/downloads/`。当前工具要求核准 HTTPS origin 下的 `/downloads/`，直接 200、无跳转及摘要一致。 | 当前 HTTPS 下载域名、Nginx 静态映射、下载对象、回滚版本和摘要 UNKNOWN。 |
| 后端代码及运行目录 | 2026-11-22 历史旧站 `/opt/elitesync/services/backend-laravel`，Laravel 11.48.0、PHP 8.4.18、MariaDB 10.11.14、Redis 7.0.15、Nginx 1.24.0。隔离 DevPilot 历史根 `/opt/elitesync-v10.1.0-devpilot`，运行证据关联 `997af1e58e89`。受限 V2 另有隔离应用和存储。 | 当前服务归属、部署根、HEAD、锁、扩展、schema、资源余量、旧站与 V2 流量映射 UNKNOWN。 |
| SSH 主机身份 | 历史只读报告记录当时由既有本机信任材料固定 RSA 主机密钥。现有本机 known_hosts 文件存在。 | 具体目标与当前可信指纹待 Owner 指定，并从独立权威渠道验证。SSH 主机公钥、地址、下载域名和 TLS 证书分别登记。 |

历史证据和本地部署模板用于界定候选，不能代替现场证据。 [旧站与隔离部署报告](../../V2_EXISTING_ALIYUN_BACKEND_DEPLOY_AND_TEST_ADMIN_RESTORE_REPORT.md) · [RC-E 证据](../../V2_RC_E_RELEASE_READINESS_EVIDENCE_REPORT.md) · [受限 HTTPS 交接](../../V2_P1_PUBLIC_HTTPS_OWNER_WEB_HANDOFF_20261123.md)

## 集中权限申请

**申请名 `V2-PRODUCTION-READONLY-PREFLIGHT-20261129`。** 请求 Owner 指定单个目标云实例、API/WSS/下载域名、来源、核验窗口、最小权限只读身份和可用的非真实测试对象。每项在指定对象上进行一次定向核验，证书、主机身份、目标归属或权限不符立即停止相应检查并记录。仅输出脱敏状态、版本、时间、哈希或计数。后续各项需一致绑定同一目标。授权申请范围如下。

| 项目 | 最小读权限与验收 |
| --- | --- |
| 1. HTTPS API | 从获准来源对确切 API origin 发具名 GET，如健康入口及匿名版本检查。记录 HTTP 状态、请求路径、响应结构和目标标识。旧站的普通 200 无法证明 V2 路由可用。 |
| 2. TLS | 对获准的 API/WSS 与下载域名分别核 SNI、叶证书 SHA-256、有效期、SAN 和目标 Android 系统信任链。任何证书绕过都会使证据失效。 |
| 3. WSS | 确认 Nginx 将 `/api/v1/messages/ws/<selfId>?peer_id=<peerId>` 交给 Workerman，并保留 Upgrade 和 Authorization。先核无授权连接不存在可用消息会话，再在明确获准且已存在的合成双方及合法关系下核 101 加 `connected`，记录状态并立即关闭。单看 101 无法确认授权成功。会话或令牌创建如需写入，留待另行授权。 |
| 4. 代码、数据库及代理 | 用具名只读会话读取实际服务符号链接、commit/tree、锁摘要、版本及白名单内的 Nginx/FPM/队列配置键，结合只读 DB 的 `information_schema` 和 `migrations` 读取已跑清单、表/列/约束和关键索引。只读无凭据导出，无需读取业务数据。 |
| 5. 发布活动和历史 | 精确只读列出 Android 渠道的修订、活动及最高历史 versionCode、versionName、最低支持版、强更、发布/暂存状态、下载 URL 和 SHA-256。区分数据库有效行与环境/源码回退；比较匿名接口输出。只登记公开 URL，受限路径留在私有回执。 |
| 6. 文件与元数据 | 对获准现活动文件回读远端 SHA-256、大小和静态映射，按明确获准的归档路径从 HTTPS 下载至仓库外，核同字节及证书签名；拒绝 HTTP、跳转和不明对象。 |
| 7. 恢复证据 | 至少核一个历史 APK 的可下载性、签名、大小、摘要、版本和与现活动/目标签名关系。回读既有备份清单、恢复回执、责任人及日期；现有文件存在只证明库存。 |
| 8. SSH | 先由 Owner 从云控制台可信资料、已认证控制台路径或已有可信离线原件提供目标的主机公钥指纹；用本地 `ssh-keygen` 回读匹配后制作具名会话的受限 known_hosts。仅后续批准窗口内使用 `StrictHostKeyChecking=yes`。首次扫描本身不提供身份信任。 |

服务端只读检查使用限制命令和仅 SELECT 的数据库身份。禁止启动新服务、调用写路由、读取实际账号或媒体内容、打开 .env 或全量配置／日志输出、获取密钥、签发令牌、新备份、变更数据、部署、迁移、激活、重启、清理和实体手机读取。预检结果需绑定时间、来源、目标和源码身份。通过后另行申请候选构建或生产变更。 [WSS 网关源码](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/app/Console/Commands/ChatWebsocketServerCommand.php)

## 后端兼容与部署要求

- 源码以固定 `30e8162acc9bc05ef0009d92544b67aa842bbc59` 为待审目标。与历史 DevPilot 源码 `997af1e58e89` 比较，变化包括账号/受控注册、可信设备和撤权、本人资料与三盘、匹配输入/候选/慢约/关系权限、社区/Buddy/通知、私信/私有附件授权和恢复、数据权利/安全、Web 管理、健康与发布元数据。对应 Laravel routes、控制器、服务、模型、队列和管理视图应按同一发布目录绑定。正式发布整改只动三处后端应用源码及定向测试，其上游业务依赖来自 V2 基线。 [历史 DevPilot 至 V2 差异](https://github.com/zcx369658780/EliteSync-v10/compare/997af1e58e8982eb791ead54861c23e1c1a6e4a2...30e8162acc9bc05ef0009d92544b67aa842bbc59)
- 当前目标 Composer lock 为 Laravel `13.39.0`、PHP 项目约束 `~8.4.0`。历史 Laravel 11.48.0 的实际路由和依赖无法仅靠版本号推定兼容。比较旧客户端和 V2 同场所需的登录、资料、匹配、消息权限、媒体读写、通知和更新接口，使用相同响应结构、状态码和持久化条件验收。先以合成数据验证旧版确切 APK 与 V2 的会话、令牌撤销及更新行为，保持 R04-A、KYC、Push、数据权利和私信保护边界。现行版本接口按 versionName 比较更新，versionCode 用于排序和返回；正式元数据校验可能隐藏旧 HTTP 或缺摘要更新，DB 不可用时可能读配置回退，须同时验两个分支。Android 安装另外校验 versionCode 与证书。
- Linux 三盘引擎使用 Composer 锁定的 `6tail/lunar-php 1.4.7`，Node 锁定 `iztro 2.5.8`，CPython 3.11 的 Linux hash 锁与 `Skyfield 1.55`、`PyERFA 2.0.1.5`。隔离参考 PHP 8.4.28/MariaDB 10.11.19，Node 18.20.4 及 CPython 3.11.2 为历史 Linux 实测口径。核目标 OS、扩展、ABI、锁和运行权限，配置固定的 `NATAL_PYTHON`、`NATAL_NODE`、`NATAL_JPL_KERNEL`，只读挂载依赖、DE440s 及 Chiron 制品并验证项目清单摘要及许可。DE440s SHA-256 `c1c7feeab882263fc493a9d5a5b2ddd71b54826cdf65d8d17a76126b260a49f2`。出生数据仅通过本机 stdin 进入引擎，禁止网络 fallback 和写入日志。版本变化后的旧结果按现有 revision/signature 规则处理。 [引擎固定说明](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/tools/natal/README.md)
- 先在目标 PHP 8.4.x + MariaDB/InnoDB 的隔离环境用合成数据验证迁移前后旧客/V2。生产前独立授权并完成数据库、私有媒体、加密配置及回滚代码的配对备份和恢复演练。用户资料、密钥、库和媒体分开权限及保留，媒体不可映射到 APK 静态目录。V2 新部署目录、队列、WebSocket、数据库/权限与日志隔离；如需正式数据接入，再以 Owner 批准的字段级方案验证来源与幂等，避免回填三盘或公开展示值。禁止直接对旧活库套用迁移。
- 变更前记录当前软链接、代理和 worker 配置、应用/DB schema 与锁身份、发布修订、活动 APK、日志基线和恢复耗时。优先增量迁移并确认旧代码仍兼容，再切代码与网关。出现目标身份不符、迁移失败、权限或私密数据回归、旧端无法登录/更新即停止切换，恢复旧流量和进程配置。数据库如需恢复，按演练的快照/日志点核对新写入与媒体一致性，经授权恢复，避免以破坏性 down 处理部分 DDL。APK stage/activate 在后端可用、兼容性和备份验证之后另审。
- 后端发布命令依赖 `2026_03_22_070000_create_app_release_versions_table` 与 `2026_10_15_080000_create_admin_operations`，前者提供平台/渠道/versionCode 唯一索引，后者提供 `admin_versions` 与 `admin_operation_audits`，依赖既有 users、moderation_reports 和 messaging_consents。正式版本名称重复由事务逻辑负责。PHP 8.5.3/SQLite 的 20 项/157 断言为具名自测。需在目标 PHP 8.4 与 MariaDB 验证双进程并发、首次修订键竞争、行锁、重名/重复号拒绝、活动唯一性、失败回滚、过期修订、审批审计前后状态及旧 Web 入口约束，测试包含无副作用 Plan 和不活动 Stage。业务运行、数据库事务及公开版本接口分别验收。

## 增量迁移清单与依赖顺序

这份清单是本地固定 Git 历史对照。基准 `997af1e58e89` 只对应历史 DevPilot 证据。以目标的 `migrations` 行、列与索引核对实际已跑和缺失项。旧 Laravel 站的 HEAD 未证实，拿到目标身份后还须将完整迁移目录与该站逐一比对。三盘 `2026_10_17_100010_create_user_natal_profiles_table` 与 `2026_10_18_100011_create_user_dynamic_charts_table` 已在 DevPilot 基准源码中，目标实例是否运行过均 UNKNOWN。

1. 确认既有 users/profile、dating matches、聊天与媒体、管理审计、通知、作品/资料等表和唯一键，先后依下表时间顺序应用目标确实待跑的增量。关系约束前核对旧 cadence 与容量映射。
2. 历史移除的 widen 迁移只记为分叉差异，已执行环境与缺失环境都须检查列定义、索引与当前 cadence 迁移的重建效果，禁止删除迁移账或机械回滚旧 DDL。
3. 社区、匹配、隐私与展示相关前序表通过后再验证候选/评论权威、作品回执、导出/删除权利和私有图片 upload ID。隔离夹具及恢复专用表的存在不会授权运行数据导入、合成账户/关系创建或恢复管理员。
4. 私有图片迁移最后复核 `media_assets` 的 owner FK 索引、`client_upload_id`、联合唯一索引和 MariaDB 原生 UUID/部分 DDL 重入。任何分叉先在隔离副本查清。

| 变更 | 文件 |
| --- | --- |
| 历史移除 | `2026_10_18_000001_widen_match_week_tag_for_round_cadence.php` |
| 新增 | `2026_10_19_200000_social_privacy.php` |
| 新增 | `2026_10_19_200001_account_security.php` |
| 新增 | `2026_10_20_160000_create_slow_dating_relationship_tables.php` |
| 新增 | `2026_10_20_160001_bind_formal_relationship_credentials.php` |
| 新增 | `2026_10_20_160002_align_match_cadence_capacity.php` |
| 新增 | `2026_10_21_080000_bind_formal_request_authority.php` |
| 新增 | `2026_10_21_080100_track_formal_activation_history.php` |
| 新增 | `2026_10_21_170000_create_buddy_and_comments.php` |
| 新增 | `2026_10_21_190000_create_platform_events_safety.php` |
| 新增 | `2026_10_21_200000_add_safety_case_source_seals.php` |
| 新增 | `2026_10_21_210000_trusted_device_login.php` |
| 新增 | `2026_10_21_220000_create_notification_delivery_contracts.php` |
| 新增 | `2026_11_11_000001_create_user_profile_avatars.php` |
| 新增 | `2026_11_13_120000_complete_profile_showcase_workflow.php` |
| 新增 | `2026_11_13_180000_add_confirmed_matching_inputs.php` |
| 新增 | `2026_11_13_181000_scope_match_pairs_to_execution_attempt.php` |
| 新增 | `2026_11_13_200000_add_communication_reply_and_notice_identity.php` |
| 新增 | `2026_11_14_110000_create_status_post_favorites.php` |
| 新增 | `2026_11_14_120000_add_buddy_discovery_publications.php` |
| 新增 | `2026_11_14_150000_add_private_tool_history.php` |
| 新增 | `2026_11_14_190000_create_support_feedback.php` |
| 新增 | `2026_11_15_190000_create_lifestyle_discoveries.php` |
| 新增 | `2026_11_15_220000_create_user_automation.php` |
| 新增 | `2026_11_19_230000_phase_a_candidate_and_comment_authority.php` |
| 新增 | `2026_11_20_090000_add_status_post_content_authority.php` |
| 新增 | `2026_11_20_100000_add_comment_display_controls.php` |
| 新增 | `2026_11_20_110000_add_status_publication_command_receipts.php` |
| 新增 | `2026_11_20_120000_create_phase_c_data_rights.php` |
| 新增 | `2026_11_21_150000_create_synthetic_connection_pairs.php` |
| 新增 | `2026_11_21_190000_create_legacy_admin_restore_tables.php` |
| 新增 | `2026_11_21_200000_bind_owner_recovery_approval_claim.php` |
| 新增 | `2026_11_22_220001_create_staging_synthetic_connection_scope.php` |
| 新增 | `2026_11_27_060000_add_private_image_upload_id_to_media_assets.php` |
