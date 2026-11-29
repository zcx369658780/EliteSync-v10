# EliteSync V2 首个正式 Android APK Owner 参数 R2

本表承接 Owner 2026-11-29 决定，取代 R1 的 `10.0.0 / 10000000` 建议。历史 R1 文件保留。路线版本采用 V3.0 的具名 `10.1.18` UI 收口补充决定。 [V3.0 具名版本补充](../../../../../architecture/ELITESYNC_V10_PRODUCT_ROADMAP_V3_0_ADDENDUM_20261116_V1018_UI_CLOSEOUT.md) · [R1 参数历史](../r1-20261129/V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_R1.md)

| 参数 | R2 状态 |
| --- | --- |
| VersionName | Owner 确定 `10.1.18`，Release 字段无 `-dev`、`-qa`、`-staging`。 |
| VersionCode | 候选 `1011804`。R1 已核本机同包名证据最高 `80400 / 0.08.04`，正式候选在 versionName 和 code 两轴均较高。已查到 `1011804` 用于 `com.elitesync.v1018dev` 和 `com.elitesync.v2qdev` 的历史 `10.1.18-dev`，以及 UI-S4 的独立 `com.elitesync.v2uis4qa / 1011818`。已核本机资料未见同包名冲突。线上历史是否使用 `1011804`、当前活动和最高历史 code、目标群同包名实际已装最高 code 与证书均 UNKNOWN。出现冲突或版本排序不一致时停住，Owner 重新选值。 |
| MinSupportedVersionName | 待兼容性与线上最低支持版核实后批准。 |
| ForceUpdate | 建议 `false`，未批准线上执行。低于最低支持版仍可能收到强更语义。 |
| Changelog | 待实际 Release 候选。应列 UI-S4 已启用范围和经 Owner 决定的 RTC、语音留言限制。 |
| Channel | A 具名邀请交付或 B `stable`，由 Owner 选择。 |
| API Origin / WSS Origin | `https://<已核实ECS公网IPv4>/` 与 `wss://<同一ECS公网IPv4>/`。实际 IP、IP SAN、TLS 信任与 WSS Upgrade 待核。 |
| Download Origin | 同一公网 IP 或独立受验证 HTTPS 域名，由 Owner 选择。分别核 TLS 和静态映射。 |
| Signer SHA-256 | UNKNOWN，待受保护的正式签名密钥及公钥指纹；当前线上旧包证书待核。 |
| Source Commit | 候选 `8c3c74b73d7ad6c6a8b8b59399d0175c9f082029`，tree `49b7b84da3a5d7f2934d66dc2219e3abf484ae2d`，待顾问独立复核及 Owner 固定。 |
| 下载文件名 / 精确 URL / APK SHA-256 | `NOT_BUILT`，以实际候选产生。 |

历史开发及签名证据。 [v10.1.18 工程报告](../../../../v10.1.18/IMPLEMENTATION_REPORT.md) · [Q 历史测试报告](../../../q-20261120/V2_Q_PHONE_TEST_REPORT_20261120.md) · [R1 签名盘点](../r1-20261129/V2_RELEASE_SIGNING_LINEAGE_REPORT.md)

## 渠道对照

| 维度 | A. 具名邀请、身份验证分发 | B. 公开 stable |
| --- | --- | --- |
| 下载权限 | 受认证库或受控逐人交付。服务端核邀请身份与制品 ACL，撤销邀请要能终止后续获取。猜不出的名称、链接与渠道参数均不提供权限。 | 版本检查和 APK 可公开读取，HTTPS 公共静态路径上使用版本/摘要不可变文件名。 |
| 版本检查权限 | 当前版本接口可由任意请求指定 channel。方案 A 先采用私下交付、无公开更新记录。若要实现受保护的检查或自动更新，元数据接口和下载都须具备身份认证和访问控制，当前未建设。 | 匿名查询 stable。由版本和最低支持条件控制推荐，同包名签名和 Android 版本序控制实际安装。 |
| 已安装用户 | 限邀请对象。旧 Debug 同包安装应保护，按批准使用干净环境。内部包到 stable 的渠道、版本号、同签名升级路径须另验。 | 影响所有轮询 stable 的合适版本。旧签名无法升级时，公开首发保持阻断，待解决旧群的迁移及不兼容更新提示。 |
| 文件控制与撤回 | ACL 撤销和停止交付。已保存字节与已装版本仍需同签名修复。 | 按审批暂停元数据可停止新推荐。静态链接或副本撤回、清理另行处理。 |
| 工具及回滚 | 当前工具可本地 Build/Verify，远端公开发布步骤限定 stable。后续按邀请系统的方法撤回许可或批准发同签名更高 code。 | 首次激活、暂停、同签名修复恢复分别批准。后续有可逆版本时才用常规元数据回滚。 |

Owner 待决定事项包括生产只读核验窗口与权限、签名谱系、邀请或 stable、对旧版用户的保护、RTC/语音留言放行口径、版本参数及构建授权。 [首发与回滚](V2_FIRST_RELEASE_ACTIVATION_AND_ROLLBACK_DESIGN.md)
