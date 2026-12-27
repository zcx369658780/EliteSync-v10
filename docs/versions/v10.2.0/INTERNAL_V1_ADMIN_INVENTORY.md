# 后台运营能力盘点｜T-D8 与 T-D9

2026-12-27 · 顾问基于 [main 快照 261906283](https://github.com/zcx369658780/EliteSync-v10/tree/26190628351330e4175562385fa767af2a464153) 的静态盘点与历史回执复核。[规划决定](INTERNAL_V1_TRIAL_DECISIONS.md) · [逐项核验单](INTERNAL_V1_ADMIN_AUDIT_TASK.md)

**当前判断**　已具备多项运营入口，最需要查明的是能否用一个普通授权管理员会话完成闭环，以及无人在线时自然周能否继续。尚未在本轮登录后台。下面的“可见”表示有仓库依据，运行结果留给本地实操报告。未找到统一入口时仍要检查分散入口及已有工具。

## 可追溯的现有能力

入口索引见 [Web 路由](../../../services/backend-laravel/routes/web.php)、[管理员导航](../../../services/backend-laravel/resources/views/admin/layout.blade.php)、[API 路由](../../../services/backend-laravel/routes/api.php)及 [Web 控制器](../../../services/backend-laravel/app/Http/Controllers/Web)。按运营场景拆分，和导航数量无须一一对应。

| 核验编号 | 已有依据或历史表现 | 仍需确认 |
|---|---|---|
| A01 | 管理员登录、角色与启用状态、退出 | 授权账号能否正常进入、退出失效，普通账号限制和实际可见菜单 |
| A02 | 用户列表、详情、审核、原因、停用与处置，见 [运营控制器](../../../services/backend-laravel/app/Http/Controllers/Web/AdminOperationsController.php) | 通过与拒绝后的本人反馈，限制、恢复及会话效果，是否每人都需人工处理 |
| A03 | 展示资料及单张照片审核队列、通过与退回 | 审核后仍需用户主动发布，照片权限不随审核扩大 |
| A04 | 举报列表、调查、驳回、内容处置、处罚和审计 | 不同入口覆盖范围，谁能看结果，错误处理能否纠正 |
| A05 | 安全案件、证据、决定、复查与申诉路径 | 普通用户能否提交、收到回执、看到解除结果，历史局部成功范围 |
| A06 | [反馈服务](../../../services/backend-laravel/app/Services/SupportFeedbackService.php)及管理页，分类、OPEN / IN_REVIEW / RESOLVED / CLOSED、公开回复、内部备注及历史 | 用户端状态能否对应，内部备注是否隔离，新待办怎样被发现 |
| A07 | [匹配管理页](../../../services/backend-laravel/resources/views/admin/matching.blade.php)、[控制器](../../../services/backend-laravel/app/Http/Controllers/Web/AdminMatchingWebController.php)、[执行作业](../../../services/backend-laravel/app/Jobs/ExecuteMatchingRun.php) | 准备、请求执行、队列完成、揭晓、重试、关闭、历史错误分别落在哪里，补偿是否仅有接口 |
| A08 | [命令和调度](../../../services/backend-laravel/routes/console.php)注册每分钟账户关闭处理及用户自动化 tick。[授权服务](../../../services/backend-laravel/app/Services/AutomationAuthorizationService.php)与[自动化服务](../../../services/backend-laravel/app/Services/AutomationService.php)涉及旧 weekly_slow_dating_participation | 检查真正触发源、调度存活、补位、跨周及旧 opt-in 与 C8 主动报名的关系。未认定冲突，也未证明全周自动运行 |
| A09 | 历史 [C5](../b44-c5/CODEX_REPORT.md) 受邀注册与缺失、无效、复用、撤销、过期码，另有账户关闭处理 | 发码和回收是否需工程介入，已使用码与已登录账号分开验证，整批停用及应急停止能力待查 |
| A10 | 搭子社区撤下发现内容、隐藏被举报评论，平台活动管理和安全入口 | [B3](B3_CODEX_REPORT.md) 活动治理曾有 404，区分环境开关、权限、缺少样本与入口失效 |
| A11 | 题库预览、应用和版本管理入口 | 只核对可见信息、质量提示、确认及风险边界，禁止应用或发布 |
| A12 | 审计、账号安全页面 | 可否按动作追溯操作者、结果与恢复，列表是否过度展示资料 |
| A13 | [健康接口](../../../services/backend-laravel/app/Http/Controllers/Api/V2/AppHealthController.php)、[版本接口](../../../services/backend-laravel/app/Http/Controllers/Api/V1/AppVersionController.php)、旧 metrics:daily 曝光、确认、消息等统计 | 静态响应、配置读取和端到端业务分别核查。队列积压、存储、证书、备份、恢复、告警和统一待办可见性待证 |
| A14 | [B2 定向复验](B2_TARGETED_RECHECK.md)与后续双端旅程有实时消息和重开补收证据 | APP 前台、重开、系统推送和运营告警分列。评估 Owner 在不看私人数据时能否完成巡检 |
| A15 | 旧远程窗口曾演练停止与清理 | 本轮仅本地演练正常收尾和异常暂停，查明谁能执行、耗时与遗留项 |

## 证据边界

- [1020029](INTERNAL_V1_POLISH_R5_1020029_RECHECK.md) 曾出现 execution_failed 及重试。保留未知原因。[1020036 工程回执](INTERNAL_V1_POLISH_R5_1020036_FINAL_RECHECK.md)和[顾问终审](INTERNAL_V1_POLISH_1020036_REVIEW.md)支持受控双模拟器旅程、报名及部分治理反馈。不可外推完整管理员工作日或连续七日可用性。
- [C6](../b44-c6/CODEX_REPORT.md) 是旧版 1012113 真机加模拟器的短时远程证据，无法覆盖本次不同网络连续一周。[历史 TLS 记录](../../operations/TLS_HEALTH_20261213.md)中的日期仅供追溯。当前云停机，本次不探测远端，不判断现网证书有效性。
- 常规运行业务依赖服务端。未来需验证调度、任务执行、消息、存储、数据库和告警相互衔接。管理员点击成功、任务已入队、后台处理完成、用户实际看见结果须分别取证。

## T-D8｜一个人如何运营

| 情况 | 系统目标 | 本地 Codex 可承担 | Owner 必须处理 |
|---|---|---|---|
| 试用前 | 限定访问、过期与回收 | 合成场景、实机预验、风险清单、核价材料 | 名单、预算、权限、时间窗、批准及邀请 |
| 正常日 | 自动处理报名窗口、资格、撤权、待办和超时 | 经授权汇总去敏异常、核对运行结果 | 查看需判断的例外，处理争议、必要人工审核与对外沟通 |
| 揭晓与补位 | 依自然日历执行并给出明确结果 | 诊断失败、检查重复和漏发，受权范围内恢复 | 决定延期、暂停或改变规则，禁止指定配对 |
| 投诉或泄露 | 限制继续访问、保存最少事件证据 | 隔离复现、技术止损建议、复验 | 对人裁决、通知相关方、决定恢复或终止 |
| 结束 | 批次到期、会话失效、受控清理 | 核对残留、汇总问题与回收凭证 | 确认停机与保留范围，决定下一轮 |

日常摘要建议只显示运行时间、下一节点、是否异常、需本人处理的事项和最晚处理时间。两人池不列出谁报名、拒绝或授权。若日常需要守着电脑逐批手动执行，必须明确列为运营缺口。

## T-D9｜待复核的优先级

- **P0 试用前须有可靠办法**　受邀访问与退出、管理员可用、自然周执行及失败发现与安全恢复、服务和证书有效性、数据隔离与回收、应急停止、必要申诉渠道、拟发候选实机和获批远程预验。可复用成熟工具或已有流程，逐项说明覆盖和代价。
- **P1 降低人工负担**　最小概览、集中待办、反馈分类、处理记录与去敏日报。分散入口够用时先估算手工成本。
- **P2 后置**　复杂报表、增长分析、AI 客服、订阅及大规模运营平台。

分级是核验后供 Owner 取舍的依据，不构成建设清单或值守授权。
