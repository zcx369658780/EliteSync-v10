# 第二批定向补验

本轮依据 [B2 产品复核](B2_PRODUCT_REVIEW.md) 复验联系、文字与撤聊，以及跨周关系与专注。沿用 80 号 A2 平衡，采用本地隔离服务、成年合成身份及实际 Android APP。第二批等待 GPT 产品复核与 Owner 接受。

| 用途 | 构建与源码 | 文件 SHA-256 |
|---|---|---|
| 独立聊天许可前置画面 | 1020009，身份沿用[原交付](B2_EVIDENCE.md) | 见原交付 |
| 中文双向、收信与撤聊实屏 | 1020010，客户端 `12d2b0d9b1d24e0c018f04169b729e8931386045` | `a11f48723991786fe67f9fbe5fb310f2a56fa9e8a52c7743bd09c2bb6c2ce853` |
| 最终候选、跨周与伴侣界面 | `10.2.0-c8-b2-local / 1020011 / com.elitesync.c7local`，客户端 `9a0dd3cc3a270c9a7df1b6c6a0424eac5870b972`，配套 Laravel `0079b6bb3cff0d8db60953923c398222358c75a0` | `7cd25d92c63defccde9c6e21f49540c9d796b1872e04d82d1f216ebe2ab51bff` |

## 联系、文字与撤聊

甲愿聊、乙仅愿联系后，实际 APP 两端均展示联系已建立、聊天尚未开启，且没有输入框。甲在 APP 发起独立聊天请求，乙在 APP 接受，双方才出现消息入口和文字输入框。

| 观察 | 本轮结果 |
|---|---|
| 前台 WebSocket | 复现旧验收环境的直连提前关闭与 TLS 入口 502。常驻 Workerman 读到了启动时钟，HTTP 使用推进后的时钟。对齐时刻后同一有效许可握手返回 101。修正隔离启动器，使网关在运行中读取同一受控时钟，再次推进后直连和 TLS 代理均收到握手与连接帧。 |
| 实际 APP 中文 | 两模拟器的文字输入框经设备测试输入中文，双方各从发送按钮提交，并在对端无手动刷新可见。合法 WebSocket 观察端收到对应 `conversation_changed`，其中一条与服务端消息 ID 逐条核对。 |
| HTTP 自动补收 | 停止 WebSocket 监听后，对端仍在原会话页自动看见唯一一条新消息。再断开一端回环并结束其进程，恢复后重新进入会话，积压消息只显示一次。 |
| 手动刷新 | 在网关仍关闭时走「刷新对话」入口读取新消息。该路径与前台自动补收分开记录。 |
| 失败与重试 | 隔离 HTTP 注入一次发送 503，APP 显示发送待确认。点重试后对端只显示一次。原幂等键重放返回同一消息 ID。 |
| 撤聊 | 双端旧对话自动收起原文字、输入和发送入口，服务端拒绝双方继续发送。返回许可详情，两端仍见联系已建立、聊天许可已撤销和分享管理入口。 |

APP 用 WebSocket 事件和定时 HTTP 读取更新同一会话，实屏无法单独归因到触发某一次渲染的机制。以上分别记录握手及事件、网关关闭时的自动读取、手动刷新操作。未将模拟器对端计作双真机。

[仅联系](b2-recheck-evidence/B-mixed-contact.png) · [独立开聊请求](b2-recheck-evidence/B-incoming-chat-request.png) · [甲端中文](b2-recheck-evidence/A-1020010-bidirectional-Chinese.png) · [乙端中文](b2-recheck-evidence/B-1020010-bidirectional-Chinese.png) · [发送待确认](b2-recheck-evidence/A-1020010-actual-send-unconfirmed.png) · [HTTP 自动补收](b2-recheck-evidence/B-1020010-http-auto-catchup.png) · [撤聊旧页](b2-recheck-evidence/B-1020010-revoked-stale-page.png) · [联系保留](b2-recheck-evidence/A-1020010-contact-kept.png)

## 跨周与伴侣空间

受控周历用北京时间推进。前轮实屏继续保留，补验窗口不重复完整合成人池。使用本机 ui-ux-pro-max 的 Flutter 异步状态及 UX 操作反馈指南。共同安排标出原约仍有效，改期撤回与取消原约使用不同文案。撤聊后明确标出提议暂停，个人提醒提示显示至分钟和北京时间。

- 第二轮建立甲丙联系。首轮甲乙联系因无进展归档，第三周双方恢复甲乙。甲在两段活跃联系时把容量改为一段，两段仍保留。实际 APP 的乙、丙各自只看到甲的联系。甲乙在准备期分别看到自己的步骤，甲的归档与准备进度未作为第三人信息显示给乙。
- 第四周专注期间第三栏仍为慢约。甲的页面显示暂停恢复，服务端也拒绝直接确认。甲在 APP 单方退出专注后仍受自身容量限制，提高容量后在 APP 确认丙的恢复请求。双方分别确认后恢复，无旧聊天许可重开、无自动报名。当周再次尝试恢复受限，甲端显示当周额度已用。
- 本轮发现 C8 写入口只认 UUID，而实际 Flutter 发送固定长度的十六进制请求键，导致退出专注返回 422。配套服务兼容既有键及 UUID，沿用同一幂等校验。畸形键仍拒绝，实际 APP 的退出与恢复已复验。容量、专注和周额度提示仅使用本人状态。
- 甲乙明确确认正式关系后，甲端撤回暂停的改期，原安排日期对双方保持有效。随后甲从 APP 单方结束正式关系，双方服务端状态为已结束。甲的旧分享入口收起，乙的第三栏退出共同空间。双方的旧聊天和共同记录关闭，未自动报名。

[两段联系](b2-recheck-evidence/A-1020011-two-contacts-scope.png) · [乙端准备](b2-recheck-evidence/B-1020011-private-preparation.png) · [丙端视角](b2-recheck-evidence/C-1020011-third-party-scope.png) · [专注阻止恢复](b2-recheck-evidence/A-1020011-focus-active.png) · [容量反馈](b2-recheck-evidence/A-1020011-capacity-block.png) · [周额度反馈](b2-recheck-evidence/A-1020011-weekly-limit.png) · [改期暂停](b2-recheck-evidence/B-1020011-reschedule-paused.png) · [普通单方退出](b2-recheck-evidence/A-1020011-ordinary-end-confirmation.png) · [旧分享入口收起](b2-recheck-evidence/A-1020011-ended-old-sharing-entry-hidden.png)

## 工程复验与边界

Laravel 定向 46 项、687 断言通过。Flutter 慢约、账号及实际会话页定向 136 项通过、2 项跳过。扩展定向 397 项通过、3 项跳过，另有 3 项旧聊天可靠性用例失败。同三项在首批基线 `08e24314` 复现。本轮实际失败重试的回执另行验证。第二轮合成分配曾因本地时钟回调与短命分配命令的租约比较不一致而失败。将动态时钟限定到常驻聊天服务后，按正式的本地重试入口补齐该轮，原失败记录保留。

已撤销本轮合成账号及会话，回读活动轮次为零，关闭本地监听及 USB 转发，卸载隔离模拟器的临时测试输入辅助。详细本地日志、候选 APK、合成凭据和去敏 ZIP 留在本机。既有原始运行证据留存。双真机与 HarmonyOS 分线处理。[双机复验](C8_D_RECHECK.md) · [HarmonyOS 可行性](HARMONY_FEASIBILITY.md)
