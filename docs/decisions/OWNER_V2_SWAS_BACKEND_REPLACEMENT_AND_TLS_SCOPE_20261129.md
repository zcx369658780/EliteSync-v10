# Owner 决定｜EliteSync V2 首发范围、SWAS 后端替换与 TLS 授权（2026-11-29）

## 已确认的产品决定

1. Owner 已亲自体验 UI-S4 本地 APK，结论为“合格，体验大幅度改善，可以准备开会讨论”。UI-S4 工程验收仍保持 \`UI_S4_QUANTITATIVE_ACCEPTANCE_PARTIAL\`，不因体验接受而改为完整 PASS。
2. 首个正式 Android APK 的路线版本为 \`10.1.18\`。VersionCode \`1011804\` 仅为候选，须核对线上历史和已安装版本后批准。
3. 首发 Production 暂不提供 LiveKit 实时音视频通话和原生语音留言。Production 隐藏相关入口；旧通话路由显示不可用说明；历史语音条目可查看但不播放。文字消息、图片消息、聊天历史及既有权限合同保留。RTC/语音留言接口和历史数据保留。Production Manifest 移除 RECORD_AUDIO、CAMERA；QA 权限不变。
4. 普通注册继续受 R04-A 协议门禁。真实 Push、KYC、供应商及数据权利外部处理没有因此获准。

## SWAS 后端替换方向

5. Owner 允许旧版 EliteSync 专属应用服务在计划内切换时停止并由 V2 替换，不要求永久保留旧版业务后端。
6. 用户账户、资料、关系、消息、私有媒体、审计、必要历史数据库和恢复材料必须保护。不得清空旧库后直接安装 V2。
7. 采用方案 B：先隔离验收，再在现有 SWAS 计划内切换。Nginx、SSH、TLS、Docker、DevPilot、LiveKit 和未归属服务不得误停。
8. Owner 已授权一次性生产只读诊断；R2 诊断中的 root 入口是单独具名只读授权，不构成后续生产写权限。

## TLS 限定生产变更授权（已完成）

9. Owner 曾单独授权 SWAS IP SAN TLS 证书续期、安装、Nginx 配置检查、平滑 reload 和失败恢复。执行报告状态 \`V2_SWAS_TLS_RENEWAL_PASS\`，顾问已接受。
10. 该授权不包含 API 403 / WSS 404 修复、Nginx 业务路由修改、服务停启、后端部署、数据库操作、APK 上传或版本激活。

## 当前未授权事项

以下事项均须后续独立任务单和 Owner 授权：
- V2 正式后端部署及生产切换。
- 旧版服务停止（未来计划内可停止，但具体服务和窗口须具名批准）。
- 生产数据库迁移或写入。
- 生产备份创建、恢复及数据迁移。
- Nginx 业务路由、来源 allowlist 或 WSS 转发修改。
- 正式签名 APK 构建、上传、暂存、激活和 stable 发布。

## 当前工程状态

- SWAS 后端诊断 R2 已获网页 GPT 阶段性交付接受，仍有数据恢复、DB 只读身份、固定候选部署、资源容量等阻断。
- TLS 专项 \`V2_SWAS_TLS_RENEWAL_PASS\`。
- API 403 根因为宿主 Nginx 来源 allowlist 在 Laravel 前拒绝。
- WSS 404 根因为宿主 Nginx 在转发前拒绝 Upgrade；V2 Beta 当前 Workerman 未启用。
- 当前数据库与私有媒体同一恢复点的配对恢复尚未验证：\`CURRENT_MATCHED_RESTORE_NOT_VERIFIED\`。
- 正式 APK \`NOT_BUILT\`；生产切换 \`NOT_AUTHORIZED\`。

## 下一会话

Owner 已同意下一阶段集中任务的方向：固定 V2 候选隔离部署、当前数据库/私有媒体配对恢复验证和资源容量验收。任务单应在新会话由顾问核对最新状态后下达；本决定本身不授权执行该任务。
