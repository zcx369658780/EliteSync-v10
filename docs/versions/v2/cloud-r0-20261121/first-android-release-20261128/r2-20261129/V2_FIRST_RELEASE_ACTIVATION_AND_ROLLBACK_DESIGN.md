# EliteSync V2 首次正式激活与回滚设计

## 首次激活

R1 的 PHP 可以用普通 `activate` 激活活动版本为 0 的目标，Python 普通 `activate` 要求可恢复的同签名活动包。R2 对 Android stable 增加独立 `first-activate`。普通激活继续使用同签名活动基线，首次分支只处理从未发布的 stable。

1. 后续先完成生产只读核验并取得批准。核实设备实际签名谱系、旧客户端资格和版本序。历史 Debug 包无法被异签名正式包原位覆盖。若旧设备仍会从同一 stable 获取不可安装的 APK，公开激活保持阻断，先确定旧端迁移或通过受控分发体验。
2. 经分别授权上传、核验、暂存确切的签名 APK。Owner 另作首发批准和恢复演练批准，明确版本、渠道、摘要、最低支持版本、影响人群、恢复责任人及预期修订号。
3. Python 需 `firstReleaseApprovalReference`、`firstReleaseRecoveryPlanReference` 及精确 `first-activate:android:stable:<versionCode>`，并匹配暂存记录和经过核验的 APK。PHP CLI 将独立引用传入服务。在事务内校验 Android stable、期望活动版本 `0`、修订、摘要、暂存状态、`ForceUpdate=false`、无历史已发布行且无旧首发审计。写入活动行、递增修订和 `release.cli.first-activate`，审计含两份引用和前后状态。
4. `0` 表示当时没有已确认的活动数据库记录。若存在活动旧包、已发布历史、先前首发审计、修订漂移，或无法清楚证明旧用户不会收到错误更新，停止在首发前。保留历史记录。现行版本接口对低于最低支持版的客户端仍可强更，所以 `ForceUpdate=false` 需要与最低支持策略一起批准。

## 无旧同签名 APK 时恢复

| 阶段 | 行为、门禁与用户影响 |
| --- | --- |
| 暂停 `suspend` | 单独批准并精确确认当前活动 code、APK 摘要和修订；在同一事务停用活动记录并保留已发布时间、文件和审计。HTTPS 制品服务故障时仍可走已核实 SSH 独立停更。新版本检查不再推荐下载或强更，已获得公开链接或已下载、已安装的用户仍需后续处置。 |
| 正式 Android 版本接口 | 没有确认的活动 DB 记录或查询失败时返回 `source=unavailable`，下载和摘要为空，更新与强更均为 false。活动行缺字段时也不会借用旧配置中遗留 URL、摘要或强更值。Android development 与 iOS 的既有配置回退继续使用。部署仍需核实实际路由和缓存行为。 |
| 修复后 `recover` | 需要已审计暂停、预期活动为 0、正确新修订。新 APK 用同一正式签名，版本名及 code 更高，独立复验其健康及制品；Python 核对暂停前 APK 的同签名回执、远端和 HTTPS 字节摘要。PHP 对照发布历史高水位并在事务写审计。保留故障包原证，先恢复正常下载及目标服务，再经再次批准恢复推荐。 |
| 后续常规 `rollback` | 当已有两份同签名、已验证且可下载的发布包时，可用修订与活动记录校验原子切换更新元数据。已经安装高 code 的设备通常需要同签名、更高 code 的修复包。历史 Debug APK 与用户本地数据继续保护。 |

保持发布、暂停、恢复与文件撤回分离。若公共缓存或公开链接需撤回，下一轮另行核准动作和影响范围。PHP 8.4/MariaDB 并发、线上 DB 失败和 CDN/代理缓存、可恢复新签名构建及旧客户端兼容仍待具名验收。 [渠道对照](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_R2.md) · [测试证据](V2_RELEASE_R2_TEST_EVIDENCE_INDEX.md)
