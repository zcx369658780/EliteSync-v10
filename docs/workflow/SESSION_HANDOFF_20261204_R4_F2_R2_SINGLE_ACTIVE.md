# EliteSync 会话交接｜R4-F2-R2 单一活动版本

2026-12-04，北京时间。停点为 **R4_F2_R2_MAINTENANCE_AUTHORIZATION_PENDING**。本交接记录进度与授权来源。

## 当前基线与已接受工作

- 本机正式文档工作区为 D:/EliteSync-v10-clean-20261129，分支 clean 跟踪 GitHub main。R4-F2-R2 固定证据提交为 721677aab19bb1a6f063fea94071a4538c15bc43。开工时核对实际远端与本地状态，保护最新开发树和暂存区。 [当前状态](ACTIVE_STATE.md)
- 每周慢约 P1–P5 已结项，S0 和关系理解 R1–R3 已获阶段接受。R4-E1 评审材料带阻断接受，合成盲评与答案分开保留。专家远程使用和真实资料启用仍待各自验收。 [历史证据入口](ACTIVE_STATE.md)
- Stable 为 com.elitesync 10.1.18 / 1011804，源码 edd6a299462682ee72ca1b51e734e100272fcbae。候选 10.1.20 / 1012000 客户端源码 e3e445905452b619f7f0cb82770cd3015c5b2d42，后端 eea711e9cb7860d91dadb81e11cf23b8ad59c54d。R1 正式签名、API 36 离线同签名升级、专用 1012001 前向恢复、本机后端镜像及策略门禁验证已获接受。签名制品身份及摘要见报告。 [R1 报告](../evidence/relationship-understanding-r4-f2-r1-20261204/R4_F2_R1_REPORT.md)

## Owner 决策与工作流

- 阿里云采用 SINGLE_ACTIVE_RELEASE / LEGACY_COLD_BACKUP。现有公网 IPv4、443 和 IP SAN 优先分时复用；旧版保留固定镜像、数据库和私有媒体配对、配置、摘要与恢复步骤。可逆停用以消除依赖为前提。正式路由变更或 Stable 中断须具名批准维护窗口。 [Owner 决策](../decisions/OWNER_DECISION_LOG.md) · [运行规则 §7.6](PROJECT_OPERATING_RULES_V2.md#76-阿里云单一活动版本)
- 生产迁移、策略激活、真实出生资料、外部账号开通与正式 APK 发布各有独立授权。公众注册关闭，正式匹配保持贪心，Issue #16 OPEN。沿用 V2.0，工程自验、顾问评审、Owner 接受与发布分开记录。 [当前工作流](CURRENT_WORKFLOW.md)

## 最新现场及下一授权

- Beta 的数据库、配对媒体、活动配置及五个固定镜像已冷备，八项 SHA-256 校验通过。本机禁网恢复 119 张表，SQL 重导逐字节一致，两条媒体记录均对应归档。Nginx 默认路由仍指向 Beta，Stable 引用共享星历，因此 Beta 仍运行。归档后可用内存 271–285 MiB，停用后资源和单栈容量未测。 [R2 报告](../evidence/relationship-understanding-r4-f2-r2-20261204/R4_F2_R2_REPORT.md)
- 现行公网 IP 证书有效至北京时间 12 月 10 日 09:18:08，独立 IP 续期最近一轮成功。通用 Certbot 的旧域名 HTTP-01 返回 403；匿名 WSS 探测为 502，现行服务在拒绝授权时提前关闭。具名授权 WSS、正式包远程 Android、登录及业务数据保留、在线恢复均待验。 [R2 网络回执](../evidence/relationship-understanding-r4-f2-r2-20261204/R4_F2_R2_REPORT.md#tls-与-wss)
- 冻结策略 questionnaire_bilateral_v1017+blossom35-lex-v2 保留原分配规则。合成签发器的具名签发、撤销及到期已验证；正式参与凭据路径尚未实施，专业评审资格独立。远程 Laravel Worker 正样本及完整轮次待验。 [R2 资格回执](../evidence/relationship-understanding-r4-f2-r2-20261204/R4_F2_R2_REPORT.md#具名参与资格与正式匹配)
- 上一轮建议北京时间 12 月 5 日 07:00–08:30，尚未获批。新会话先检查是否有具名 Owner 授权及窗口是否仍可用。获批后 fresh 复核 Stable、Beta 默认转发、回切材料、备份和测试来源，再按报告分时进行合成验收与回切。相关权限为暂停和恢复 Stable、处置 Beta 默认路由并可逆停用、让具名合成来源短时使用同一 443。 [维护窗口与恢复](../evidence/relationship-understanding-r4-f2-r2-20261204/R4_F2_R2_REPORT.md#建议维护窗口与恢复)
