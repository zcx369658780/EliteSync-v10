# 每周慢约 P2 截图清单

每张截图均来自固定候选 `com.elitesync.v2weeklydatingp2qa` · `10.1.18-v2-weekly-dating-p2-qa / 1011828` · 源码 `d05d1444de326180813cfcbc3408a9bdbe3d8a53`，APK SHA-256 为 `df4a6b94bf0e8c854f2f78fc73d24cd1ad0a0c44cade5318ef73b7d9328b3710`。取证使用独立模拟器、本机隔离 Laravel 和虚构账号。每张均为 1080 × 2400 整屏原始 PNG。

| 场景与原图 | 画面要点 | PNG SHA-256 |
| --- | --- | --- |
| [S1 已报名，等待轮次开始](png/01-scheduled.png) | 显示本人报名、计划开始匹配和计划公布时间。 | `b13ad89fa1f0a9701e1a09ccb8e5b36f39d2ef54758c3097a86ea7b6370dd579` |
| [S2 等待公布](png/02-waiting-release.png) | 计算完成后的服务端待公布状态，显示无需操作。 | `0cac5e69af33f67db460945914414a24f7bf9c1df81cf3c56c4c6d8cf9f1514f` |
| [S3 超过原计划时间](png/03-overdue.png) | 仍未公布，保留原计划时间及刷新入口。 | `a0c83c8ddf7472386040dae9c519a00f9a2bf6bde654feb1a2127379e2d3b93b` |
| [S4 本轮没有候选](png/04-no-candidate.png) | 服务端发布无候选后显示，报名状态保留。 | `6cf5feca103be574cdd0cdc1af497bd10ede1fdfe7ed730009644cc3e40d07f9` |
| [S6 关轮后的下轮衔接](png/05-next-round.png) | 服务端清空活动轮次，展开设置可看到暂停和撤回的区别。 | `eb52714ce1542b6aea8d10123fea2b279585ed8e67c367222801e1dda2af4432` |
| [S5 本轮有候选](png/06-candidate-entry.png) | 本人本轮候选已公布，主操作进入详情。 | `2f0e48c35db3025c73f84182e49c05a73fcaa701ff60421fb6ab7dd55c06cd5c` |
| [S5 打开候选详情](png/07-candidate-detail.png) | 沿用允许查看的虚构资料和已有回应操作。 | `4782f3973b4891e542b82e4529fa5e3929917dfb4d563b45b099fac8fdb90d65` |
| [S7 进度暂不可读取](png/08-network-unavailable.png) | 网络异常时收起旧报名和候选状态，保留重试入口。 | `8176450ce51a129acf19c3de927946f90233f1b48ebc8d172ccb1af223357b8a` |
