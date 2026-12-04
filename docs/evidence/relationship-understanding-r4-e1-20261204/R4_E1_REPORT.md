# R4-E1｜玄学算法专业评审准备

`R4_E1_REVIEW_PACKAGE_READY / ADVISOR_REVIEW_PENDING / OWNER_ACCEPTANCE_PENDING / TRADITIONAL_RULE_REVIEW_PENDING_R4_E2`

顾问与 Owner 已带阻断接受 R4-D2，原工程 PARTIAL 保留。Owner 批准 E1 准备专家评审并定向收口。真实出生资料启用仍为 BLOCKED。

## 候选

| 项目 | 已接受 R4-D2 | 本轮 R4-E1 QA |
| --- | --- | --- |
| Package | `com.elitesync.v2relationshipunderstandingr4d2qa` | `com.elitesync.v2relationshipunderstandingr4e1qa` |
| VersionCode | `1011844` | `1011846` |
| 构建源码 | `477c96a534d86810c4b98b7fbe6d3942ce4aaff1` | `72fcbc8972251a3a41340685c63fa51cb52f58b7` |
| SHA-256 | `44f8bd1e43c502739bbad5e9f5d175aca75dcc8d161c87e2c69c7f8b0266b000` | `f7ef982613bacc3e6ee251535882cabdeae7daad68dd412c888c7865cef1a9af` |

E1 VersionName 为 `10.1.18-v2-relationship-understanding-r4e1-qa`。两台 API 36 模拟器均回读安装摘要。隔离 Laravel 继续使用 `8845f34beff68bab0278f9ba64f4289c0122bca9`，与 E1 源码的后端子树一致。首版 1011845 新包名未注册 Android 最近任务通道，画像入口按保护条件禁用。1011846 修复注册并重新装机取证，保留首版结果。

## 交付与操作

- 本地说明书 Word、PDF、Markdown 已制作并核读。盲评册与答案册独立，另有可直接编辑的 Word 意见记录表。盲评转交压缩包只含盲评册及空白意见表，完整包另含 QA APK、合成池、规则、复现说明和摘要。
- App 西占双盘避让文字并保留点位和引线，两盘精确行星和宫尖各自可查。八字以紧凑的双表核对明干支、藏干、十神和五行。紫微借用 R4-C 的固定地支布局，可切换两盘并点宫查星曜、亮度和生年四化。宫干贡献依据见实际触发，完整原始宫干四化在同包结构化盘面。
- MBTI 确认后使用单一确认状态，合成假设与测评来源区分。综合页从实际分项生成取舍说明。参考甲基准 79 中紫微贡献 56，S-34 的西占分项更高。
- 专业案例集支持先选择评审组，再选独立临时编号。初始无已选对象。选择后呈现八字或紫微，主动确认后才呈现同一编号的算法答案。下拉组件打开后聚焦的第一行是随机顺序的第一项。盲评样本由实验分层和抽取，适合发现规则分歧，外推受限。 [体验原图](SCREENSHOT_MANIFEST.md)

## 计算复核和阶段边界

- 原始 48 池摘要 `c6e1d9055494c798f545a829535b90e2198dfbda41cb1f138b14aaad92b7271a`。复核七组实验的首位、对照及短名单分项。扩展池 `synthetic-review-v1-96` 含 96 个候选及 4 个独立参考，十二时辰与男女交叉，两次实际排盘的结果摘要一致。案例选择与临时顺序种子为 20261204。 [扩展池与试验摘要](EXPERIMENT_SUMMARY.md)
- 单独消融西占日月、八字日支、紫微禄／科、紫微忌时，四组参考的综合首位分别改变 1、2、3、2 组。三项联合归零改变 4 组。核对 1,920 条 PHP 复算及 80 项首位与指数。维持当前规则和权重。
- 定向 Dart 分析通过。1011846 的 API 和 App 验证分别记录于 [运行补验](SCREENSHOT_MANIFEST.md)。本轮实际 App 仅使用合成身份与合成盘，App 运行证据与专业人士的传统规则审查独立。
- 仍待专业人士评议八字年日界、条件性冲合、取用神与紫微夫妻或其他宫位、跨盘参照的依据及权重方向。西占中点 Composite 仍未实施。参数尚未校准，真实婚恋预测效度未验证。
- 主题档是未来真实共享的默认候选。跨版本累计披露、三盘详细报告联合披露、API 26–35、厂商系统、异常上报及生产容量继续待核。ES-MATCH-V1 隔离冻结继续有效，生产默认使用 `questionnaire_bilateral_v1017`。正式 stable 保持 10.1.18 / 1011804，10.1.19 维持 RELEASE_BLOCKED_PARTIAL，Issue #16 OPEN，注册关闭。TLS 独立跟踪。 [冻结记录](../matching-v1-p3-r1-20261204/ES_MATCH_V1_FREEZE.md)

## 后续正式版本准备度

Owner 于 2026-12-04 确定，异地专业人士以正式发布的新版本 APK 和实际远程 HTTPS 服务评审八字、紫微及理想匹配画像。R4-E1 的隔离候选、说明书、盲评和答案材料供本阶段工程及读稿验收。R4-E1 获顾问和 Owner 接受后，按下一阶段任务单推进集成。

| 核验项 | 现有证据与正式版本需完成的验收 |
| --- | --- |
| Stable 与本机成果 | 正式 stable 为 `com.elitesync / 10.1.18 / 1011804`，配套源码 `edd6a299462682ee72ca1b51e734e100272fcbae`。R4-E1 QA 为 `com.elitesync.v2relationshipunderstandingr4e1qa / 1011846`，源码 `72fcbc8972251a3a41340685c63fa51cb52f58b7`，经本机隔离 HTTPS 运行。源码祖先已核对包含已接受的每周慢约 P5 和理想画像 D2，冻结匹配实现来自独立源码 `21ec3938a7f8443f43d60a70eaada680d5040c1e`。正式版本须将这些成果落实到同一对客户端和 Laravel 制品，依现行谱系确定版本号。 [Stable 标签](https://github.com/zcx369658780/EliteSync-v10/tree/v10.1.18) |
| 客户端和远程后端集成 | 确定同源 Android Host、Flutter、Laravel、数据迁移、Worker 和排盘规则版本，核对运行镜像中的 PHP、Python、Node、时区与星历依赖及规则摘要。用正式候选在异地网络实际完成登录、本人资料和三盘计算、综合画像、同一合成参考切盘、独立盲评、解盲和规则对读。每周慢约、关系理解及综合报告按已接受范围验证兼容性。 |
| ES-MATCH-V1 策略与执行 | 生产沿 `questionnaire_bilateral_v1017`。后续纳入冻结策略 `questionnaire_bilateral_v1017+blossom35-lex-v2`。在指定远程环境核对 NetworkX 3.5 Blossom、Python 依赖、Laravel Worker、版本化策略配置、任务账本、输入冻结、租约续租和 fencing。合成账号实际完成报名、冻结、建图、求解、权威复核、提交、揭晓及无候选结案。独立核对原始问卷总权重、合格等待及同轮可复现随机决胜的三级词典序。人格与玄学排序权重保持零，常规参数研究保持冻结。 [策略冻结](https://github.com/zcx369658780/EliteSync-v10/blob/088aa74b34e9c3a2589dc579a14456e311904693/docs/evidence/matching-v1-p3-r1-20261204/ES_MATCH_V1_FREEZE.md) |
| 故障与可控回退 | 在远程隔离目标验证求解超时、Worker 中断、输入或权限变化、旧租约提交和数据库写失败，核对事务回滚及无半写结果。同轮显式重试需结果一致，已提交轮次不得重领。贪心回退由版本化配置显式选择并作用于后续轮次。部署回退另演练配套镜像、配置、迁移兼容和候选读写审计。冻结证据覆盖本机至 128 人实际轮次，远程运行待验。 [隔离匹配证据](https://github.com/zcx369658780/EliteSync-v10/blob/90393ff166f3aecf10b1ac5e9bbae7ea06cbaa43/docs/evidence/matching-v1-p3-r1-20261204/MATCH_V1_P3_R1_REPORT.md) |
| 受邀评审与真实资料 | 优先评估具名单、可撤销、按任务期限开放的受邀账号。公众注册保持关闭。建议以合成资料验证受邀账号、功能开关、盲评编号、作答后查看答案及退出后清除状态。真实本人出生资料、任何双人共享和数据留存须专项验收及授权。主题档仍是未来共享候选。跨页面、跨规则版本、联合详细披露、撤回与历史缓存、异常上报以及 Android API 26–35 和厂商后台预览仍须核定。 [综合报告隐私证据](https://github.com/zcx369658780/EliteSync-v10/blob/90393ff166f3aecf10b1ac5e9bbae7ea06cbaa43/docs/evidence/relationship-understanding-r4-d1-20261204/R4_D1_REPORT.md) |
| 正式签名与前向恢复 | 正式包以稳定应用标识和同一正式签名谱系完成从 `1011804` 原位升级，核对签名证书、递增版本码、登录和本机资料保留。已安装版的数据状态应用更高版本码的正式同签名恢复包验证。服务端同时复验渠道暂停、旧客户端兼容、迁移与回退、配对恢复及审计；生产操作与正式签名待具名授权。既有 `10.1.19` 同签名和前向恢复为 `BLOCKED / NOT_RUN`。 |
| TLS 与容量 | 已记录的最近公网复核为 2026-12-02 19:26 北京时间，健康接口 200、stable 一致，证书在当次复核有效，到期为 12 月 6 日 21:28:21。当前续期部署状态沿独立 TLS 跟踪，以当轮记录为准。正式候选还须从异地 Android 网络验证 HTTPS、认证及需用的 WSS。生产容量 `PARTIAL`，实际远程评审负载、Worker 查询和资源余量待核。正式发布门禁、Issue #16、完整 TalkBack 延期沿现行记录。 [发布资格 R4 记录](https://github.com/zcx369658780/EliteSync-v10/blob/088aa74b34e9c3a2589dc579a14456e311904693/docs/versions/release-readiness-10119-20261201/R4_REPORT.md) · [Issue #16](https://github.com/zcx369658780/EliteSync-v10/issues/16) |

建议下一阶段任务书依次完成正式候选定版与受邀访问方案、远程合成集成及 ES-MATCH-V1 验收、隐私与签名升级和恢复验收，再提交明确范围的 Owner 发布决定。届时以实际制品与运行证据评定准备度。`10.1.19` 维持 `RELEASE_BLOCKED_PARTIAL`，真实出生资料维持 `BLOCKED`，ES-MATCH-V1 维持隔离工程冻结。本轮的后续工作只记录计划。
