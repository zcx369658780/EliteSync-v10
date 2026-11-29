# SWAS 诊断 R2 后 Owner 发布参数

| 参数 | 状态 |
| --- | --- |
| applicationId / VersionName | `com.elitesync / 10.1.18`，既定 |
| VersionCode | `1011804` 候选。现行活动、历史最高、重号及安装序 `UNKNOWN`。 |
| MinSupportedVersionName | 待核兼容与线上记录后批准。 |
| Channel / ForceUpdate | Owner 待定渠道，建议 ForceUpdate `false`。具名邀请需实际访问控制。 |
| Changelog | 正式候选实证后签收。文字、图片与聊天历史为候选范围；实时音视频和原生语音留言暂不可用。 |
| API / WSS | 同一已核公网 IPv4，TLS 保持 PASS。API 403 和 WSS 404 已定位到宿主 Nginx 入口。固定后端、具名登录与认证 WSS 尚待验收。 |
| Download URL / APK SHA-256 | 待核 HTTPS、映射、文件和历史发布，正式 APK `NOT_BUILT`。 |
| 正式签名 | 目标签名及线上旧包谱系待核。 |
| 固定源码 | `576676421522b16d30693b0a261bb375c07880a5`，tree `18bed68a50976a0a9a5e1d7db6b49c8b6edcd1ec`。当前运行 Beta revision 较早。 |

Owner 下一决策建立在具名只读 DB 证据、当前配对恢复、目标容量、隔离候选验收及可逆变更单上。正式 Android 构建、生产部署、旧服务停止、数据迁移、上传与激活分别待批准。 [R2 总报告](V2_SWAS_BACKEND_DIAGNOSTIC_R2_REPORT.md) · [上一版参数](../swas-cutover-preparation-20261129/V2_FIRST_ANDROID_RELEASE_OWNER_PARAMETERS_SWAS.md)
