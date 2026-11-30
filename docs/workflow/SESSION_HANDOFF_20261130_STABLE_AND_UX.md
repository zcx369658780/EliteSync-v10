# EliteSync 10.1.18 正式发布与产品取证交接

2026-11-30，北京时间。正式发布和产品体验取证已各自完成工程交付。下一停点为 Issue #12 的网页 GPT 产品体验验收及 Owner 最终接受。

## 正式版

- 阿里云生产 Android stable 已激活，发布元数据修订为 2。正式包 `com.elitesync / 10.1.18 / 1011804`，ARM64，Android 8.0 及以上。最低支持版本 10.1.18，关闭强制更新。同版不重复提示更新，旧签名客户端不会收到跨签名升级推荐。
- 签名 APK 与阿里云公网下载、GitHub Release 资产的 SHA-256 一致。摘要为 `70f3642d23ba926929a38bac498f533ee4da890ae4938b5eadc2b655cf97ff88`。Release 标记 `v10.1.18` 指向实际构建提交 `edd6a299462682ee72ca1b51e734e100272fcbae`。同版 Flutter、Android Host 和 Laravel 已备份至 `main`。 [GitHub Release](https://github.com/zcx369658780/EliteSync-v10/releases/tag/v10.1.18)
- 发布脚本以专用 SSH 发布账号调用固定 Laravel 容器入口，生产按「上传与读回摘要 → 暂存 → 首发激活 → 公网回读」执行。18 项发布工具测试通过，暂停发布已在隔离 MariaDB 演练。本次公网证书已加载续签叶证书，有效至北京时间 2026-12-06 21:28，现有自动续期定时器启用。
- 访客在手机读到 3 篇获准公开的文字样例，匿名互动由服务端拒绝。Owner 登录已有账号后点赞和楼中回复，生产回读成功。详情页仍可能显示「登录用户可见」的站内受众徽标。公开正文、版本查询和 APK 可从公网访问，登录、互动和聊天沿用具名验收来源。

## Owner 决策与执行方式

- 按项目规则 V2.0 执行。Local Codex 负责实现、测试、构建和工程验收。网页 GPT 顾问负责方向、界面和体验验收。Owner 决定生产、设备、签名、发布和产品接受。本轮修复了发布执行流程，分工和授权规则沿用 V2.0。
- Owner 已批准首发聊天的具名名单、后端切换、首次正式安装及本次签名发布。保留独立 Connection、双方 Messaging Consent、私有图片权限及撤权。RTC 音视频和原生语音留言暂缓首发，RTC 测试另列范围。
- Owner 允许隔离环境用两个新测试账号验证注册和聊天。手机和模拟器已在隔离阿里云验证注册、加好友、双向文字、私图和撤权。注册成功后直接在线进入 App，可信离线权限需密码登录。协议审阅稿用于工程开发，正式协议待内测前补齐，生产注册继续关闭。

## 产品体验取证

- Issue #12 使用固定开发 APK `com.elitesync.v2uis4qa / 1011818`，构建源码 `fa83cc1344ef8f080d56ee8aefb6a86e31106dc4`，SHA-256 `f8bb6e87a7230d48d7b5bbb0ad25bfb2784d133858b3bddbd445e7445ff78310`。两台 Android 36.1 模拟器回读安装包相同。隔离 Laravel 使用本地 HTTP 刷新及虚构账号。
- 已交付 20 张原始 PNG 覆盖 22 个编号，A03、B06 复用，三组录屏保留本机。丢回执后用原编号恢复，隔离库仅新增一条消息和一条附件关联。社区以 20 → 3 条样本完成翻页，详情返回后同一按钮位移 0 px。无消息同意时显示不可读、不可发。 [固定版 Manifest](https://github.com/zcx369658780/EliteSync-v10/blob/5b048b44b593543301e98ce3d8b3df352cab93af/docs/evidence/product-ux-20261129/SCREENSHOT_MANIFEST.md) · [Issue 交付回复](https://github.com/zcx369658780/EliteSync-v10/issues/12#issuecomment-7273778327)
- Issue #12 当前开放，交付已回读。取证范围为上述开发包和模拟器；真实 WSS、实体机、量化帧率、RTC 与原生语音留言未在本任务取证。收到评审及 Owner 决定后按具名范围继续。
