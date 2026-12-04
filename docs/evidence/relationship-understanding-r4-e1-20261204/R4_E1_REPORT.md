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
