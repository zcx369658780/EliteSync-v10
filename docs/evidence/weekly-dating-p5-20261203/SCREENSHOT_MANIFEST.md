# P5 原始运行截图

独立候选 `com.elitesync.v2weeklydatingp5qa / 1011831 / 9662eb2301089eea33d03393c3ee4014c0a38765`，APK SHA-256 `82cc4bbd03a0326872f455a9cd1580cca9d1ef0402282196d59184f4a5f220c3`。A、B 为两台已核对安装摘要的 Android 16 模拟器，登录不同的虚构账号。图片为 1080 × 2400 整屏原始 PNG。

| 原图 | 模拟器 | 验收场景 | SHA-256 |
| --- | --- | --- | --- |
| [01-declined-proposal.png](png/01-declined-proposal.png) | A | 对方拒绝后，旧提案显示终态和返回入口。 | `b391c390b416f1ee60e3222986645b1cc619815f8aa60040676479c394e2bffd` |
| [02-withdrawn-proposal.png](png/02-withdrawn-proposal.png) | A | 本人单方接受后撤回，旧提案仅保留终态。 | `8312e3e05ae40666d92c0017c46b3278f780ea5a8d48b8db69b65c96d729da5c` |
| [03-expired-proposal.png](png/03-expired-proposal.png) | A | 到达隔离测试截止时间后，服务端确认到期，旧操作收起。 | `9aba8f1a3e780df6ef623586b5014284406274c65a8e4735b0fceb980e784372` |
| [04-consent-revoked.png](png/04-consent-revoked.png) | B | 撤销聊天许可，联系仍保留。 | `b03d4a7628bba5ae83cfbfc4251f62a5800bd6ef5e2186b305d1a71b01b1dc05` |
| [05-contact-ended.png](png/05-contact-ended.png) | B | 结束联系和对应聊天，保留已有规则允许的重新请求入口。 | `1e90aeff57ea7fd765c80019f40095ab3b181bb4a4fc1f6283a146f73385e2c7` |
| [06-blocked-history.png](png/06-blocked-history.png) | A | 拉黑后匹配记录仅保留本人过程，已授权的旧候选简介收起。 | `9e01e12d0d9d6757d5a6e8b9b5f9704e8bc8a97b69e1a0684add015c18b70169` |
| [07-unblocked-contact-stays-ended.png](png/07-unblocked-contact-stays-ended.png) | B | 解除拉黑后旧联系仍结束，旧会话和重新请求入口未恢复。 | `efb7a30e1562a07ed1089c5248a5d6c7a5ee701d6f70d65fe6f75b63deabcd77` |
| [08-paused-new-round.png](png/08-paused-new-round.png) | A | 已暂停的账号看到新轮次但保留暂停，恢复需主动操作。 | `dfe06daadd34c59c548eb9fa199550425800b0a0bf1088dd150b57bb04453118` |
