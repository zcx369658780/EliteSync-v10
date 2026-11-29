# EliteSync Android Host

本目录是 Flutter add-to-app 的 Android 宿主。[MainActivity](app/src/main/java/com/elitesync/MainActivity.kt) 继承 `FlutterActivity`，在 Flutter 引擎上注册 Android 平台通道。产品页面、路由和主要业务逻辑在 [Flutter 模块](../flutter_elitesync_module/README.md)。

- [Android Gradle 设置](settings.gradle.kts)支持预构建 Flutter AAR，具名调试任务也可启用 Flutter 源码集成。
- [App 构建配置](app/build.gradle.kts)定义宿主包名、SDK、构建类型及候选配置。运行和打包按具名任务使用对应入口及本机工具链。
- [V2 工程状态](../../docs/workflow/ACTIVE_STATE.md)记录当前候选、发布限制和正式构建状态。

早期独立 Compose/P0 客户端说明见[原始历史版本](https://github.com/zcx369658780/EliteSync-v10/blob/6a5d86c73e5b9422ca02dc05442810b826393927/apps/android/README.md)。
