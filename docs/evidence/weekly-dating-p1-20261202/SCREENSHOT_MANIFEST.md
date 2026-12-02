# 每周慢约 P1 截图清单

表中每张截图均来自固定候选 `com.elitesync.v2weeklydatingqa` · VersionCode `1011827` · 源码 `61f776ffffdbe160c67001e9e98e6e2f5f6a2da5`。候选 APK SHA-256 为 `39ff04a1e0bc30da02b7835003e0ccffe0f96489f146278102a025908d9598a5`。

独立 Android 模拟器、本机隔离 Laravel、虚构账号。每张均为 1080 × 2400 的整屏原始 PNG，公开文件与取证原图逐字节一致。

| 场景与原图 | 画面要点 | 来源 | PNG SHA-256 |
| --- | --- | --- | --- |
| [尚未报名](png/01-before-enrollment.png) | 当前轮次、报名资格和可点击的「主动报名」。 | 复用 | `d5ecb963c9b65b8835035c66fe4be06fefccf7f19116a54e32e3678aa6636c7c` |
| [正常报名成功](png/02-enrollment-success.png) | 服务端正常接收报名。仍在当前页面，顶部显示「状态已核对：已报名」，下方有等待提示和撤回入口。 | 补拍 | `2efc1082d3b9c86784ed86358b54b865b21c14e05ad0913c6965b086f4cc72cc` |
| [重新进入页面](png/03-enrolled-reopened.png) | 返回匹配页再进入后，仍显示已报名、等待匹配和撤回入口。 | 复用 | `d0f39a5cc2fed5d63e6d5b65efc645ff43c7b192cc7d0b4d2237b515bab5f351` |
| [回执丢失，结果待核对](png/04-receipt-unconfirmed.png) | 页面提示暂时无法确认，显示「核对报名状态」，当前没有再次报名入口。 | 复用 | `4084f74c1241b08c3cb1ad921fee7d98c3d75d3a5abdb40339bfb807a25af43a` |
| [撤回确认弹窗](png/05-withdraw-confirm.png) | 说明撤回对后续轮次和当前未决提案的影响，并提供取消与确认。 | 复用 | `a94e644322a004577d0b697ce99aa697177e1a91b0e47e3d9b19d6405a73fb6d` |
| [撤回成功](png/06-withdrawn.png) | 顶部核对反馈、已撤回报名状态及当前可用操作。 | 复用 | `796e7d594b922ca485b42e9c1dd52978ca8c93a598931518bc105fbf4fca8926` |
| [轮次切换后本轮关闭](png/07-closed-round.png) | 提示轮次或报名状态已更新，显示本轮关闭和报名参加后续轮次入口。 | 复用 | `f9bb995d73d9b4e08b0b848b1d19eed601664e58f08dc54ad97296e4d42820e5` |
| [无活动轮次且资格不足](png/08-ineligible.png) | 显示尚未报名、当前不可报名、补齐生活方式探索入口及禁用的报名按钮。 | 复用 | `ed64b44b2cdf4495e758fca4f235509e3ae3ee3469b977e3e3ecf3b592780f11` |
