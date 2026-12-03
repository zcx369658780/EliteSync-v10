# 双人关系理解 R4-P0｜能力盘点与产品方案

2026-12-03 · TASK-ELITESYNC-RELATIONSHIP-UNDERSTANDING-001 · V2.0

`R4_P0_PROPOSAL_READY / ADVISOR_REVIEW_PENDING`

Owner 接受 R3 独立候选 `1011835 / f1aa12203812be39c1a412bf6bd0d2d8dcd108db`，批准 R4-P0 和 MATCH-V1-P0。能力盘点以本机开发源码 `cde820add3ce4bb01b09c02c6e93f0157a40b7be` 为准。 [R3 固定证据](https://github.com/zcx369658780/EliteSync-v10/commit/bb65aa40574ebabb50306726d974ab9ac6da745c)

## 现有能力

| 能力 | 状态 | 证据与缺口 |
| --- | --- | --- |
| 西占个人本命 | REAL_IMPLEMENTED / UNVERIFIED | `NatalCalculationService` 调用 `tools/natal/western.py`，Skyfield 1.55、固定 DE440s 与 ERFA 时间口径。具备行星、四轴、宫位及相位。已登记的自定义恒星黄道与 Lilith 定义沿用原适用范围。 |
| 八字个人本命 | REAL_IMPLEMENTED / UNVERIFIED | `NatalBaziCalculator` 生成四柱及有条件的扩展。同轮 Composer lock 和隔离实际运行均为 lunar-php **1.4.7**，当前计算注册表及部分已存参考仍声明 **1.4.0**。R4-B 先归并版本身份并做独立口径对照。 |
| 紫微个人本命 | REAL_IMPLEMENTED / UNVERIFIED | `tools/natal/ziwei.mjs` 运行 iztro 2.5.8，沿用登记的现代规则及三项亮度修正。个人十二宫、安星与选定运限已有真实计算。亮度全表及传本差异保留各自独立参考边界。 |
| 西占 Synastry / 双盘对照 | REAL_IMPLEMENTED / PARTIAL | `DynamicChartService`、`tools/natal/dynamic.py` 与 `DynamicChartWheel` 具备离线双盘、全跨盘相位、双向互落宫及绘制。现有动态盘是本人私有工具，第二份资料来自手填或本人盘，缺少两账号各自授权、共享投影和撤权链。 |
| 旧 `/api/v1/profile/astro/pair` | PARTIAL / UNVERIFIED | Laravel 包装旧 Python 渲染服务并接收两份手填输入。服务可用性、部署许可和两人授权均无本轮证据，新功能以本地动态计算链为基础。 |
| 中点 Composite | NOT_IMPLEMENTED | 现有 `comparison` 返回两张本命盘。`dynamic-profile-registry.json` 将中点 Composite 标为未实现，旧 `composite_like` 分类只归档解释模块。 |
| 八字／紫微双人分析 | PARTIAL | `AstroCompatibilityService` 有旧规则和兼容打分，例如八字特征与紫微主星交集。缺少具名双人规则、独立验证和当前授权报告。沿用个人计算组件，旧分数仅用于盘点。 |
| 旧高级样例／可视化 | DEMO 与 REAL_IMPLEMENTED 并存 | 样例与高级演示遗留属于 fixture，路由测试覆盖演示入口排除。实际个人页有西占 SVG/CustomPainter、八字四柱与运限、紫微十二宫。真实动态双盘已用服务端返回的经度绘制，可复用渲染组件和中文语义。 |
| 出生资料与权限 | REAL_IMPLEMENTED / PARTIAL | `UserNatalProfile`、`NatalInputContext`、`NatalProfileView` 管理本人私有盘。记录公历当地日期、已知时间精度、IANA 时区、DST fold、成对 WGS84 坐标来源、独立确认的传统算法性别、输入与结果 revision、计算签名；未知时间保留未知。本人盘用于本人动态计算已有专项授权。R4 的双边用途与共享受众仍待开发。 |

本轮在 `--network none` 容器内用两个合成出生上下文直调计算组件。个人西占返回 10 点、八字返回四柱、紫微返回 12 宫，已有 Synastry 返回 45 项跨盘相位及两向互落宫。另有 2 项独立算术对照通过，覆盖跨盘容许度与有向宫位区间。数值证据限这批组件与样本，结果仍标 `UNVERIFIED`。双账号 API、App 实际显示与 Android 最近任务预览本轮均未运行。

## 阶段路线

视觉主线是「联系 → 双人关系理解 → 两人分别授权 → 互动图 → 依据与交流话题」。所有图形和叙述从版本化的计算事实派生，统一使用双边已确认对象标签、方法与精度说明。传统解读作为可自行判断的相处话题。

| 阶段 | 输入、规则及复用 | 独立校验与体验 |
| --- | --- | --- |
| R4-A 西占双人比较盘 | 双方本人版本化出生日期、已知时间和 IANA 时区。涉及四轴及落宫再使用足够精度的坐标。首版锁定一个黄道、宫制、主要相位及 orb 版本。复用 `v1011-dynamic-offline-1` 的跨盘相位与双向落宫，记录各自本命版本、黄道定义、DE440s、规则版本。首个范围以具备足够精度的合成样本为主。缺时或边界不确定时按已验证覆盖过滤字段，基础档仍无把握时提示资料不足。 | JPL Horizons 对同一观测定义及时间标尺的可比行星位置作抽样核对，独立参考实现核对圆周距离、orb、双方视角互换和有向落宫。补测 DST/极区、临界宫尖及分钟误差。用双方双色环、相位连线／矩阵和可点选证据卡，默认分享去精度投影。中点 Composite 若获独立任务，须登记最短弧中点、对跖模糊与角轴处理，并单独验算。 |
| R4-B 八字双人分析 | 经授权的双方公历时间上下文和时区。涉及真太阳时再需足够精度的经纬度。若只获准无时柱摘要，仅保留经边界验证稳定的柱。固定节令 TT、日界和时标；先解决 1.4.0／1.4.7 身份差异。对可追溯传统规则独立命名版本，首版限双方结构、天干地支关系及规则触发来源。运限和算法性别仅用于已确认的新范围。 | 使用香港天文台历表核对可比民用日期，独立节气根及纯算术核对节令、跨日和六合／冲等已批准规则。旧数值归一化结果只作历史参考。App 用并列四柱卡、可选层交互关系线和逐项依据。首版不输出总分、定吉凶或婚期。 |
| R4-C 紫微双人分析 | 双方已确认的当地出生上下文，按当前个人规则绑定农历年月日、有效时辰、年界、闰月早晚子与算法性别版本。复用 iztro 2.5.8 十二宫及有向飞化资料，先收敛到一个现代流派版本和有限的互动主题。宫位或时辰不确定时收起受影响部分。 | 使用《紫微斗数全书》选定刻本、现有独立安星／农历 oracle 和独立手算样例核对基本宫位、主星、四化方向、互换与闰月边界。库同源输出只作回归。App 用双十二宫联动、明确图例和主题宫位说明。各派不同之处放方法页，保持出典。 |
| R4-D 综合双人报告 | 仅聚合当前双方仍获授权且规则、资料版本有效的模块。保持各体系证据独立，以主题组织结果和讨论建议。保存报告模型版和引用路径，撤回使对应模块及联合主题重新投影。 | 核对每条主题可回溯到实际计算，模块矛盾并列呈现。用可跳转的主题关系图、各体系切换和证据展开，提供缺失模块状态及管理授权入口。体验评审检查用户能分辨传统解读、计算几何和已知资料。 |

### 组件与许可

- 沿用 Skyfield（MIT）和已锁定 ERFA 等依赖。DE440s 有独立 NAIF 数据规则，Lowell Chiron 数据沿用现有具名署名与范围。独立天体位置参考仅使用合成输入和相同坐标定义。 [Skyfield](https://github.com/skyfielders/python-skyfield/blob/master/LICENSE) · [NAIF](https://naif.jpl.nasa.gov/naif/rules.html) · [Horizons](https://ssd.jpl.nasa.gov/horizons/)
- 复用 lunar-php（MIT）和 iztro（MIT）。lunar-php 支持干支历法及八字，iztro 支持紫微排盘。库里的通用排盘能力与具体双人传统规则分别验证。 [lunar-php 1.4.7](https://github.com/6tail/lunar-php/tree/1.4.7) · [iztro](https://github.com/SylarLong/iztro) · [香港天文台历表](https://www.hko.gov.hk/tc/gts/time/conversion.htm)
- Swiss Ephemeris 有 AGPL／专业许可双轨。Kerykeion 有真实占星工具，现行项目为 AGPL-3.0，部分后端另受 Swiss 条款约束。沿用项目现有许可门，复用项目内真实几何与 Flutter 绘制。现有 `flutter_svg`（MIT）可继续渲染已批准的本地向量投影，依赖通知沿用。 [Swiss 说明](https://www.astro.com/swisseph/swephprg.pdf) · [Kerykeion 条款](https://kerykeion.net/python-library/docs/v6/swisseph_configuration) · [flutter_svg 许可证](https://pub.dev/packages/flutter_svg/license)

## 隐私与撤权

| 用途 | 授权与默认交付 |
| --- | --- |
| 服务端用本人出生资料计算 | 双方各自确认限定体系、用途、有效联系和各自资料版本。服务端内读取本人已保存资料，计算只消费必需值，位置名称和身份字段不进入计算器。缺少版本、权限或出生精度时停止相应计算。 |
| 向对方展示衍生图及传统报告 | 双方独立确认共享范围。默认给经批准的去精度投影，完整个人盘仍通过原本人入口单独查看。共享高精度衍生盘须额外评估并经明确选择。 |
| 展示原始日期、精确时间或地点 | 仅能作为另行明确、有字段范围的共享决定。R4-A 最小任务不提供该能力。 |
| 用于候选推荐 | 与双人报告完全独立。V1 默认玄学权重为零，后续研究以单独明确授权和 Owner 接受为前置。 |

**反推风险。** 结合星历，精确多行星位置能大幅缩小出生日期范围，把上升、天顶或宫尖叠加进去还会约束当地恒星时和地点。已知自己的盘时，过细的跨盘相位偏差也能提供额外线索。八字干支和紫微完整星位同样受离散历法约束，与年龄或已知地点组合后会缩小候选生日与时辰。移除原文字段仍有残余风险。首版共享图以经批准的星座区段、有限相位类别及主题节点为主，服务端先过滤。响应、可访问树、SVG 几何／元数据和跨模块组合均纳入同一审查。拟用合成样本量出在已知年龄、时区、对方本命等辅助信息下，投影前后的候选范围和唯一性，并测试多次读取及模块组合。真实资料启用前先由 Owner 确定可接受的披露粒度。

**权限与计算分离。** 每次读结果重新核对账号、当前有效联系、拉黑、用途、受众、双侧资料版本和授权版本。重连／解封用新联系代际。计算作业携带版本世代，计算完发布前再核对，迟到或撤权结果作废。计算投影如确需短存，使用受众与版本隔离的服务端临时缓存、最短 TTL 和撤权主动失效，缓存命中仍校验；首个切片优先不持久化共享报告。轻量权限读回只返回权限状态和不透明版本水位，不重新排盘；已有实时通道可另审只传失效信号。客户端仅前台可见期间复核，短租约以发起时间为锚，后台、换号、超时和失权即清空并丢弃旧回执。R3 的 3 秒轮询与 4 秒旧投影窗口是隔离 QA 记录，R4 先通过测量确定撤权目标和负载上限。日志、错误上报、通知、磁盘缓存、深链及 WebView 不承载原始输入或报告正文。发布前验证两端同时撤回、任务在途撤回、缓存失效和切账号。

**Android 最近任务。** 当前 Host minSdk 26 / targetSdk 35，R3 有 Flutter 后台隐藏，相关原生快照保护仍 `UNVERIFIED`。建议敏感页在首帧前完成 Host 保护与确认。API 33+ 用 `setRecentsScreenshotEnabled(false)` 阻止最近任务截图。26–32 评估带 `FLAG_SECURE` 的独立敏感 Activity 或经过验证的遮罩路径，并在范围内评估截图／录屏策略。覆盖退出、遮挡、快速切换、冷启动旧任务、系统多窗口及支持域代表设备，检查后台快照及已经生成的旧任务缩略图。测试时同时核对无障碍语义与普通页面行为。该项、反推评估和撤权时延是启用真实出生资料前的门槛。 [Android Activity API](https://developer.android.com/reference/android/app/Activity#setRecentsScreenshotEnabled(boolean)) · [Android 敏感界面保护](https://developer.android.com/security/fraud-prevention/activities)

## 下一最小任务

建议 Owner 单独授权 **R4-A 隔离双人比较盘**。以两位合成账号、一个计算口径和经评审的共享投影完成授权、双环图、相位矩阵／依据卡、双端撤权和 Android 最近任务验证。先锁定精度与隐私验收，再决定是否扩大图形粒度或推进 R4-B。与之并行的算法任务继续使用合成资料。 [MATCH-V1-P0](MATCH_V1_P0_REPORT.md)
