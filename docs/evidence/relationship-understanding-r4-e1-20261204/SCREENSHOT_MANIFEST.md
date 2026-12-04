# R4-E1｜原始 Android 运行证据

以下原始 PNG 来自两台 API 36 独立模拟器，使用环回 HTTPS、隔离 Laravel 和合成账号。

Package `com.elitesync.v2relationshipunderstandingr4e1qa`，VersionCode `1011846`，VersionName `10.1.18-v2-relationship-understanding-r4e1-qa`。
源码 `72fcbc8972251a3a41340685c63fa51cb52f58b7`，APK SHA-256 `f7ef982613bacc3e6ee251535882cabdeae7daad68dd412c888c7865cef1a9af`。两台模拟器均回读安装摘要。

| 原图 | 场景 | PNG SHA-256 |
| --- | --- | --- |
| [16-western-full.png](16-western-full.png) | B｜西占双层盘的引线、避让标签和精确黄经 | `1a0e782974884395abe0f228cf690c3dcea8bb0e0ee3e3096172ca0f2a880e10` |
| [03-bazi-comparison.png](03-bazi-comparison.png) | A｜参考本人和 S-01 的明干支、藏干、十神与五行同屏 | `e69c2224096d59539fbf3eab3c270ba91bbadbed562c061f04bbbf488ebd403f` |
| [04-ziwei-layout.png](04-ziwei-layout.png) | A｜固定地支十二宫，已切换到 S-01，显示命宫、身宫及夫妻宫 | `3e57f5ac3b42f2cf76261b6fff5f59bf159d385f95d3f837664c32cbefc9f037` |
| [10-mbti-confirmed.png](10-mbti-confirmed.png) | B｜确认本人测评后的单一状态与分组 | `bbbf52d2efa1c1c6bf5deb50c2bc4e8af2e1e4f6f14c9c833ca358ae3de85055` |
| [12-blind-case.png](12-blind-case.png) | B｜按独立编号 A-27 阅读合成命盘，答案尚未揭晓 | `e83f657d443102426d57e493d87cc90d3806c3953fd53bd8a69d2661b7b4aeb4` |
| [01-composite-tradeoff.png](01-composite-tradeoff.png) | A｜原 48 候选的基准优选 S-01 及综合贡献说明 | `a0d1b62465eb88efd65a9162b5d92a5b3690eec41fc2beee8ef610a2cf0f5e08` |
| [05-recents.png](05-recents.png) | A｜展开过命盘后进入 Android 最近任务，预览只显示已收起页面 | `34b535e560aca7be73a46789e1a064f826e2a08da8c9374e5155895e7d86f238` |
| [07-revision-cleared.png](07-revision-cleared.png) | A｜服务端修改合成出生资料版本后，原画像失效 | `95e5d9ff8c92a4fe8c8d4693f28fe55fa8ec49e1df075f2133b463197d91d4bd` |
| [09-same-device-new-account.png](09-same-device-new-account.png) | A 的模拟器上实际退出并登录合成账号 B，未恢复上一账号画像 | `3a6dfc4ed2f4572067cdb1851981959f6e29265c47c0cb7aa66137914a0b1fe6` |

## 权限和异常补验

- App 在展开画像后进入最近任务，预览收起了命盘和指数。返回前台后再次确认才可生成画像。
- App 保持画像打开时，从隔离服务修改合成参考资料。资料版本改变后客户界面收起旧报告并提示重新确认。旧票据由服务端拒绝。
- 同一台模拟器当场退出并登录另一合成账号，重进画像时按新账号资料显示。跨账号使用旧票据在隔离 API 返回 409。
- 受控代理延迟同一报告路径的回执，实际 App 提示超时。再次生成并取消后，等待 15.5 秒跨过迟到回执，旧报告未重新出现。超时及取消原图保留在本地完整证据。
- 在盲评案例中验证无默认对象、随机编号、先看盘，确认后才读取答案。完整答案与映射单独留本地。
- API 36 模拟器以 720 × 1600 显示十二宫，点选夫妻宫可切换详情。切盘按钮与多星同宫名称会折行，完整星曜可在详情读取。原尺寸与原 ADB 转发表已恢复。窄屏原图保留在本地完整证据。
