# B4.2 双人互动工程自验

2026-12-16 北京时间 · **PASS_WITH_LIMITATION** · 待 GPT 顾问体验复核和 Owner 最终验收

A、B 在两台模拟器上分别报名、回应、建立联系、同意聊天、收发文字、授权生活方式比较并实看结果。A 随后撤回生活方式和聊天许可。**终态保留一条联系和四条历史消息，双方已不能在线读写，比较报告已收起。** C 无报名、无候选、无联系。没有建立好友或正式关系，没有正式池资格。服务和模拟器已停。

[执行单](../TASK-ELITESYNC-B4-2-TWO-PERSON-INTERACTION-001.md) · [26 项验收矩阵](matrix.csv) · [37 张实屏索引](screens.csv) · [25 条回读](readback.csv) · [校验清单](SHA256SUMS)

## 双端走查

按行从左到右复核。实屏仅使用合成资料，黑块遮蔽对象代号。模拟器显示 UTC，系统时钟可能稍有偏差，时点以主机和服务为准。

| 环节 | A 端或操作前 | B 端或操作后 | 服务事实 |
|---|---|---|---|
| 报名 | [A 已报](android/A-enroll.png) | [B 仍未报](android/B-alone.png) → [独立报名](android/B-enroll.png) | 原版次重放 409。[C 无资格](android/B-Cdenied.png)，开轮时服务两次 403 |
| 揭晓 | [A 结果](android/A-result.png) | [B 结果](android/B-result.png) | 既有 questionnaire_bilateral_v1017 双向偏好与问卷排序，2 名候选产生 1 对，样本不能说明匹配质量 |
| 意向 | [回执丢失后查回](android/A-unknown.png) | [B 未回应](android/B-one.png) → [只建立联系](android/B-contact.png) | 提案依次为 PENDING、ACCEPTED_BY_ONE、MUTUALLY_ACCEPTED。独立事务拒绝对照未生成联系 |
| 许可 | [A 等待](android/A-request.png) | [B 可拒绝](android/B-request.png) → [B 接受](android/B-accepted.png) | A 选择认识并聊天，B 先选仅联系。ONE_CLEAR_INTENT 自动建立一次联系并留下待处理请求。此时 A 发送 404。B 单独接受才开放读写 |
| 文字 | [A 四条](android/A-four.png) | [B 四条](android/B-four.png) | [空历史](android/B-empty.png) → [对端自动收到](android/B-auto.png) → [断线后重进](android/A-history.png)。前台约 3 秒轮询，无需手动刷新，未验证推送或即时送达 |
| 分享 | [未授权](android/A-sharing.png) → [A 单方](android/A-granted.png) | [首页待办](android/B-inbox.png) → [B 收到邀请](android/B-invite.png) → [B 同意](android/B-both.png) | 邀请不能代替同意。仅生活方式双向开放。人格无确认结果，兴趣缺已审标签，命盘未开放。[站内提醒](android/B-alerts.png)，外部投递为零 |
| 收回比较 | [B 停留在五项结果](android/B-prerevoke.png) | [B 原页自动收起](android/B-check1.png) | 21:51:46 撤权，21:51:47.710 已看不到内容。旧票据重查只得空章节。时间为观测上界，未测精确延迟 |
| 再验证 | [A 已撤回](android/A-fixed.png) | [B 离线](android/B-offline.png) → [切 C 再重登 B](android/B-relogged.png) | B 仍单方同意，返回栈、旧入口、断网恢复、冷启及重登均未恢复报告。其后双方仍能聊天 |
| 收回聊天 | [A 撤销](android/A-stop.png) | [B 原页](android/B-stop.png) → [B 重进](android/B-stopped.png) | 22:03:08 撤销，22:03:12.397 B 已无内容和输入框。双方历史与新发送均被拒，未删消息 |
| 完全停启 | [A 复启](android/A-post.png) | [B 复启](android/B-post.png) | 两个会话复核均 200，终态与复启记录除时间、步骤名外完全一致 |

## 工程改动与限制

- [B4.1 原始证据](../b41-20261216/README.md)保留。恢复时三人会话清单和分享邀请各为 404。原会话要求获准环境及至少一项可读对话，原分享入口限已启用的专用 QA 环境。沿用 Laravel、SQLite、既有签名审核账本和 Flutter，不引入依赖或新许可证。演示开关还须通过实例、账号、签名、审核和有效期校验，仅开放普通分项，不启用真实身份或命盘。正常资格、自动化及正式关系不依赖新增的慢约专用准入。
- 适配后 A/B 分享邀请先为 200 空，A 授权后 B 为 200 一项，处理后为空。会话无可读项时仍为 404，有权时清单各 200 一项，撤权后再次 404。C 的会话详情、消息读写、分享和关系探索均拒绝。404 不足以推断资源不存在。回读中 counts 是库存数，顶层拒绝码见对应对照，text 为发送方、接收方、已读位，未收录正文。
- 原包隐藏报名按钮，改为仅服务认定本轮开放且个人条件满足才显示。受控开轮初始缺公布时间，报名之前通过本地轮次管理补定并记审计；实际揭晓晚于计划，页面显示已逾时。候选展示资料不可见，未额外开放资料。A 回应成功后截断一次回执，客户端自动查回，未重复执行。核心选择均为 App 操作，服务用于只读核实及拒绝、旧版次等对照。
- 首轮 A 撤回后误把 B 仍保留的选择提示成邀请。修订包沿用“你已撤回授权”，补显示对象代号，隐藏未开放命盘控件。修订后复验两端状态、旧权限、登录切换、继续收发、撤销聊天与完整重启。未重置轮次、重跑报名或重新授权。首轮服务在本地适配过程中运行，没有单独固定中间提交。最终版本进一步把慢约准入与通用资格分开，经绑定负例及终态复核。**没有在最终构建上重新跑一遍完整正向链**，所以保留限制，未发现未解的越权或环境串用。
- Flutter 最终定向 149 通过、2 跳过。首次聊天列表用例错误地等被覆盖页面发起轮询，改为可见时发出、覆盖后超时，保留缓存及权限断言，另加撤权优先于单方授权的回归用例。分析有两条既有 info。PHP 65 项、951 断言，63 通过，ProfileReadinessTruthApiTest 第 37 行版本、第 76 行缺身份和匹配资料两项同基线失败。保留遥测事件名 422、非空头像切换未测、TalkBack 语音未知和 Issue #17。

## 身份与恢复

派发 `20fe1a31ec86f285a02181f28da7d9e5c90a5d6a`。本地隔离分支 `codex/b42-two-person-20261216`，服务从 `62fa9d86` 至 `ae32c9ac564f0ad0d5a6427ded7e38cc62349baa`。两台 API 36，1080×2400、420 dpi、字号 1.0。沿用 `com.elitesync.b41demo` / 10.1.21-ux-qa / 1012105，离线 AAR 与 Debug 原位安装。证书 SHA-256 `6ecba66ca4d662428b2b3a04efca9a92237355ad72a61f47198e8a16c88db75a`。

| 索引包序号 | 客户端 | APK SHA-256 |
|---|---|---|
| 0 恢复 | ff2a88b6 | 265207bacc081b0f67b87f2685bff4e565969af231452fc1acbd2ebde5fe1568 |
| 1 正向链及比较撤权 | cb555a2fcf6940bb742bc5f65af3f8e6ea7e22ec | 72010bb59e638bbaf25877069aaf9e4039888ba95858904f62fdbe6cc6c001ac |
| 2 修订及最终复验 | 1c14f7960a5dc44272253e832dd82c4e0a1290d9 | 77f9e19e4d3b6a4a9d620b3b30d0355691f7c39a84aacde5781b0cfb5b9d4765 |

原库完整性检查通过。轮次 revealed，A/B 报名 ACTIVE，联系 CN_ACTIVE，聊天两项 MC_REVOKED。C 拒绝且撤证。A/B 原凭据最早于北京时间 2026-12-17 20:42:20 到期，本轮未复签。后续获准复验时在原隔离目录使用 `./demo42.ps1 start 新标签`，检查两端 verified, connected 和服务回读，结束用 `./demo42.ps1 stop 同一标签`。只在新授权及自然到期、审核与绑定仍有效时考虑单人复签。不得重跑建库、注册、恢复主动撤销或给 C 授权。

B4.3、B4.4、对外演示、生产及发布未启动。Stable 10.1.20 / 1012002 不变，10.1.21 RELEASE_BLOCKED。
