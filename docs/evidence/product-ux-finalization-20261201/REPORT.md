# EliteSync 产品体验整体收口

2026-12-01 · TASK-ELITESYNC-PRODUCT-UX-FINALIZATION-001 · [Issue #16](https://github.com/zcx369658780/EliteSync-v10/issues/16)

**开发候选已具备产品体验评审材料。发布准备度为 `BLOCKED/PARTIAL`。** GPT 产品体验验收、Owner 最终接受和 10.1.19 发布决策待完成。

## 固定候选

- `com.elitesync.v2productfinalqa` · `10.1.18-v2-product-final-qa` · `1011823`。Flutter release AOT 通过离线 AAR 集成到 Android debug QA 宿主。ARM64，minSdk 26、targetSdk 35、compileSdk 36。
- 客户端提交 `54ae7ab5b7cd81f01ac00d04e1ffad3a3c70189c`，承接已接受的 P5 `ef50574c2fae80a093ee0c59607a543abbbd7f5a`。APK SHA-256 `cf8582c56475f1ebe4b287e65a66b5876ab9452e2d968dbd4f9db6ae5075f21b`。两台模拟器安装包摘要一致。
- Laravel Git 树 `1ed892f809b451685f833cbe93e5fd43bcbb2ac3` 与 P5 及 stable `edd6a299462682ee72ca1b51e734e100272fcbae` 一致。同一 APK 在两套独立数据库实例联调。匹配实例用于提案、联系、聊天许可及失权，社区与媒体实例用于获准私图和社区。全程使用虚构数据和隔离环回 HTTPS 轮询。
- A 为 Issue16_a，B 为 Issue16_b。均为 Android 16 API 36 的 x86_64 模拟器，运行 ARM64 APK。下列截图与录屏均绑定此 APK。

## F1–F5 结果

| 阶段 | 结果 |
| --- | --- |
| F1 已知体验 | 会话列表说明准确描述本机私有缓存，实际保存会话定位和获准名称，使用 Android EncryptedSharedPreferences。待确认消息按本人及原编号定位。直接回复保留，撤回、隐藏、举报及数据删除入口依权限放入评论选项。自有作品省去自我聊天邀请。公开正文、登录态作品受众、互动及媒体权限分别说明。 |
| F2 页面收口 | 候选资料移至慢约详情首屏，收纳报名表单，日期和时刻本地化。许可生效后聊天入口前置。撤销确认解释在线停读写、离线仅可能暂显获准缓存的文字及联网复核。个人展示标明私有草稿及拟发布受众，简版 MBTI 和隐私入口文案收口。资格页按服务端真实原因解释 20/20 后的下一步，实测打开资料页并返回刷新。 |
| F3 回归 | P5 基线默认配置 119 通过、2 跳过、10 失败，现行设计 115 通过、2 跳过、14 失败，两个配置有重叠。社区失败涉及旧发布入口及选图控件断言，资格失败涉及缺少登录会话的夹具。收口后两组各 130 通过、2 跳过、0 失败，含新增资格导航测试。两项跳过的首发标志测试单独启用后均通过，另有定向补测 92 通过。静态分析 0 错误、0 警告、3 条风格提示。 |
| F4 社区及资料 | 访客只读获准三篇正文，匿名点赞及评论返回 401。App 实跑阅读、点赞、楼中回复、私密作品发布、翻页及详情返回，返回锚点位移 0 px。其他登录账号和访客均不能读取该私密作品。App 实测头像更换、昵称保存和读回、展示草稿独立、隐私入口及账号切换。 |
| F4 匹配及聊天 | 隔离轮次生成并揭晓候选。发起端在 App 回应，对方通过独立 API 会话回应。另行建立联系和双方聊天许可。撤销后 App 隐藏入口，在线历史被拒。媒体实例双模拟器双向文字及已读、早期历史和返回最新均验证，历史锚点位移 0 px。丢首个图片发送回执后，App 读回原编号的服务端记录，只有一次 POST、一条消息、一份素材和一条附件关联。接收端预览成功，第三账号越权被拒。App 拉黑后双方读取和发送均被拒。 |
| F5 模拟器与网络 | 1.35 倍字号和 900×1920 下，个人中心及资格入口可达。验证了系统手势栏、键盘、断网限制发信、恢复连接重新核验和冷启动后读回获准对话。一次 Android 冷启动 Activity TotalTime 为 4150 ms。已验证双指缩放及返回，保留缩放前后原图。 |

## 性能和发布准备度

| 模拟器 B 的实测场景 | 样本数 | 呈现间隔 P50 | 呈现间隔 P95 |
| --- | ---: | ---: | ---: |
| 社区列表滚动 | 63 | 30.56 ms | 51.37 ms |
| 聊天多行键盘输入 | 44 | 44.68 ms | 77.41 ms |

取 60 Hz 模拟器 SurfaceFlinger 的 Flutter SurfaceView 呈现时间。间隔包含 ADB 输入节奏与自然静止时间。正式设备及正式构建性能待验。

- **实体机、真实隔离 WSS `NOT_RUN`。** Owner 已批准两项，具名设备及端点待提供。设备、链路和协议须分别记录。
- **TalkBack `PARTIAL`。** 模拟器确认服务绑定、触摸探索开启及 TTS 连接，尚无可复核的中文焦点和朗读路径。
- **正式关系 `NOT_RUN`。** 已核对入口和空状态，真实身份核验及正式关系确认待具名条件。RTC 和原生语音留言延续首发关闭，功能标志测试通过。
- **正式原位升级、回退及生产资格 `NOT_RUN`。** 本轮为独立 QA 包。Laravel 源码与迁移和 stable 相同。发布决策前需在隔离设备核对同签名原位升级及会话和数据读回，验证同签名回退制品和渠道暂停，复核数据库与私有媒体配对恢复、容量及证书。正式用户协议与隐私政策仍是开放注册的前置条件。
- 阿里云 stable `10.1.18 / 1011804` 修订 2、最低支持 10.1.18、强更关闭继续以发布回执为准。10.1.19 为版本规划。正式签名、上传、激活和生产更新均未执行。

## 原始截图清单

| 原图 | 页面与状态 | 设备／隔离实例 | 像素 | PNG SHA-256 |
| --- | --- | --- | --- | --- |
| [A01-home](png/A01-home.png) | 首页当前状态与下一步 | A／匹配 | 1080×2400 | `549bc615f54d5250034e9fe3ba9fdc857307acf047e5bfc81d6da910ec6023c5` |
| [B02-candidate](png/B02-candidate.png) | 匹配主导航与双方独立回应 | A／匹配 | 1080×2400 | `b1d4bc54afce4bf936c5adbce01db3b1369e22cbc7e5a8554b52f9bcd76bd0e9` |
| [B03-candidate-detail](png/B03-candidate-detail.png) | 候选资料优先，时间按设备时区显示 | A／匹配 | 1080×2400 | `7338851cb286d79c0ae20964336d4fac89e2e0e541019a36aac0b30621772d88` |
| [B07-consent-active](png/B07-consent-active.png) | 双方同意后首屏出现聊天入口 | A／匹配 | 1080×2400 | `d6047f18f4612d97e56e7d90a914640ca397c6d05a0de61d41aceb2ace7fe28a` |
| [B08-revoke-confirm](png/B08-revoke-confirm.png) | 撤销前说明在线和离线边界 | A／匹配 | 1080×2400 | `6600613827c0efdbf86e15d190794d5497626275481c84f296dee3eb04a1ef07` |
| [B08-consent-revoked](png/B08-consent-revoked.png) | 撤销后入口消失，联系仍独立保留 | A／匹配 | 1080×2400 | `fe6e55a57c97723a308502aebb219b9824d7cb1c377c1d824e98c914cb9fccd0` |
| [C01-guest-list](png/C01-guest-list.png) | 访客只看获准公开正文 | B／社区与媒体 | 1080×2400 | `6ebc0f7ce26844897cc3af435df7ecf051d5b5a6ee0bcad04239d6ccd142676b` |
| [C02-guest-detail](png/C02-guest-detail.png) | 访客正文及登录引导 | B／社区与媒体 | 1080×2400 | `9d7a8d5a42615429386bbca0d16431ed2f497a8b3a739586bb0dafd47d50e48c` |
| [C03-member-feed](png/C03-member-feed.png) | 登录态社区与各作品受众 | B／社区与媒体 | 1080×2400 | `e818676aa9e82fb1a3f33deb190af5bebcb1ab83b8eac89275ead4a74520d16e` |
| [C04](png/C04.png) | 作品详情、点赞、楼中回复和评论选项 | B／社区与媒体 | 1080×2400 | `bb6f1ca1300775fe80bc1a31235a7db97eb42f2b7009b826de9e6b81ef137c42` |
| [D01-messages-root](png/D01-messages-root.png) | 消息主导航与会话私有缓存说明 | A／社区与媒体 | 1080×2400 | `592385071d9039704921325612f762f0b2d5d60799a4553bb7628794fdba6471` |
| [B04](png/B04.png) | 多行输入与键盘同时可见 | A／社区与媒体 | 1080×2400 | `7720ccfcb6485f2b2349a9c3eea314cc62cb33a58bee8c7c68a1d926f1430ab8` |
| [B06](png/B06.png) | 图片回执丢失后的待确认状态 | A／社区与媒体 | 1080×2400 | `54238a26f9ad56d4d38857b50de6f1a6dfbac58aae2b2c9fc6f46a670a4c5eda` |
| [B07](png/B07.png) | 原请求恢复后图片只出现一次 | A／社区与媒体 | 1080×2400 | `997f38bdb2633487b682897585cbda08b928e3680508e95fe5297c112c9a0ae5` |
| [D05-peer-preview](png/D05-peer-preview.png) | 接收端打开获准的私有图片 | B／社区与媒体 | 1080×2400 | `d291579ed99f60658ca449d8deda125d7f07f377dc27fdeea4503484f185ee74` |
| [E01-profile](png/E01-profile.png) | 个人中心与资料入口 | A／匹配 | 1080×2400 | `4d7bbe1a28ace2f72c6d88e0696127acaaf8e87c7cd62444ad2eb5f590abf873` |
| [E04-showcase](png/E04-showcase.png) | 草稿仅本人可见，单列拟发布受众 | A／匹配 | 1080×2400 | `b98230dd380e6e00650931e041eebf4f823e3882646164b1f164a415d1071fdf` |
| [E07-mbti-result](png/E07-mbti-result.png) | 已保存的简版测评及本地日期 | A／匹配 | 1080×2400 | `21dad7db13709ffc460c5ae5f1c5cd7067db7cbd3cc2a49c312e35a26b5b1954` |
| [E11-eligibility](png/E11-eligibility.png) | 审核通过、20/20、准入未完成 | A／匹配 | 1080×2400 | `7b4011204d52b6b028d41249b06d82630aa974e52ad1896f278beb48dba3a8cf` |
| [F02-large-text](png/F02-large-text.png) | 900×1920、1.35 倍字号的个人中心 | B／社区与媒体 | 900×1920 | `756a2d2e08cfc5a8f8bab33bbe344d9f566adf8cd6387cfec425aba17137b2b1` |

## 本机录屏

以下四组录屏与 APK、完整运行日志保留在受限工作区。公开材料只含本报告和清单中的虚构 QA 原始 PNG。

- `V01-community.mp4` · 26.0s
- `V02-matching-to-chat.mp4` · 52.6s
- `V02b-send-recovery.mp4` · 20.2s
- `V01-edit-and-showcase.mp4` · 38.0s
