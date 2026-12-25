# H1 Flutter 鸿蒙最小可行性验证

**TASK-ELITESYNC-10.2.0-H1-001 · 2026-12-25 · H1_UNSIGNED_BUILD_VERIFIED / MATE_DEBUG_SIGNING_BLOCKED**

从 GitHub `main` 的交接点 `eb967b40626cc7d6a3809af4890b2a9a8a55bec7` 开工。独立工作区使用第二批 1020011 的 Flutter `9a0dd3cc3a270c9a7df1b6c6a0424eac5870b972`。配套 Laravel `0079b6bb3cff0d8db60953923c398222358c75a0` 和 1020011 APK 已核对，服务联调尚未启动。原 Windows 工作树核对为 256 项变更、零暂存、59 项工作树登记。[任务单](H1_TASK.md) · [第二批补验](B2_TARGETED_RECHECK.md)

## 打包证据

CPF-Flutter 正式标签 `3.44.9+ohos-1.0.0`（`fda3a43c32421c5cba9bcd5488b82903575e448d`），引擎 `5a2a6a42cce67f965cf540fcecf616faca624aa1`，Dart `3.12.2`。DevEco Studio `26.0.1.450`，SDK `26.0.1.130`（API 26），HDC `3.2.0f`，Hvigor `6.26.22`，OHPM `26.0.1.220`，Node `24.14.1`。框架及引擎沿用 BSD-style 许可，本轮调试制品留本机。[CPF-Flutter 发行标签](https://gitcode.com/CPF-Flutter/flutter_flutter/tree/3.44.9%2Bohos-1.0.0)

| 未签名调试包 | bundle 与版本 | 大小与 SHA-256 |
| --- | --- | --- |
| Flutter 样例 | `com.elitesync.h1debug`，`1.0.0 / 1` | 98,649,366 字节 · `306bac07ea45f7a71964eec89a116ba67210c95e8611e57ee28910a36d6949c0` |
| EliteSync H1 | `com.elitesync.h1debug`，`10.2.0 / 1` | 160,147,346 字节 · `2358b2c253f6514ca7351e21ba998ac39eef5655bf0b08d1a9787f1dddc9eb35` |

业务包归档 CRC 通过。清单标记为调试，包含 `EntryAbility`、arm64 Flutter 引擎、Dart kernel、ArkTS 字节码及联网权限。Windows 构建子进程用本轮进程内的 OHPM、CMD、Java 路径处理。H1 使用模板 HarmonyOS 应用壳，复用原 Flutter 路由、登录、联系人和文字聊天、撤聊、会话及 A2 样式源码。已编译 H1 宿主的固定回环 HTTPS/WSS 配置交接。当前包未注入本轮测试 CA，启动配置遇到缺失 CA 会失败关闭，现有 TLS 信任和主机校验仍适用。43 项 Dart 端点、传输和聊天套接字定向测试通过。

## 验收旅程

| 项目 | 回执 |
| --- | --- |
| 1. 安装启动 | **部分 / 阻断。** HDC 识别 Mate 70 Pro，API 26。业务包和样例均已打包，构建命令在签名检查退出。Owner 确认尚无已配置的 Mate 调试身份，实际安装、启动和登录页未测。 |
| 2. 有效 HTTPS 与登录 | **未测。** 未启隔离服务、注入本轮 CA、建立转发或产生登录 POST。待调试签名及登录所需依赖具备后测 APP 内证书校验、有效登录和服务端会话。 |
| 3. 中文与授权 | **未测。** 双机中文、前台自动到达、断线重进补收、手动刷新及撤聊后双方旧页收起均待实机。 |
| 4. 换号隔离 | **未测。** 待验甲退出、丙登录后返回和重进的会话、草稿、旧对象，以及服务端撤销。当前轮次未安装 HAP、未改变设备设置、未创建转发或测试会话。 |

## 继续条件

原锁文件在新 SDK 上需重解 `meta`、`test`、`test_api`、`test_core`，变更仅在 H1 副本。当前业务包未注册 OHOS 平台插件。本机已核到 CPF 有 `shared_preferences` 适配候选。公开 `flutter_secure_storage_ohos` 1.0.0 要求 Dart 2.x。核对的 `9.2.4` OHOS 源码虽然可进入 Dart 3 范围，但其实现把相关密钥材料保存在 Preferences，未引入 H1。需验证满足平台安全存储和既有私有缓存容量的方案，同时定点检查应用元数据、系统返回、中文输入及现有会话流程。媒体、推送、LiveKit/WebRTC 与其他平台通道未适配和验证。[CPF 插件仓库](https://gitcode.com/CPF-Flutter/flutter_packages) · [安全存储适配候选](https://gitcode.com/openharmony-sig/fluttertpc_flutter_secure_storage/tree/br_v9.2.4_ohos)

建议继续 H1 的定向启动验证，先由 Owner 在 DevEco 为 `com.elitesync.h1debug` 配置设备调试签名，再验证安全存储与 HTTPS 后执行双机旅程。剩余成本受签发和安全存储实测影响，现有证据不足以重估原 6–10 人日或决定完整移植。Owner 已收到本机签名操作指引。运行截图待产生，去敏摘要只记录本次打包与测试。第二批仍待 Owner 最终接受，C8-D 卓易通仍为独立部分完成，云保持停机。[调试签名指南](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-signing) · [C8-D](C8_D_RECHECK.md)
