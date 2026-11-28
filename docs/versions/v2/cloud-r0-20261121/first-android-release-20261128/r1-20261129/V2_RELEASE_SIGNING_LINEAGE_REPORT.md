# EliteSync V2 正式签名谱系核查

任务 `V2-FIRST-ANDROID-RELEASE-READINESS-R1-20261129`，本机只读取证。

## 结论

**B，已核实的旧包使用 Android Debug 密钥。** 两个具名旧工程及其本地留档共列出 83 份 APK，Android Build Tools 36.1.0 的 `aapt2 dump badging` 识别其中 10 份为 `com.elitesync`。`apksigner verify --verbose --print-certs` 验过 8 份，全部为同一 Debug 证书。另两份内容相同且验签失败。73 份其他包名未纳入签名谱系。当前分发中的 APK、实际装机群和可继承的正式私钥仍为 UNKNOWN。

| 本地归档 | VersionName / VersionCode | Debuggable | 验签 | APK SHA-256 |
| --- | --- | --- | --- | --- |
| `EliteSync-latest.apk` | `0.04.06 / 40600` | 是 | v2 | `f67f21e2460314062acc5ffa2f1b632866f65eab7690aa27b760601ad627e95f` |
| `elitesync-0.07.04.apk` | `0.07.04 / 70400` | 否 | v2、v3 | `34ebfc8c841b4f38c7cae08d5ced025fda6783d6972d359f51a29ee0cb8bfeac` |
| `app-debug-0.08.04-80400.apk` 及 5 份同版本存档/构建件 | `0.08.04 / 80400` | 是 | v2 | 具名归档 `e47ab39f76abd978a1621d3067bcbf50ff53a79fd503709338e52da30b3ed748` |
| `app-release-unsigned.apk`、`elitesync-0.07.04-aligned.apk` | `0.07.04 / 70400` | 否 | 失败 | `d0dc63a8adb5dd19f13d01a38099fed8aa47f25e748aa577c8301a5ad084477d` |

- 已验旧包的公开证书为 `C=US, O=Android, CN=Android Debug`，SHA-256 `9c3fc6b545c35a0033adfbebf6c010536a616464094caf2981321644762f4b09`。本机 Android 用户目录中的 `debug.keystore` 经 keytool 确认类型为 PKCS12，证书与全部 8 份已验 APK 一致。具名工程目录、Android 用户目录及 Release 配置入口未定位到可用的受保护正式签名条目。包的 Debuggable 标志与签名须分别判定。
- `0.07.04` 的归档字节摘要与当前后端 `config/app_update.php` 历史回退摘要一致。旧 `release_android_update_aliyun.ps1` 的构建入口为 `:app:assembleDebug`，所查旧 Android host Gradle 中未见独立受保护签名配置。线上活动记录可能独立于源码内置回退。 [上一轮准备报告](../V2_FIRST_ANDROID_RELEASE_READINESS_REPORT.md)

## Owner 可选路径

- **若后续证实 A**，从实际线上 APK 和批准范围内的安装样本回读公开证书，与 Owner 控制的正式签名条目比对。仅在指纹、密钥可用性、版本顺序及数据保全测试通过后采用原正式身份。若私钥不可用或来源无法证明，按下条处理。
- **按目前 B 或最终仍为 C**，建议由 Owner 单独批准建立新的受保护正式签名谱系。仓库外托管，分开备份与访问权限，固定公钥证书指纹，验证可恢复。后续正式 APK 延续同一谱系。建立、托管和轮换需分别授权。现行证据不足以建立从旧包到新正式身份的签名继承关系。
- 同包名异签名无法普通原位覆盖，提升版本号也无法解决。对旧包同机体验应保留旧安装，使用另一台干净设备或已验证隔离的环境。将来如需迁移，先核实服务端账号续用和受支持的数据导出／恢复能力，区分已同步数据与本地私有草稿及离线记录。旧资料可恢复性须用合成样本验收，再由用户知情决定。当前无证据证明卸载后能找回私有数据。
- 首次 stable 激活需要现活动 APK 的同签名回滚凭证。旧 Debug APK 无法充当新谱系锚点。后续须审查单独的首发策略，准备可恢复且同正式签名的基线或经独立审查的首次激活流程。元数据回滚保护尚未更新的人，已更新者可能需要更高 versionCode 的同签名恢复包。 [渠道与回滚决策](V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_R1.md)
