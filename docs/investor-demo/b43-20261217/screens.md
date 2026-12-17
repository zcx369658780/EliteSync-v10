# B4.3 实屏与录像

[候选与环境](README.md) · [功能矩阵](matrix.md) · [服务回读](readback.json) · [SHA-256](SHA256SUMS)

A 是 REDMI K80 Ultra，D 是模拟器。A-SwitchMatch 为真机暂时切换到预检角色 B。系统栏已裁去，深色块用于遮挡编号或精确日期。均为同一最终包。请按角色对照 [A 候选](rehearsal/A-Detail.png)、[D 候选](rehearsal/D-Detail.png)、[A 比较](rehearsal/A-Report.png)、[D 比较](rehearsal/D-Report.png)。

[真机撤权录像](rehearsal/A-chat-withdrawal.mp4) 为 19.2 秒无声前台采样，17 次取帧，按相对时间编码。真机保留聊天页，辅助端在另一台设备确认撤销，真机从三条对话切换至撤销提示，消息及输入框消失。不能据此精测延迟或帧率。

| 场景 | 按操作顺序查看 |
|---|---|
| 注册与引导 | [A-Entry](rehearsal/A-Entry.png) · [A-Agree](rehearsal/A-Agree.png) · [A-Guide](rehearsal/A-Guide.png) · [A-Resume](rehearsal/A-Resume.png) · [A-Q20](rehearsal/A-Q20.png) |
| 资料与受众 | [A-Confirm](rehearsal/A-Confirm.png) · [A-LifeDone](rehearsal/A-LifeDone.png) · [A-Default](rehearsal/A-Default.png) · [A-Scope](rehearsal/A-Scope.png) · [A-Pending](rehearsal/A-Pending.png) · [A-Pub](rehearsal/A-Pub.png) |
| 报名与等待 | [A-Round](rehearsal/A-Round.png) · [D-Round](rehearsal/D-Round.png) · [A-Enroll](rehearsal/A-Enroll.png) · [D-Enroll](rehearsal/D-Enroll.png) · [A-Wait](rehearsal/A-Wait.png) · [D-Wait](rehearsal/D-Wait.png) |
| 候选与回应 | [A-Detail](rehearsal/A-Detail.png) · [D-Detail](rehearsal/D-Detail.png) · [A-First](rehearsal/A-First.png) · [D-Both](rehearsal/D-Both.png) |
| 许可与聊天 | [A-NoChat](rehearsal/A-NoChat.png) · [D-NoChat](rehearsal/D-NoChat.png) · [A-ChatApproved](rehearsal/A-ChatApproved.png) · [A-Read1](rehearsal/A-Read1.png) · [A-Offline](rehearsal/A-Offline.png) · [A-Reconnect](rehearsal/A-Reconnect.png) · [D-Read2](rehearsal/D-Read2.png) |
| 授权进程 | [A-Share](rehearsal/A-Share.png) · [A-ShareOne](rehearsal/A-ShareOne.png) · [D-InviteD](rehearsal/D-InviteD.png) · [A-Mutual](rehearsal/A-Mutual.png) |
| 报告与撤回 | [A-Report](rehearsal/A-Report.png) · [D-Report](rehearsal/D-Report.png) · [D-Withdraw](rehearsal/D-Withdraw.png) · [A-LifeStopped](rehearsal/A-LifeStopped.png) · [A-OwnWithdraw](rehearsal/A-OwnWithdraw.png) |
| 独立聊天与撤销 | [A-StillChat](rehearsal/A-StillChat.png) · [D-StillChat](rehearsal/D-StillChat.png) · [D-StopDialog](rehearsal/D-StopDialog.png) · [D-Stopped](rehearsal/D-Stopped.png) · [A-Stopped](rehearsal/A-Stopped.png) · [A-Contact](rehearsal/A-Contact.png) |
| 重登与切换 | [A-Logout](rehearsal/A-Logout.png) · [A-Relog](rehearsal/A-Relog.png) · [D-Relog](rehearsal/D-Relog.png) · [A-SwitchMatch](rehearsal/A-SwitchMatch.png) · [A-BackA](rehearsal/A-BackA.png) |
| 停启后 | [A-Restart](rehearsal/A-Restart.png) · [D-Restart](rehearsal/D-Restart.png) · [A-CurrentScope](rehearsal/A-CurrentScope.png) |
| 通知和设置 | [A-Todo](rehearsal/A-Todo.png) · [A-Notices](rehearsal/A-Notices.png) · [A-Marked](rehearsal/A-Marked.png) · [A-History](rehearsal/A-History.png) · [A-Settings](rehearsal/A-Settings.png) · [A-Prefs](rehearsal/A-Prefs.png) · [A-Privacy](rehearsal/A-Privacy.png) |
| 三盘 | [A-Bazi](rehearsal/A-Bazi.png) · [A-Purple](rehearsal/A-Purple.png) · [A-West](rehearsal/A-West.png) |
| 社区与搭子 | [A-Community](rehearsal/A-Community.png) · [A-Post](rehearsal/A-Post.png) · [A-Comments](rehearsal/A-Comments.png) · [A-Fav](rehearsal/A-Fav.png) · [A-Works](rehearsal/A-Works.png) · [A-Buddy](rehearsal/A-Buddy.png) · [A-Discover](rehearsal/A-Discover.png) |
| 限制 | [A-Topics](rehearsal/A-Topics.png) · [A-ActivityRetry](rehearsal/A-ActivityRetry.png) · [A-MessagesRetry](rehearsal/A-MessagesRetry.png) |

## 先期模拟器预检与准备

全部为本轮 Android 模拟器，仅第一张使用预检版本。其余均为报告所列 APK、辅助角色 D。裁去系统栏，静图等比缩小。本组文件仅用于辅助端准备阶段。摘要见 [SHA256SUMS](SHA256SUMS)。

| 实屏 | 场景 |
|---|---|
| [blocked](android/blocked.png) | 预检 B 保存失败 |
| [Dprivate](android/Dprivate.png) | D 默认不选候选受众 |
| [Dscope](android/Dscope.png) | D 手动只选候选 |
| [Dpub](android/Dpub.png) | 审核后本人确认发布 |
| [Dresume](android/Dresume.png) | 恢复到第 2 题 |
| [Dqcomplete](android/Dqcomplete.png) | 提交 20 题 |
| [Dlife](android/Dlife.png) | 五项选择 |
| [Doffline](android/Doffline.png) | 离线错误与重试入口 |
| [DserviceBack](android/DserviceBack.png) | 服务复启后展开准备项 |
| [Dtodo](android/Dtodo.png) | 待办空状态 |
| [Dprefs](android/Dprefs.png) | 通知偏好与未启用项 |
| [Dprivacy](android/Dprivacy.png) | 隐私与权限入口 |
| [DpurpleOK](android/DpurpleOK.png) | 合成紫微结果 |
| [DwestOK](android/DwestOK.png) | 合成西占结果 |
| [准备项刷新与展开](android/readiness.mp4) | 8.9 秒无声前台采样，24 次截帧，仅证明未报名状态与准备项，不能测量动画流畅度 |
