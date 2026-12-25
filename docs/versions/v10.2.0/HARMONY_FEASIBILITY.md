# 原生 HarmonyOS 可行性评估

**建议先做获准的定点验证，再决定是否采用 Flutter 鸿蒙适配。** Mate 70 Pro 已在 HarmonyOS 7/API 26 通过卓易通兼容入口安装 Android APK。兼容启动不能证明当前 APK 能进入本地业务，也不足以估计原生工程的复用比例。[兼容实测](C8_D_REPORT.md) · [华为 APK 安装说明](https://consumer.huawei.com/cn/support/content/zh-cn16010239/)

本机 DevEco Studio `26.0.1.450` 自带 HarmonyOS SDK，HDC `3.2.0f` 已读取 Mate 70 Pro 的型号及 API 级别。当前候选源码是 Flutter module、Android Host 和 Laravel，未查到本项目的 `ohos`、Hvigor 或 HAP 工程。Flutter 上游部署清单与 OpenHarmony 社区移植属于不同维护线。社区适配的现行入口为 CPF-Flutter，补验时远端 HEAD 回读为 `d03b3f393d7f58c3c251934854d1ce8229dec95f`。原 Gitee 仓作为历史材料保留。采用适配前须固定版本并逐项审核引擎、工具和插件许可证。[DevEco 安装说明](https://developer.huawei.com/consumer/cn/doc/doccenter-deveco-studio/ide-software-install) · [Flutter 官方支持平台](https://docs.flutter.dev/reference/supported-platforms) · [CPF-Flutter 现行仓库](https://gitcode.com/CPF-Flutter/flutter_flutter)

| 路径 | 可复用与关键差距 | 基础工程估计 |
|---|---|---:|
| 继续兼容 APK | 沿用同一 APK、Flutter UI、Laravel 和业务规则。需证明卓易通内本地 HTTPS、输入、生命周期、通知和媒体权限。依赖兼容层行为，每次系统更新需复验。 | 2–5 人日调查及定点验证，修复另估 |
| Flutter 鸿蒙适配并交付 HAP | 保留 Dart 界面、状态管理、路由、协议及服务端业务。需确认社区 Flutter/Dart 版本与锁定依赖兼容，替换 Android Host 和有原生实现的插件，并承担 fork 与插件的持续升级。 | 最小验证 6–10 人日，第二批覆盖完备后预计 25–45 人日 |
| ArkTS/ArkUI 原生 HAP | 复用 Laravel、权限语义、接口契约、测试数据、文案与样式规范。用原生组件重新实现界面、状态和平台接口，需维护两个客户端的体验与回归一致性。 | 最小验证 8–14 人日，第二批覆盖预计 45–80 人日 |

## 优先拆清的接入项

- **登录、联网与安全存储**。先验证同一隔离 HTTPS 的有效证书、登录回读、会话更新、退出及换号失权。Dio 的 Dart 调用可尝试复用，Android 原生安全存储、证书声明及平台通道需要重新核对。原生路径评估 HarmonyOS 安全存储、网络权限与证书校验。复用 Laravel 的账号与授权服务，不做云环境变更。[HarmonyOS SDK 能力](https://developer.huawei.com/consumer/cn/sdk/)
- **消息与后台**。先跑纯文字、断线补收、读写隔离与撤权；区分前台 WebSocket、重新进入补收、后台通知。核对生命周期和权限，现代后台推送、媒体录制与 RTC 分开估算。
- **媒体和授权**。相册选择、视频播放、文件与图片授权需逐一看 `image_picker`、`video_player`、`permission_handler` 等插件的 OHOS 版本。`flutter_secure_storage`、LiveKit 和 WebRTC 适配可用性仍待核。候选照片、聊天、伴侣安排、个人随笔仍由服务端按用途限制。
- **签名与设备**。原生 HAP 的 Bundle、调试签名、设备绑定、安装与调试另走华为工具链。先查实际签名材料与授权，不使用 Android APK 签名流程。BSD 授权的适配仓库不能覆盖所有插件的再分发义务。[HAP 包](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/hap-package/) · [DevEco 签名指南](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-signing)

下一次最小验证只需独立合成身份在 Mate 上完成启动、有效证书联网、登录、发送一条中文及换号无串号。先做这个验证，再决定 Flutter 适配、ArkUI 实现或继续兼容 APK。人日区间是工程估计，取决于插件替代复杂度、前台通信和原生输入法结果。本轮为只读评估，原生工程、HAP 构建签名、账号注册及对外服务均未启动。
