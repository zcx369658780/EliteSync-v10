# EliteSync V2 首个正式 Android APK 发布准备报告

任务 `V2-FIRST-ANDROID-APK-RELEASE-READINESS-20261128`，2026-11-28。状态 `V2_RELEASE_READINESS_PREPARED / PRODUCTION_PUBLISH_NOT_AUTHORIZED`。Owner 已亲自体验 UI-S4 并确认阶段性交付，UI-S4 工程结论仍为 `UI_S4_QUANTITATIVE_ACCEPTANCE_PARTIAL`。本轮为正式 Release 路径、安全整改及顾问复审准备，正式 APK 状态为 `NOT_BUILT`。

## 基线与审计

| 项目 | 本轮核验 |
| --- | --- |
| 活动工程 | `D:/EliteSync/development/v2-cloud-r0-20261121`，Git 根即该目录，origin `git@github.com:zcx369658780/EliteSync-v10.git`，分支 `codex/v2-function-completion-20261121`。开工本地、远端同为 `1a02568169440c6aebade435e7edc64a6b7b267f`，tree `5b82c3fa712fac0344115cc20cd1d722807c85c0`，工作树与暂存区干净。 |
| 旧工程与受保护工作树 | `D:/EliteSync` 是独立的外层旧工程 Git 根，HEAD `0f06e895a89629a7f4f0cf0c62b784446ecf515a`。V2 位于其物理子目录，另有自己的 Git 根。旧脚本会以自身目录推导旧工程路径。受保护的 `D:/EliteSync-v10` 本地 main HEAD `4bebc8f394248e254c1368a06fbdee5d2c883301`。 |
| 既有版本依据 | 旧工程发布日志尾部见 2026-06-28 的 `0.08.04`，新工程配置回退含 `0.07.04 / 70400`，V2 历史候选含 `1011815` 和 QA `1011818`。三种来源按各自用途保留。当前线上活动版本、设备最高已装正式 versionCode 和已装包签名继承关系仍为 `UNKNOWN`。 |
| 原 UI-S4 固定身份 | 源码 `0ca97a15c35e9730a3c1c68a03fbdc5c09afd0f9`，tree `8c1adbd7ee1b15a6b2c04565b6da9cb125a`。候选 `com.elitesync.v2uis4qa / 1011818`，SHA-256 `6154f28708cfe4d232a8615ee757b64cb994cfa3d2dcefb00fbcea878e5be927`，Android Debug 宿主、Flutter release AAR、本地 TLS 证书、回环 API。 |
| 发布准备源码 | commit `30e8162acc9bc05ef0009d92544b67aa842bbc59`，tree `2ede724373034d9e1ea44688a4f9f3328e5e79b9`。图谱未索引活动工作树，审计按具名源码和本地配置读取。 |

已逐段核对旧工程的 `D:/EliteSync/scripts/release_android_update_aliyun.ps1` 和 `D:/EliteSync/docs/runbooks/ANDROID_RELEASE_REGRESSION_CHECKLIST.md`。旧脚本会就地改 Gradle 版本和 changelog，构建 `assembleDebug`，默认以 root SSH/SCP 且使用 `StrictHostKeyChecking=no`，按 IP 生成 HTTP 下载 URL，改服务端 `.env` 与活动记录，重启 PHP-FPM/Nginx，按排序删旧包。其 `SkipRemote` 和 `SkipBuild` 仍可能写本地版本、日志或复用旧产物。回归清单和回滚说明对应这条历史路线。V2 独立工具接管发布准备。 [新工具](../../../../../tools/android-release/release_v2_android.py)

## 正式 Release 构建身份

- 新入口 `-PelitesyncV2ProductionRelease=true` 仅启用 Android `release`，沿独立 Gradle 签名配置与 release AAR 路径。目标 `com.elitesync`、minSdk 26、targetSdk 35、ARM64，`debuggable=false`。原 function/QA Debug-only gate 保留，Production 与 QA、Staging、预制候选 AAR、源代码 Debug 或自定义 Dart defines 的混用会退出。
- 正式 Dart 环境由单一身份常量选择已接入的 V2 导航、页面设计和业务入口。Manifest Release 使用系统 TLS 和禁止明文的配置。原生和 Dart 必须一致使用获准的 HTTPS 与同主机 WSS，原生请求拒绝重定向且使用系统 DNS。正式宿主忽略调试引导覆盖，更新页使用批准的渠道。实际 WSS Upgrade 与云端业务兼容仍待具名验证。
- 正式密钥位于仓库外，由本机私有环境提供。Gradle 核验签名条目、证书有效期和批准的证书 SHA-256，拒绝 Debug 证书及 `debug.keystore`。本轮从具名配置、适用目录和环境只能确认历史 Debug keystore，正式 keystore、签名谱系和 Owner 认可指纹未建立。
- `https://slowdate.top/`、`wss://slowdate.top/` 是既有普通构建默认值。更早的 V2 受限验收使用独立入口及 IP SAN 历史证据。当前生产域名、续期后的有效 TLS 信任链、生产 WSS、下载域名和首次回滚包均未获得本次确认。服务器地址、下载域名与 HTTPS 叶证书／信任链需分别提供当前证据。 [Android 配置](../../../../../apps/android/app/build.gradle.kts) · [Flutter 入口](../../../../../apps/flutter_elitesync_module/lib/main_prod.dart) · [历史受限 HTTPS](../V2_P1_PUBLIC_HTTPS_OWNER_WEB_HANDOFF_20261123.md)

## 分阶段操作

`plan` 默认只输出本机计划。可选读入仓库外的已批准配置，仅回显非敏感参数，禁止隐式跨阶段。计划不调用构建、SSH、写入或日志。后端命令的 `plan` 单独只读检查库内活动、暂存和回滚记录。

| 阶段 | 验收与保护 |
| --- | --- |
| Build | 校验私有配置、签名输入、批准源码及干净工作树，从该提交归档隔离副本并用 Flutter 离线缓存构建 AAR 和 Gradle Release。候选由独立 Verify 通过后以包含完整摘要的不可变文件名保存到仓库外。 |
| Verify | Android Build Tools `aapt2`、`apksigner` 核对包名、版本、SDK、ABI、签名方案和证书。另作 APK SHA-256、系统 TLS XML、DEX 与 Flutter AOT 的批准端点和开发字面值检查。 |
| Upload | 逐阶段确认后，使用预先独立核实的单一 known_hosts 指纹和严格 SSH 校验，将内容写到同目录临时文件，远端摘要通过才以硬链接发布不可变文件。独立 HTTPS 200 下载字节必须与本地 SHA-256 一致。 |
| Stage | 引用已核对的静态 APK 和完整发布元数据，预审活动记录、渠道修订和重复版本。只登记非活动记录，审计含前后快照。 |
| Activate | 冻结元数据与 Owner 表逐项相符，显式确认渠道、目标版本和摘要，并匹配当前活动版本与修订。活动版本的独立回滚凭证必须绑定其 HTTPS 文件、SHA-256 和相同签名证书。旧活动版本保留。 |
| Rollback | 重新核验曾发布的目标 APK 和原摘要，按与激活相同的修订与当前活动检查切换元数据，保持两版文件。Android 对高 versionCode 之后的普通降级安装另有限制，已更新用户可能需要以同正式签名发布更高 versionCode 的恢复包。 |
| Cleanup | 独立确认具体文件名和删除动作。保留活动版本、至少一个已核实回滚文件及全渠道已引用文件。部署锁内重读引用与修订，只允许删除可核对摘要的未引用文件。 |

服务器地址、静态路径、PHP 命令路径、下载域名和主机密钥指纹从私有核准配置读取。SSH 的现有或新指纹均需先独立核实。各阶段输出操作回执，后端事务记录操作者提供的原因及预期版本与前后快照。生产操作应单独核准并经过顾问复审。

`ReleaseManagement` 和 `AppReleaseUpsertCommand` 限制正式渠道使用 HTTPS/DNS 下载地址、64 位十六进制摘要、有效最低版本、唯一版本名和版本号。已暂存记录不能由正式 CLI 覆盖。 `AppVersionController` 对不符合 HTTPS、摘要或最低版本要求的历史正式元数据安全地隐藏更新链接和强更标志。Android development 保留具名本机 HTTP 测试例外。 [Laravel 发布管理](../../../../../services/backend-laravel/app/Services/Admin/ReleaseManagement.php) · [命令](../../../../../services/backend-laravel/app/Console/Commands/AppReleaseUpsertCommand.php) · [版本检查](../../../../../services/backend-laravel/app/Http/Controllers/Api/V1/AppVersionController.php)

## 构建与验证记录

- **本机工具** Windows x64，Flutter 3.41.7／Dart 3.11.5，Temurin JDK 17.0.18，Gradle Wrapper 8.14，Android Build Tools 36.1.0，Python 3.11.9，PHPUnit 12.5.42／PHP 8.5.3。
- **后端** 首轮新测试复现历史 HTTP 更新可被推荐。最终定向 SQLite 内存测试 20 项、157 断言通过，覆盖 URI／摘要／最低版本、重复版本、只读计划、暂存、激活、回滚、过期状态和原 Web 开发渠道。生产数据库、服务器侧 Artisan 命令和全量套件 `NOT_RUN`。
- **Android／Flutter** 普通 Gradle 任务查询成功。原 UI-S4 参数的任务查询只注册 Debug。隔离负测验证缺正式密钥与混用 QA 均在配置阶段拒绝。Dart 变更文件分析无问题，生产定义下 3 项测试通过。aapt2 复核了原 QA 包身份、SDK、ABI、可调试与 Debug 传输覆盖，生产 Verify 拒绝该 QA APK。
- **发布工具** Python 5 项测试通过，覆盖默认 Plan 无外部调用或写入、远端未确认失败、上传和元数据分离、摘要不符闭锁及 URL 限制。SSH、上传、生产 HTTPS 下载验证、stable 激活、回滚与清理均为 `NOT_RUN`。
- **正式候选** 构建、签名、真实 APK Verify、隔离模拟器安装、启动、登录入口、更新检查和后端连接均为 `NOT_RUN`。正式包文件名、大小、SHA-256、证书指纹、正式域名、版本号与最低支持版本按缺失状态留空。 [产物清单](V2_FIRST_ANDROID_RELEASE_ARTIFACT_MANIFEST.json)

到齐前置后，批准源码及 Owner 参数写入仓库外的 JSON，构建输出选择已存在的仓库外目录。以下为未来本地命令，当前只有 Plan 和配置查询、负测已运行。

```powershell
python tools/android-release/release_v2_android.py
python tools/android-release/release_v2_android.py build --config <私有已批准配置> --output-dir <私有构建输出>
python tools/android-release/release_v2_android.py verify --config <私有已批准配置> --apk <固定候选APK>
```

Build 内部命令为 `flutter pub get --offline`，接着 `gradlew.bat --no-daemon --offline -PelitesyncV2ProductionRelease=true :app:assembleRelease`。Gradle 使用 `flutter build aar --no-pub --no-debug --no-profile --target-platform=android-arm64`，定义只来自获准身份、HTTPS、WSS 和更新渠道。Source commit 要与执行 worktree HEAD 一致。签名配置使用 `ELITESYNC_RELEASE_KEYSTORE`、`ELITESYNC_RELEASE_KEY_ALIAS`、`ELITESYNC_RELEASE_STORE_PASSWORD`、`ELITESYNC_RELEASE_KEY_PASSWORD`，取值由 Owner 的私有本机配置提供。

## 顾问复审与 Owner 停点

正式构建有三项缺失：当前可信生产 HTTPS/WSS 与 TLS 证据、正式签名条目及 SHA-256 指纹、Owner 版本与渠道参数批准。首次激活还需当前活动记录与一个可独立恢复的经核验版本，以及 SSH 和下载端点资料。后端本地通过不代替部署验收。待源码审查、前置核实和 Owner 具名决定后，按相应阶段推进。 [Owner 确认表](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_20261128.md)
