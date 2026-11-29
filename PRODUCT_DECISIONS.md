> **LEGACY / HISTORICAL｜历史产品决定**。以下原文按形成时点保留。当前进度查阅 [ACTIVE_STATE](docs/workflow/ACTIVE_STATE.md)，现行 Owner 决定查阅 [OWNER_DECISION_LOG](docs/decisions/OWNER_DECISION_LOG.md)，协作方式查阅 [CURRENT_WORKFLOW](docs/workflow/CURRENT_WORKFLOW.md)。

# EliteSync-v10 当前产品与交付决定

## 2026-11-28 UI-S4 Owner 授权执行索引

UI-S4 工程交付为 `UI_S4_QUANTITATIVE_ACCEPTANCE_PARTIAL`，顾问独立复审及 Owner 决定待回。固定源码 `0ca97a15`，Android QA `1011818`。普通注册沿 R04-A，发布状态 `R1_PARTIAL / CLOSED_BETA_NO_GO / PRODUCTION_NO_GO`。 [UI-S4 验收报告](docs/versions/v2/cloud-r0-20261121/ui-s4-20261128/V2_UI_S4_QUANTITATIVE_UX_ACCEPTANCE_REPORT.md)

Owner 已要求归档本会话的进度、决定与工作流。 [UI-S4 交付交接](docs/workflow/SESSION_HANDOFF_20261128_UI_S4_DELIVERY_AND_REVIEW.md)

## 2026-11-28 Owner接受 UI-S3-R 阶段性交付并授权 UI-S4

Owner明确表示当前 UI-S3-R 版本整体很好，认可顾问复审建议，并要求下达 UI-S4 量化验收任务单。此决定：
- 接受 UI-S3-R 的阶段性交付和具名范围，不将 `UI_S3_R_VISUAL_AND_INTERACTION_REFINEMENT_PARTIAL` 改写为 PASS。
- 授权 UI-S4 全 APP 量化验收，任务单为 `V2_UI_S4_QUANTITATIVE_UX_ACCEPTANCE_20261128`。
- S4-01优先修复首页频道选中态3.57:1对比度FAIL；随后固定唯一QA APK，在同一候选完成U01–U12、1230条文案最终处置、无障碍、社区长列表、通知深链、Profile性能及既有功能回归。
- 普通注册继续受R04-A协议正文/版本门禁；TEST_ONLY登录与普通注册分别记账。
- 仅授权本地隔离环境、虚构账号、双模拟器、S4-01最小修复及必要测试适配。真实用户/账号、实体手机、共享Staging、公网、真实KYC/Push/供应商、真实数据外发、main合并、正式内测和生产发布不在本次授权内。
- 当前目标是完善基础功能与使用体验，供Owner亲自体验并与同事讨论；公司注册、软著、备案及首测暂不讨论。

固定基线：UI-S3-R源码 `d8bec8bd856a281ecf2160c4e9dfe1801f22031b`；交付 `b999bcb6cef2d2fe339b761b7054e36dadeeb524`；tree `f29cbfb46b214f441c73c3fc8eb8e4da0fd129e0`；QA `com.elitesync.v2uis3rqa / 1011817`；APK SHA-256 `ac5f64efdd90ac3db229cf5b23b04861133934756308f061512313a3abb0f77b`。

状态：`UI_S3_R_VISUAL_AND_INTERACTION_REFINEMENT_PARTIAL / UI_S4_TASK_ISSUED / CODEX_ACK_PENDING / UI_S4_NOT_STARTED / R1_PARTIAL / CLOSED_BETA_NO_GO / PRODUCTION_NO_GO`。

详见：
- [Owner决策记录](docs/decisions/OWNER_V2_UI_S3_R_ACCEPTANCE_AND_UI_S4_AUTHORIZATION_20261128.md)
- [UI-S4任务单](docs/versions/v2/cloud-r0-20261121/ui-s4-20261128/V2_UI_S4_QUANTITATIVE_UX_ACCEPTANCE_TASK_20261128.md)
- [会话交接](docs/workflow/SESSION_HANDOFF_20261128_UI_S4_QUANTITATIVE_ACCEPTANCE.md)


## 2026-11-28 Owner 接受 UI-S3 阶段成果并授权 UI-S3-R

Owner 接受 UI-S3 阶段成果及顾问复审结论，授权 `V2-UI-S3-R-VISUAL-AND-INTERACTION-REFINEMENT-20261128` 七项定向收口、隔离模拟器验证及现有开发分支同步。按冻结方案 2 优先还原首页和三盘，保留双方决定、独立聊天许可、撤权和退出确认。UI-S3-R 工程结果待 Owner 与顾问集中复审，UI-S4 尚未启动。 [集中报告](docs/versions/v2/cloud-r0-20261121/ui-s3-r-20261128/V2_UI_S3_R_VISUAL_AND_INTERACTION_REFINEMENT_REPORT.md)

## 2026-11-28 Owner 冻结方案 2 并授权 UI-S3

Owner 接受 UI-S1 方案 2 交互原型及 UI-S2 背景修改版，要求各界面体现构成主义与二次元的极简清新画风。首页和「我的三盘」优先。普通注册按 R04-A 在协议正文、来源及版本核实前继续暂停。Owner 授权本地 Flutter 实施和合成模拟器验收。UI-S3 工程结果交 Owner 与网页 GPT 顾问集中复审。 [冻结设计合同](docs/versions/v2/cloud-r0-20261121/ui-s3-20261128/V2_UI_DESIGN_CONTRACT_FINAL.md)

## 2026-11-28 Owner 通过 UI-S1 方案 2 交互原型

Owner 选定方案 2，确认首页和「我的三盘」为重点页面。Owner 体验后通过当前交互原型，并把多处 UI 背景留白交由网页 GPT 顾问修改设计。当前等待顾问评审与 Owner 后续复核。 [Owner 原结论](docs/decisions/OWNER_V2_UI_S1_DIRECTION_2_PROTOTYPE_ACCEPTANCE_20261128.md) · [设计稿与评审材料](docs/versions/v2/cloud-r0-20261121/ui-s1-20261128/V2_UI_S1_ADVISOR_REVIEW_20261128.md)

## 2026-11-28 Owner 接受 UI-S0 并授权 UI-S0-R

Owner 接受固定提交 `2310d0aa7ac5a9e03273952d13539bdd212ca0fd` 的操作成本与文案审计基线，授权 `V2-UI-S0-R-FUNCTIONAL-REMEDIATION-20261128` 的四项定向工作。后续按可量化的操作成本下降评价简化，认可统一三盘入口、独立盘面视觉表达和计算设置与历史结果分离的设计方向。正式 UI-S1 的信息架构和实施范围待 Owner 另行决定。 [原审计](docs/versions/v2/cloud-r0-20261121/ui-s0-20261127/V2_UI_S0_INTERACTION_AND_COPY_AUDIT_REPORT.md) · [定向收口](docs/versions/v2/cloud-r0-20261121/ui-s0-r-20261128/V2_UI_S0_R_FUNCTIONAL_REMEDIATION_REPORT.md)

## 2026-11-27 Owner 授权 RC-E 发布准入证据收口

Owner 授权 V2-RC-E-RELEASE-EVIDENCE-CLOSURE-20261127 的六个证据工作包。RC-D 七项决定继续有效。RC-E 集中评估已完成，封闭内测及生产保持 NO_GO。法律与资产依据、注册可信离线 T0 及新设备或公网补证的具体范围各留待 Owner 确认。 [RC-E 集中报告](docs/versions/v2/cloud-r0-20261121/V2_RC_E_RELEASE_READINESS_EVIDENCE_REPORT.md)

## 2026-11-27 Owner RC-D 最终产品决定

Owner 沿用 NEW-PC-04 的 O05-X A。本轮新增选择为 NEW-PC-05 A（官方原创与受控推荐）、D0 A（旧 POST 保留 409 和现有有限只读兼容）、D4 A（真实对象删除渠道暂不可用）、E1 A（维持正式匹配的真实身份门禁）、E2 A（首期仅站内通知）和 E3 A（先核法律、来源和资产依据）。等待 Owner 与网页 GPT 顾问确定 RC-E 范围。 [正式决定](docs/decisions/OWNER_V2_RC_D_FINAL_PRODUCT_DECISIONS_20261127.md) · [RC-D 历史审议材料](docs/versions/v2/cloud-r0-20261121/V2_RC_D_OWNER_DECISION_DOSSIER_20261127.md)

## 2026-11-27 Owner 委托 V2 RC-D 决策材料

Owner 以 `V2-RC-D-OWNER-PRODUCT-DECISIONS-20261127` 授权整理 NEW-PC-04/05、D0 旧排盘、对象级数据权利及 E1–E3 外部要求。RC-D 交付为待审材料。原 O05-X A、O11、NEW-PC-03 A、RET/HIS/OBJ 的具名接受范围沿原决定。新增策略、实际受理与外部接入为 `OWNER_PENDING`。顾问集中审阅与 Owner 选择分别记证。 [RC-D 决策材料](docs/versions/v2/cloud-r0-20261121/V2_RC_D_OWNER_DECISION_DOSSIER_20261127.md)

## 2026-11-27 Owner 启动 V2 RC-F

Owner 以 `V2-RC-F-ROADMAP-FUNCTION-CLOSURE-20261127` 授权集中完成独立软件的安全与可靠性、内容权限、数据权利、关键旅程与可访问性、PHP 兼容及私有媒体审计。先收口既定路线图，再决定全 APP UI-S，延续构成主义与二次元极简并保留明确确认、双方同意、撤权、退出与隐私控制。现场验证沿本机隔离环境与合成数据。正式 UI-S、外部依赖、历史接口策略和发布保留各自决定。 [M4-R 顺序决定](docs/decisions/OWNER_V2_M4_R_ROADMAP_BEFORE_UI_SIMPLIFICATION_20261127.md) · [RC-F 集中报告](docs/versions/v2/cloud-r0-20261121/V2_RC_F_ROADMAP_FUNCTION_CLOSURE_REPORT.md)

## 2026-10-19 Owner后续10.x方向（本次仅文档同步）

已确认方向见[Owner决定补充V1.0](docs/decisions/OWNER_PRODUCT_DECISIONS_20261019_LONG_TERM_RELATIONSHIP_V1_0.md)：长期恋爱关系为主线，搭子是独立社交场景；关系只决定资料分享上限，字段自愿、可撤回，身份证/精确生辰/私聊/内部安全记录不随关系解锁。正式恋爱须双方有效实人核验及明确确认；请求≠Messaging Consent，好友≠恋爱，不开放陌生人直达私信。拉黑约束查看/联系/重加，解黑不自动恢复关系或同意。

正常拒绝、取消、反悔及拉黑不是违规；内部风险记录需核实、分级、可申诉，不向未来对象公开；AI只辅助审核/表达，不能终裁。未来平台活动、收费详细解释及员工指导属于条件方向，当前不付费、不招募、不核验供应商。具体额度/字段/认证、AI、Push/支付许可及费用仍待各版冻结。公司/备案/上架延期；本地备份数据库不等于删除现有受控云库。

[10.x后续路线V1.0](docs/architecture/ELITESYNC_10X_POST_RESTORATION_ROADMAP_20261019_V1_0.md)将1.1～1.7列为规划，未冻结/派发/实施，不等于24候选全部获批。既有D1～D6、历史06/07原件与冻结AC保留；本次文档授权不含功能或运行授权。


## 2026-10-19 Owner决定：暂缓备案/公司主体，继续完善功能并保留受控开发连接

Owner决定：**目前不是内测版**。先把EliteSync完善为功能较完整的社交婚恋APP，未来由Owner与同事开会审议产品质量；仅在质量达标、确定可能正式运营/上架之后，再讨论公司注册、域名/网站备案、APP备案及相应经营资质。现阶段不把这些外部手续作为继续研发的前置条件，不自动申请公司、备案或许可，也不启动下一功能版的具体范围；后续要在版前另与Astra讨论。

Owner希望开发环境可采用固定IP形式连接APP/后台。经正式规则核验，**中国内地网站即便仅以公网IP提供互联网信息服务仍受备案要求约束**，不能通过裸IP规避未备案域名拦截。因此当前仅授权**已准入的开发隧道/loopback或受控私有网络中的IP/endpoint配置收口**；不授权无备案公网IP对外提供APP或独立Web后台服务，不新增公网监听、安全组/防火墙改动、付费服务或未批准的对外网络访问。旧受控SSH仅可沿用本地开发已有授权，不恢复同事服务器登录路径。

v10.1.0冻结AC原文不改：外部Web后台邀请访问AC-10.1-08维持PARTIAL；此前9项限定通过不等于整版接受，v10.1.0目前PARTIAL/NOT_ACCEPTED。本轮是同版后续任务，核实并保留已验证云端开发成果、整理地址配置与备案技术材料；不是v10.1.1或K10。正式接续任务：[DEV_ACCESS_AND_FILING_DEFER_CONTINUATION_TASK.md](docs/versions/v10.1.0/DEV_ACCESS_AND_FILING_DEFER_CONTINUATION_TASK.md)。需要Owner手动派发Codex后方可执行。


## 2026-10-18 Owner批准：v10.1.0阿里云开发试点与管理员恢复

Owner明确下一版本从**v10.1.0**开始，不使用v10.0.12作为下一版本编号。当前仍处开发阶段、尚非内测版。Owner希望将已接受的EliteSync产品部署至阿里云，并恢复管理后台和必要管理员权限，以便Owner与受邀同事开展产品讨论和会议。

管理员旧账号信息丢失属于可控开发损失，不必无限追溯；但任何修改前仍须对管理员/角色关联记录及必要配置做一次简单、可验证备份。可安全恢复旧账号则恢复最小必要权限；否则创建专用开发管理员并通过受控本地通道交付凭据。凭据不得写入Git、日志或报告。

冻结计划为[docs/versions/v10.1.0/plan.md](docs/versions/v10.1.0/plan.md)。 [Codex综合任务单](docs/versions/v10.1.0/task_order.md)。本次只冻结范围，Codex仍需Owner手动派发后方可实施。授权目标是隔离开发试点与真实端到端验收，不是公开内测/生产发布。优先使用虚构测试账号；不导入真实用户全库、聊天正文、出生资料或私人媒体。不得未经授权新增公网/安全组/防火墙规则、购买服务或扩大真实数据用途。生产切换另行决策。



## 2026-10-18 Owner批准 v10.0.10 K08 安全集成与本地接续（尚未派发Codex）

v10.0.10 已于2026-10-18获Astra`ACCEPTED WITH OBSERVATIONS`并固定[正式验收](docs/versions/v10.0.10/acceptance.md)。Owner明确回复**“可以我同意，请进入K08”**，批准参照v10.0.9已成功的方法，将被独立接受的`apps/services`产品完整对象安全集成至实时main，保留main更新的Owner/计划/验收资料、LOCAL_ONLY和原dirty根，在既有受控干净连续本地基线安全接续，完成必要定点验证、普通non-force push及本版精确临时审阅分支清理。**这是一项已明确批准但尚未向Codex发出综合任务单、没有执行的授权，不表示新版产品已经合main或进入下一功能版。**

本会话长度触发了Owner要求先GitHub交接；新会话应直接根据[完整交接](docs/migration/ASTRA_HANDOFF_20261018_V10_0_10_K08_APPROVED_PENDING.md)和固定验收发布**一份**综合Codex K08任务单供Owner手动转交，不能重新请求相同“是否进入K08”的审批。授权限于该K08的本地代码/证据保护、受控Git正常集成及必要验证，不含生产、旧真实数据库、原备份清理、系统UAC/防火墙、额外RTC网络、算法收费许可、真实生辰外发、未批准的下一版研发。Owner D1～D6、v10.0.10方案A和八项冻结AC保留。


## 2026-10-17 Owner确认：v10.0.10 采用玄学恢复范围方案A

Owner在Astra审查完[Codex版前报告](docs/versions/v10.0.10/PLAN_CANDIDATE.md)并提出A/B恢复范围后明确答复：**“我同意选A”**。因此v10.0.10集中恢复八字、紫微、西方**本命三盘及旧版有证据的本命扩展**，其中大运流年与紫微运限为本版必达；旧合盘、行运、回归、法达等真实已实现的动态/关系盘具名留给后续功能恢复，必须在最终APP+Web联合验收/内测前收口或由Owner单项更改范围，不得静默删除或永远标Later。唯一[正式冻结计划](docs/versions/v10.0.10/plan.md)已经归档，冻结功能目标与8项AC，但**尚未手动派发实施**，不授权购买许可、生产/真实数据操作或新系统提权。既有D1～D6完整继续有效，原冻结Owner决定Blob历史身份不被改变。

## 2026-10-15 Owner正式批准：v10.0.9 D4～D6功能、受控RTC环境与后续排程

Owner在Astra基于[本版可行性](docs/versions/v10.0.9/FEASIBILITY_RECOMMENDATION.md)提出D4～D6后明确回复：“可以，三项按建议批准”。以下是**已批准的产品范围与有限环境权限**，不是Codex自提方案或功能实现证明；须待Astra发布不可变v10.0.9正式plan，Owner再**手动派发**后才能实施，不因本次文档落地启动服务或新增设备权限。D1～D3继续有效。

- **D4｜v10.0.9以RTC真实双端语音＋实际视频通话、私有短视频附件与既有文字/图片权限回归为正式目标。** 对原版视频通话“视频预留”的事实保持准确：本版明确批准**补建可操作的视频能力**，不得冒称旧版已有完整真实视频。真实RTC需要两端APP与同一Laravel/MariaDB、可信CN/MC当前状态和独立来电接听；发JWT/写call状态不算双端媒体交付。私有短视频应贯通APP选取、受限上传、可信处理/播放、消息关联、按当前权限读取与撤权拒绝。现有聊天图片/文字只作受影响回归，不重做0.7整版。具名旧入口未证实完整录音消息，**不纳入本版**，并不表明其在所有历史源中绝不存在；如未来要新增录音消息须Owner独立批准。
- **D5｜正式实施时一次授权受控本地LiveKit自托管设施及必要RTC安全组件。** 使用经核来源且固定版本+不可变镜像Digest的官方LiveKit镜像（报告的v1.13.10仅为待兼容核定候选，Digest须实际取得、记录后方可运行），现有锁定Flutter/Android/Laravel依赖；可在本版专用隔离Docker/本地代码内实现可信**信令入房/重连鉴权、SFU移除与关房、有限重试/失效传播**。另建独立v10.0.9 MariaDB、容器/持久volume、媒体区和仅虚构开发账号；使用两个经核归属的受控APP客户端、测试用音视频、最小本地媒体/摄像头权限及限域网卡端口。建议仅为授权信令/内部SFU使用经核定端口7880（内网/loopback）、媒体复用7882/UDP，确需回退时限域7881/TCP；不用整段UDP、任意公网、云生产RTC、LiveKit Cloud、真实个人音视频或付费账号。**新公网/系统防火墙提权、TURN域名/证书、全局依赖升级或新不可逆设备操作不在此授权**，如实际必须则针对具体风险项报Owner。需拒绝绕过授权代理直连SFU的路径；仅删除房间/客户端leave/缩短JWT TTL不等于旧JWT不可重入。目标为撤权后即时阻止新join，受控环境**5秒内停止有效双方媒体**，若设施无法证明则风险子功能不能自称完成。
- **D6｜待恢复用户功能优先、完整联合验收后移但不取消。** 暂定的“v10.0.9全APP＋Web联合验收”调整为本版上述RTC/视频功能恢复；完整联合验收及最终软件包交付只能在选定主要功能确已恢复或Owner具名确认范围排除后开展，并必须发生在半年至一年内测运营窗口**之前**。完整紫微、西占的非fixture准确性oracle及合规引擎/AGPL/商业许可、Buddy/Social具名原版来源或新增真实业务合同、其它旧媒体、地图/系统Push/必要设置、历史获准数据/附件范围继续在单份恢复台账登记为未收口；**不因本次RTC优先被静默删减或自动认定Later**。后续具体功能包和编号另冻结；不凭版本数量预测运营时间。没有批准绕开Kerykeion/Swiss等默认许可门、购买算法商业许可证或构建未授权全新社交/Push平台。

固定安全原则：生产与未知环境fail-closed，RTC必须符合已有Match≠Connection≠Messaging Consent≠Conversation和D1/D2/D3；历史合法私密消息只读不授予RTC。新旧Token/媒体、R1通知隐私、原dirty根、v10.0.6/0.7/0.8验收库和真实历史SQL/VHDX继续保护。只有具名正式冻结的本版开发合同方可改变相关源码、端口或运行状态；Astra独立按固定AC验收。


## 2026-10-15 Owner正式批准：v10.0.8 三项运营规则（D1～D3）

Owner在本会话明确回复“三项按建议批准”，批准Astra提出的v10.0.8版前产品规则。以下是**已批准的业务政策**，不是Codex的可行性建议，也不表示任何源码已实现。规则只在正式冻结v10.0.8计划后随Owner手动派发生效，不能据此擅动真实账号、原历史数据或生产配置。详见[版前实际核查](docs/versions/v10.0.8/FEASIBILITY_RECOMMENDATION.md)。

- **D1｜运营参与资格审核，不是实名认证。** `verify_status`的`pending/rejected`阻止**新的匹配资格与新轮次参与**，`approved`仍须满足题目、账户状态等其它规则才能参与；APP展示真实服务端状态及原因。历史已发布Match、独立建立的Connection与Messaging Consent不因单次审核状态修改而被静默删除或当作自动撤回；当前读发仍须服从独立同意、block/disabled和权限使用点。不依据用户自报的`realname_verified`声称外部身份核验；不擅自采集证件或购买服务。既有账户状态迁移须明示范围和策略，不批量无声审批或拒绝；v10.0.8可仅用独立开发库中的具名虚构账号验证。
- **D2｜分级处罚与具名受控恢复。** `restrict`保留登录、当前合法权限下的历史只读与申诉，但暂停新匹配、公开发布及新的私信发送和接收，不能清掉既存禁用。`banned`必须复用共享`DisableUser`安全事务，撤销token/持久session并拒绝业务。`restore`仅能由有权管理员解除可追溯、明确属于该处理的处罚，不能解除其它独立处罚；已废止凭据不复活，已`REVOKED`的Connection/Messaging Consent或block不恢复。恢复后私密互动须再次满足独立、当前、双方明确的授权；禁止仅因清除`disabled`让旧授予或旧会话静默复活。任何状态转换都须有明确原因、版本和审计，管理Web/API走同一服务。
- **D3｜保留历史问卷事实；新轮次按当前启用题的有效回答判断资格。** 停用题目不删除或改写历史答案、attempt、已发布Match；新的MatchingRun以当前启用题集合和有效回答覆盖/既有最低题数规则计算。历史已完成用户如果现行有效题不足，APP明确提示需补答，补齐后恢复**新轮次**资格；不倒改旧结果。未完成草稿应可按版本恢复/补填，不能无声丢失；题目启停必须预览影响、有效版本/并发保护、确认、审计及安全回退/失效提示。冻结/已发布的旧MatchingRun不被静默改写。

本次批准并不自动扩大到真实身份证明、商业RTC/占星依赖、系统Push/地图、历史私密数据处理、生产发布或新的付费操作。旧R1消息通知隐私修复、BE-12及各角色/同意边界继续生效。


## 2026-10-14 Owner批准：APP恢复＋独立Web管理面板

来源：Owner在本项目会话明确提出“v10.0版本最核心的要求只有两个：复现出EliteSync APP代码（前后端和数据库恢复），以及想办法实现管理面板”，随后批准Astra给出的调整方案，并要求写入文档、同步Codex。

**已批准的方向**：
1. v10.0优先恢复选定原版主要功能的完整APP、实际后端和数据库，不以基础通信或长期synthetic展示替代完整软件。
2. 独立Web管理面板与APP复用同一业务服务/数据库；优先落实已有管理员模块，不强求塞进普通用户APP，不同时另造桌面管理客户端。
3. 原版已实现且列入恢复基线的功能不得因旧Phase 2/Later分类被静默排除。尚未实现的新增设想可后置；恢复范围的真正删减由Owner决定。原版基线版本/文件、备份可用性和具体Web技术选择须据实际材料落实，当前不伪造。
4. 按约5个功能型交付包推进：运行基线和首个Web管理闭环、原APP功能恢复、管理模块完成、跨端联合验收、完整软件及说明材料。估算必要时5～8个迭代，不是固定工期。具体版本尚未冻结或派发。
5. 软件和主要功能完整交付在前，手续与内测准备在后；Owner给出半年至一年内测运营规划窗口。公开运营另行决策，不按十几个开发版本推算发布日，也不把主要功能补建留到内测之后。
6. 减少活动文档和微型审批，版本范围按完整功能及相关模块组织；Codex范围内连续实现，Astra集中独立终验。源码恢复所需具名旧资产读取不是默认禁区，生产数据/原始备份/隐私和不可逆动作仍保护。

**执行依据**：[现行路线图](docs/architecture/ELITESYNC_V10_CURRENT_DELIVERY_PLAN_AND_ROADMAP_V0_1.md)、[工作流](docs/workflow/CURRENT_WORKFLOW.md)、[功能台账](docs/architecture/RESTORATION_CAPABILITY_MATRIX.md)。本次仅方向文档和同步，v10.0.6没有冻结plan/实施授权。

## 保持的事实与原则

v10.0.0～v10.0.5固定验收/失败/集成记录继续成立于各自范围，不能由新方向追认更高验证等级。用户隐私、后端访问控制、Match/Connection/Conversation/Relationship不同阶段及独立同意、AI输出不是事实判定等未被本次改变。为恢复旧功能确有政策或接口语义冲突时集中提出该项选择，不要求重做所有领域设计。

原BE-12拒绝及V57/H1/H2/D0运行代码和任务本轮不动；恢复版未来在具名开发环境实现合法业务与未授权拒绝，不把旧暂停链当必须先完成的治理工程，也不认为路由保护已经解除。生产/真实账号资料处理仍需具体用途与权限。

## 历史而非现行排程

旧“目标不再逐项复现9.x”和演示优先/单页小版本的排程，本次明确替代；旧不可变版本计划不修改。

[本次调整前PRODUCT_DECISIONS完整原件](https://github.com/zcx369658780/EliteSync-v10/blob/db1300bb19182f2de46b4ff5b1f7d9b947907b69/PRODUCT_DECISIONS.md)保留所有早期决定、治理过程和证据。旧[架构重置交接](https://github.com/zcx369658780/EliteSync-v10/blob/db1300bb19182f2de46b4ff5b1f7d9b947907b69/docs/ELITESYNC_V10_ARCHITECTURE_RESET_HANDOFF.md)及[APP目标接受](docs/gpt-project-sources/07_新版本APP功能设计Owner接受记录.md)按其时点解读，冲突的未来交付优先级以本页为准。