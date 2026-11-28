# EliteSync V2 首个正式 Android APK 参数决策表

任务 `V2-FIRST-ANDROID-RELEASE-READINESS-R1-20261129`。下表为供 Owner 选择的条件建议。批准引用和值由 Owner 填写。

| 参数 | 条件建议与依据 | 批准值 |
| --- | --- | --- |
| VersionName | `10.0.0`。对应 V10 首个正式 Android 发布，待回读线上活动、历史及支持范围内已装同包名版本。 | 待 Owner 确认 |
| VersionCode | `10000000`，沿已观察旧包将 major/minor/patch 分段编码的顺序。高于已核旧包 40600、70400、80400，仍须大于目标人群已装版本及线上所用最高 code，且未被使用。QA 1011818 使用不同 applicationId。 | 待 Owner 确认 |
| MinSupportedVersionName | 暂保留已验证仍兼容的现行最低版本。若线上现值及回归都支持 `0.01.01`，建议沿用该源码回退值；现行值和实际最早兼容版本 UNKNOWN。 | 待核实后确认 |
| Channel | 优先 A，受控体验，候选渠道名称可用 `internal`。B 使用 `stable`。渠道值编入 APK，晋升 stable 后须针对其正式参数构建和验签。 | 待 Owner 选 A / B |
| ForceUpdate | `false`。客户端版本低于最低版本时，版本接口仍可能返回强更。建议核对旧包升级可行性及实际响应后再定最低版本。 | 待 Owner 确认 |
| Changelog | 草案：“EliteSync V2 首个正式 Android 候选。集中更新首页与三盘入口、社区浏览和互动、关系与消息入口，以及资料和隐私管理体验。” 内部评审同时附 D01、D10 和剩余覆盖，发布文字以实际候选为准。 | 待 Owner 确认 |
| API Origin / WSS Origin | 经验证的同主机标准 HTTPS / WSS origin（含尾部斜杠）。`slowdate.top` 仅为历史配置候选。 | UNKNOWN |
| Download Origin | 经验证的独立 HTTPS origin，允许同一域名经分别验证。A 选受控交付入口。B 静态路径按当前工具约定为 `/downloads/`。 | UNKNOWN |
| Signer SHA-256 | Owner 批准的正式签名叶证书 SHA-256。旧 Debug 指纹留作历史兼容证据。 | UNKNOWN |
| Source Commit | `30e8162acc9bc05ef0009d92544b67aa842bbc59`，tree `2ede724373034d9e1ea44688a4f9f3328e5e79b9`。以独立审核完成且无后续源码整改为条件。工具要求构建工作树 HEAD 为批准的精确提交，建议将批准提交另行干净检出。 | 待顾问复核与 Owner 确认 |
| 下载文件名 / Download URL / APK SHA-256 | 产物后从实际字节生成并核对。命名模式 `elitesync-<VersionName>-<VersionCode>-<SHA256>.apk`。 | NOT_BUILT |

| 方案 | 访问、更新范围与旧用户影响 | 回滚 |
| --- | --- | --- |
| A. 限定对象体验 | 具名受邀对象，建议由身份验证的制品库或由 Owner 私下逐人交付。更新接口接受任意 channel 且可回退到平台通用配置，现行远端工具要求直接无凭据 HTTPS 200。渠道名、隐藏链接或单独 `internal` 记录均无法提供访问控制。现行正式工具可用于本地 Build/Verify，受控分发与内部客户端更新范围需另经审核；有旧签名的同包名安装使用干净隔离设备。 | 停止分发或撤回访问，保留旧安装和已验 APK。已装候选如需修复，以同正式签名、更高 code 的候选恢复。 |
| B. stable | 通过生产版本接口向符合规则的旧 Android 客户端返回更新。仅在后端兼容、目标 APK 签名和旧用户迁移策略均获验证后考虑。历史 Debug 谱系会阻止同包名原位覆盖。后续若需保持现有用户更新，须单独设计首发迁移，避免旧端被引向装不上的 APK。 | 保留活动和可恢复版本，操作按活动版本和修订原子切换。首次 activate 需验当前活动 APK 的同签名及摘要；既有 Debug 证据无法满足。已装更高 code 用户准备同签名更高 code 恢复包。 |

Owner 决策顺序建议为生产只读检查授权、正式签名谱系与托管方式、体验或发布渠道、版本及最低支持版本、精确源码与端点、候选构建授权。制品生成后再批准准确摘要与下载地址。 [签名报告](V2_RELEASE_SIGNING_LINEAGE_REPORT.md) · [生产预检申请](V2_PRODUCTION_ENDPOINT_AND_BACKEND_PREFLIGHT_PLAN.md)
