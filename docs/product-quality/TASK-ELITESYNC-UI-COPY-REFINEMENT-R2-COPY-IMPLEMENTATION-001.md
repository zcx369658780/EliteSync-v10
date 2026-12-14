# TASK-ELITESYNC-UI-COPY-REFINEMENT-R2-COPY-IMPLEMENTATION-001
## R2 文案矩阵实施 · Owner 已接受（保留逐项前置门禁）

派发日期：2026-12-14（北京时间）
状态：`OWNER_AUTHORIZED / TASK_ISSUED / LOCAL_CODEX_ACK_PENDING / QA_ONLY`

Owner 决定：[R2 文案矩阵 Owner 接受回执](UI_COPY_REFINEMENT_R2_COPY_MATRIX_OWNER_ACCEPTANCE_20261214.md)
R2 总任务：[TASK-ELITESYNC-UI-COPY-REFINEMENT-R2-001](TASK-ELITESYNC-UI-COPY-REFINEMENT-R2-001.md)
R2 第一阶段报告：[UI_COPY_REFINEMENT_R2_STAGE_20261214](UI_COPY_REFINEMENT_R2_STAGE_20261214.md)
当前工作流：[CURRENT_WORKFLOW](../workflow/CURRENT_WORKFLOW.md)
长期路线：[ELITESYNC_V10_PRODUCT_ROADMAP_V4_5](../architecture/ELITESYNC_V10_PRODUCT_ROADMAP_V4_5.md)

## 0. Owner 接受的唯一矩阵

文件名：`EliteSync_R2_Copy_Matrix_OWNER_ACCEPTED_20261214.csv`

SHA-256：`df8269ed8fdc90c7aea4ccb4c9bb1685e2422caf406194174acad10db47f04bd`

315 行 = 原始306项 + 9项新增观察。Owner 将通过本地交接提供该 CSV。预期接收路径：
`D:\\EliteSync\\development\\ui-copy-r2-20261214\\owner-accepted\\EliteSync_R2_Copy_Matrix_OWNER_ACCEPTED_20261214.csv`

Codex 必须先核对文件存在、行数和 SHA-256。若文件缺失或摘要不匹配，停止所有文案源码修改并请求 Owner 重新提供；不得使用早期顾问草稿、未接受的重复 CSV 或自行重建矩阵替代。

## 1. 当前 QA 身份（必须 fresh 核验）

阶段报告记录：
- 本地 R2 源码候选：`c437c00f9661539de18e5db09e3b3e559236dcfa`
- QA package：`com.elitesync.ux121qa`
- versionName：`10.1.21-ux-qa`
- versionCode：`1012105`
- 最新 Android Debug APK SHA-256：`60764e7e182de31bd88e9a9f88c24bdc52086674fa412c7f0bb6413280515c26`

以上为阶段报告中的记录，不替代本次 fresh 核验。实施前重新核对本机正式工程根、remote、分支、HEAD、origin/main、工作区、暂存区、全部 worktree、QA 安装包和 APK 身份。

## 2. 原工程与工作树保护

- 保留所有未提交、暂存、未跟踪成果和全部 worktree；历史记录中的256项未提交成果、暂存区及65个worktree登记只作为保护提示，必须重新核验。
- 不执行 clean、stash、reset、checkout、rebase、prune、覆盖、删除或重置任何既有成果。
- 在可证明隔离的 R2 工作副本中实施；先查共享文案资源和引用范围，防止同一 key 在不同业务语境中含义不同。
- 若无法证明隔离，或最新 QA 实屏与矩阵记录无法对应，停止相关行并报告。

## 3. 实施范围与行级决策

| Owner决定 | 数量 | Codex动作 |
|---|---:|---|
| `ACCEPTED_IMPLEMENT` | 142 | 按矩阵中的普通层/详情层建议实施；先核对最新 QA 实屏和上下文 |
| `ACCEPTED_KEEP_ORIGINAL` | 96 | 保持原文，不改 |
| `ACCEPTED_INHERITED_R1` | 62 | 沿用 R1 已接受结果，不重开 |
| `ACCEPTED_DEFER_NOT_VERIFIED` | 5 | 不改写，先补证据 |
| `ACCEPTED_EXCLUDE_NO_ROLE_ESCALATION` | 1 | 不作为普通用户文案目标，不提升角色 |
| `ACCEPTED_WITH_PRECONDITION_GATES` | 9 | 仅在对应前置条件已被事实核实后实施 |

### 3.1 当前不得修改的五项

`R2-C031`、`R2-C180`、`R2-C189`、`R2-C212`、`R2-C248`。

需先分别核对视频能力当前开关/图片限制、资料或审核状态对象、客户端与服务端校验规则、当前授权/功能状态、普通账号活动入口与限制。不得根据旧截图猜测。

### 3.2 排除项

`R2-C270` 不属于当前普通用户文案修改目标。不得提升管理员/专家权限、伪造账号角色或为截图开放关闭能力。

### 3.3 九项新增观察门禁

- ADD-01 / ADD-02：核实当前问卷题目加载和真实提交回执。不得由页面直载、0/0 或客户端状态伪造“成功/完成”。只有实际无可用题目时才可采用矩阵建议的无题目状态；若真实状态是网络错误或加载失败，应显示相应错误状态。
- ADD-03：普通层移除 ACTIVE、服务器事务等工程术语。**不得**实施“每人最多一段有效正式关系”这一规则；该规则尚未获 Owner 独立确认。
- ADD-04 / ADD-05 / ADD-06：先核实真实身份供应商、服务启用状态、用途/受众、隐私告知、保存期限和审核时效。不得启用供应商、收集真实姓名/身份证件或作出“提升匹配质量”等承诺。没有独立授权时，只能如实表达已核实的未开放状态。
- ADD-07 / ADD-08 / ADD-09：区分当前状态与用户操作；核实双方真实许可状态。联系、好友、聊天许可、Conversation 和正式关系继续独立；单方同意不得开启聊天。
- `R2-C263`：矩阵文案仅可用于已核实的隔离合成演练。真实用户注销、共享会话、审计及备份保留政策尚未确定，不得将其写成正式真实用户注销政策。

## 4. 关键语义与独立事项

- R2-C105/C107/C109：每个主题、字段、用途分别授权，不扩大为全部资料授权。
- R2-C110/C150/C217：好友、联系与聊天许可保持独立；双方许可成立前不得开放消息。
- R2-C113/C117/C162/C227：拉黑、举报、撤权、离线缓存与退出的实际影响准确表达；不得暗示解除拉黑自动恢复许可。
- R2-C149：远端推送仍未启用/验证；不配置 FCM/APNs，不承诺后台或锁屏送达。
- R2-C193/C194/C195：计算完成不等于准确性已独立核验。
- R2-C198/C199：运营资格审核不等于第三方实名认证或实人核验。
- R2-C210：正式关系须双方完成有效核验并逐次确认；不得把运营审核、合成凭据说成实人身份认证。
- R2-C222：关系成立不自动开放所有资料，具体字段仍需按用途授权。
- R2-C232/C237：只调整用户文字；版本检查/排序、渠道、下载和服务端契约均不在本任务范围，继续独立跟踪 [Issue #17](https://github.com/zcx369658780/EliteSync-v10/issues/17)。
- R2-C186：日期格式说明不得使用任何真实用户出生日期作为示例。

## 5. 实施顺序

1. ACK；fresh 核验本地身份、worktree、QA 包及 Owner CSV SHA。
2. 对142个可实施项逐行核对：最新 QA 实屏、页面/控件、完整上下文、实际用户可达性、共享引用、变量/占位符、状态语义。历史截图或 SOURCE_ONLY 不足以证明当前实显。
3. 先实施低风险、纯表达且上下文明确的普通层文案；再实施摘要+详情层级。业务状态或变量含义不明的行先停下。
4. 逐模块复拍受影响页面的浅/深主题、必要长页和字号缩放；不要为未修改页面重复全量取证。
5. 完成定向测试、必要 Flutter 测试、静态分析和 QA Debug 预览；不修复无关历史断言，不重写旧失败。
6. 交付实际差异与证据，停在 GPT 顾问复核；不得自行宣布 R2 整体完成。

## 6. 交付

必须生成：
- `r2_copy_implementation_diff.csv`：仅记录实际实施项，含 ID、原文、最终普通层/详情层、页面/控件、共享引用核验、截图引用、实施状态。
- `r2_copy_gate_register.csv`：9项新增观察及5项 NOT_VERIFIED 的逐项核验结果、未满足条件和结论。
- `r2_copy_regression_report.md`：测试、静态分析、原有失败、SKIPPED、未运行和已知限制。
- 受影响页面的实际 Android 截图及 manifest；记录 QA package/versionCode/source commit/device/resolution/theme/state。
- 修改文件列表、源码提交、QA APK SHA-256、各交付文件 SHA-256。
- 简明去敏 GitHub 阶段报告；完整原始截图留在本地。

**文件精简约束：**
- 不再向 GitHub 或 ChatGPT Project 上传完整 164 MB 审阅 ZIP、692张全量截图或重复 ZIP。
- 完整审阅包和原始截图在本地保留一个权威副本；顾问复核使用必要的少量选定截图、CSV/Markdown 结果和 SHA-256 manifest。
- 不因本任务清理原工程文件、旧 ZIP、worktree、历史证据或未提交成果。任何删除候选另列清单，不在本任务中执行。

## 7. 权限边界

仅允许本地隔离源码、合成数据、Flutter测试/静态分析、隔离模拟器及 Debug/QA 预览。

不允许正式 Release 构建/签名/占用 VersionCode；生产访问/修改；数据库迁移；TLS、版本服务或渠道修改；真实用户资料、真实出生资料、私聊或真实身份资料；启用外部供应商、OS Push、商业化、公众注册、管理员/专家权限、未授权 RTC；同事/外部试用、Owner 真机注册、投资人展示。

正式 Stable 仍为10.1.20 / 1012002；10.1.21整版 `RELEASE_BLOCKED`。

## 8. 完成状态与停点

完成后建议状态：
`R2_COPY_IMPLEMENTATION_READY_FOR_ADVISOR_REVIEW`

只有142项实际适用内容按 Owner 接受矩阵实施、所有门禁项如实记录、无新增 P0/P1、截图和差异可核验，才可提交顾问复核。5项 NOT_VERIFIED、9项新增观察未满足门禁、22项历史低分视觉维度及399项 OCR NOT_VERIFIED 不得通过删项或缩小分母隐藏。

交付后停止，等待 GPT 顾问复核及 Owner 后续决定。此任务不代表 R2 整体接受、正式发布资格或生产授权。

END OF TASK
