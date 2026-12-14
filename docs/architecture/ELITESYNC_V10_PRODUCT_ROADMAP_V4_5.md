# EliteSync v10 产品长期路线图 V4.5
## R1 Owner接受 · R2全 APP 体验收口启动 · Owner真机体验先于投资人展示

日期：2026-12-14（北京时间）
状态：`R1_OWNER_ACCEPTED_WITH_LIMITATIONS / R2_COPY_MATRIX_OWNER_ACCEPTED_WITH_GATES / R2_COPY_IMPLEMENTATION_TASK_ISSUED / UPDATE_ORDERING_BACKLOG_ISSUE_17 / INVESTOR_DEMO_WAITING_FOR_OWNER_REAL_DEVICE_REVIEW`
V4.5取代V4.4对未来阶段的排程，不追溯改写历史验收、Owner决定或限制；继续遵守V2.0 LOCAL-FIRST。

## 1. Owner当前有效决定

1. Owner已接受UI/文案优化R1，保留历史测试失败、QA边界及更新排序异常；见 [R1 Owner接受回执](../product-quality/UI_COPY_REFINEMENT_R1_OWNER_ACCEPTANCE_20261214.md)。
2. 版本更新排序QA异常独立登记为 [GitHub Issue #17](https://github.com/zcx369658780/EliteSync-v10/issues/17)。后续先确认旧EliteSync仓库身份，研究历史实现/契约，再提出修复建议；当前未授权修改更新逻辑、版本服务或生产。
3. Owner接受R1后指示继续，第二轮R2正式派发：[R2任务单](../product-quality/TASK-ELITESYNC-UI-COPY-REFINEMENT-R2-001.md)。
4. 视觉方向：极简清新、几何结构与适量二次元插画；不要求每页放人物。文案自然、简洁、有温度；专业信息放入用户主动打开的详情。
5. 全部UI/文案修改完成并经GPT/Owner验收后，由Owner本人真机正常注册体验并反馈；之后再讨论是否向投资人展示。Codex不得代注册、创建演示账号或制作PPT。
6. 新功能必须有真实用户反馈、明确可复现问题或其他可审查证据。
7. Owner已接受R2的315行文案矩阵（306项+9项新增观察），接受版CSV SHA-256 `df8269ed8fdc90c7aea4ccb4c9bb1685e2422caf406194174acad10db47f04bd`。142项可按门禁实施、96项保留、62项继承R1、5项暂缓、1项排除、9项有条件。实施任务已下达，等待本地Codex ACK；R2整体仍LOCAL_QA_PARTIAL。见 [Owner接受回执](../product-quality/UI_COPY_REFINEMENT_R2_COPY_MATRIX_OWNER_ACCEPTANCE_20261214.md) 与 [实施任务](../product-quality/TASK-ELITESYNC-UI-COPY-REFINEMENT-R2-COPY-IMPLEMENTATION-001.md)。

## 2. 当前项目及发布基线

- 正式Stable仍为10.1.20 / 1012002；10.1.21整版仍 `RELEASE_BLOCKED`。
- R1三项视觉修复、64项文案矩阵及最终11项补充已获GPT顾问接受并由Owner接受（保留限制）。
- R1综合回归93 PASS / 1 FAIL；扩展回归116 PASS / 2 FAIL；Flutter analyze 0 error / 0 warning / 1 info（exit 1）。原始失败和提示保留。
- QA更新排序6 PASS / 6 FAIL；正式分支本地合成矩阵12 PASS。两者都不是生产或正式APK联网验收。Issue #17独立跟踪。
- TLS与生产健康仍为独立未结事项；历史只读快照不是当前状态证明。
- 同事试用尚未达成一致，不启动；外部邀请测试须等同事试用完成并形成结论后再由Owner另行决定。
- 真实出生资料、真实双人完整命盘、公众注册、商业化、OS Push继续关闭；ES-MATCH-V1及玄学公式/权重不变。

## 3. 阶段路线

| 阶段 | 目标 | 状态 |
|---|---|---|
| B1 全APP只读审计 | 页面、截图、文字和字数取证 | PARTIAL：59/108候选界面截图，49个未拍；作为R2分类输入。 |
| B2-R1 核心修复 | 三盘灰块、头像对比度、版本中心深色主题及文案 | `OWNER_ACCEPTED_WITH_LIMITATIONS`，R1收口。 |
| 独立技术待办 | 版本更新排序/旧仓库契约研究 | Issue #17 OPEN / BACKLOG / RESEARCH_FIRST，不阻断R2。 |
| B2-R2 全APP收口 | 正常用户可达页面视觉、主题、组件、文案和长页面 | `LOCAL_QA_PARTIAL`；315行文案矩阵已Owner接受（带门禁），实施任务已下达，等待本地Codex ACK；22项历史视觉低分及399项OCR待核仍开放。 |
| B3 Owner真机体验 | Owner本人正常注册并实测，向GPT反馈 | R2顾问验收及Owner接受后进入。 |
| B4 投资人展示讨论 | 决定是否制作PPT、演示账号和现场演示 | 仅在B3真机体验及反馈后讨论；需Owner另行授权。 |
| C 同事内部试用 | 同事体验并形成结论 | 等待共识，未启动。 |
| D 外部邀请用户验证 | 极小规模邀请制产品价值验证 | 必须在同事内部试用完成并形成结论后，再由Owner单独决定。 |

## 4. R2执行准则

- 按Owner已接受UI-S3冻结合同执行四层背景：基础画布、内容承载面、主题分区、装饰构成。
- 极简清新、留白与阅读优先；几何结构为全局品牌语言，二次元插画适量用于欢迎、空状态、Buddy、Lifestyle、社区和关系场景。
- 统一按钮、卡片、输入、导航、图标、字体、间距、空/错/加载状态和浅深主题；保留既有主题Token。
- 对49个未拍候选逐项分类，完成所有当前正常用户可达页面的实际截图；不越权启用管理员/专家或关闭功能。
- 对306个文案候选逐条分类，复核1,333项OCR待核；6,978项SOURCE_ONLY不算实际展示。用户层自然简洁，专业信息放详情，不机械削减字数。
- 高风险/业务语义文案先由GPT提出、Owner接受后实施。
- 保持ONE_CLEAR_INTENT、双方独立授权、撤权、资格隔离、隐私、匹配算法及后端契约不变。
- R2仅本地源码、合成数据、隔离模拟器和Debug/QA预览；不正式签名、不占VersionCode、不操作生产。
- 版本排序逻辑明确排除R2，见Issue #17。

## 5. 投资人展示与试用门槛

R1 Owner接受 → R2完成并经GPT/Owner接受 → Owner本人真机正常注册体验并反馈 → Owner与GPT讨论是否展示 → Owner另行授权投资人展示专项。此前不创建投资人账号、不制作PPT、不安排演示。

同事试用仍待共识；外部邀请测试不得早于同事试用完成并形成结论。投资人展示不等于用户试用。

## 6. 安全与发布边界

不构建正式Release APK、不正式签名、不占VersionCode；不访问或修改生产、数据库、TLS、版本服务或渠道；不读取真实用户资料、私聊、媒体或真实出生资料；不启动同事试用、外部邀请测试或投资人演示。正式Stable 10.1.20 / 1012002；10.1.21整版RELEASE_BLOCKED。

END OF ROADMAP V4.5
