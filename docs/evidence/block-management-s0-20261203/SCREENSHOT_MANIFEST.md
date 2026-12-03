# S0 原始运行截图

候选 `com.elitesync.v2blockmanagements0qa / 1011832 / 451bd32c0395bd08d1a6a3758c68e7f3493da038`，APK SHA-256 `81a7c92db4e9e8e23d77df4391fa18a7e4c15e2bb28557ee4cd7a7d669d2625b`。A、B 为两台独立 Android 16 模拟器，使用不同虚构账号。所有截图均为 1080 × 2400 的原始整屏 PNG。

| 原图 | 模拟器 | 验收场景 | SHA-256 |
| --- | --- | --- | --- |
| [01-settings-entry.png](png/01-settings-entry.png) | B | 「我的」的「隐私与安全」中可进入拉黑名单。 | `9495d5297475f51159999ad06d644db9b2f30234eb214ad9d35e635cb737e37a` |
| [02-blocked-account.png](png/02-blocked-account.png) | B | 从聊天实际拉黑后，名单只显示本人拉黑的对象及其 ES 账号编号。 | `b648c02d0941abc9b83563cea0326a1ff9bec3cc078df41ee39e3be35b9be833` |
| [03-unblock-confirmation.png](png/03-unblock-confirmation.png) | B | 确认弹窗说明提案、联系和聊天许可的后果。取消后原记录仍在。 | `0276183d54277e472d98f4a9016561d56f95b3f5f02bc9daa6c710b66a11373a` |
| [04-unconfirmed.png](png/04-unconfirmed.png) | B | 服务端已解除，但模拟回执丢失且暂时无法读回，页面提示结果待核对。 | `d9a97888217566ca4fe903fbc0bf5cfc0c73d209ac0dd20059cf89523ba2a96a` |
| [05-unblocked-empty.png](png/05-unblocked-empty.png) | B | 核对后显示解除成功，名单为空。 | `00f3b5045a7d98a465eaf7b8eff21d4cecb692146d853b44a7c3452f4a891d1a` |
| [06-old-contact-closed.png](png/06-old-contact-closed.png) | A | 对方解除后，从原联系页重新读取，联系仍结束且没有聊天入口。 | `78ba8d5496516106079731e7a144b20f7df6bbde9195c416aa973466b463b5c5` |
