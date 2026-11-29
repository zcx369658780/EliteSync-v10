# EliteSync V2 R2 与首发范围源码证据索引

| 身份 | Commit | Tree |
| --- | --- | --- |
| R2 源码 | `8c3c74b73d7ad6c6a8b8b59399d0175c9f082029` | `49b7b84da3a5d7f2934d66dc2219e3abf484ae2d` |
| R2 文档与本轮开工 HEAD | `e46974d4093520ea44c383979ebfe244b4faaba7` | `d6c3276251e1806321fb222ef5f9d7e4f3d71747` |
| 首发范围源码 | `576676421522b16d30693b0a261bb375c07880a5` | `18bed68a50976a0a9a5e1d7db6b49c8b6edcd1ec` |

首发范围源码以 R2 文档为直接父提交。R2 的 IPv4、TLS、发布动作及测试证据保留。 [R2 原测试证据](../r2-20261129/V2_RELEASE_R2_TEST_EVIDENCE_INDEX.md) · [R2 与首发范围增量](https://github.com/zcx369658780/EliteSync-v10/compare/8c3c74b73d7ad6c6a8b8b59399d0175c9f082029...576676421522b16d30693b0a261bb375c07880a5) · [完整待审差异](https://github.com/zcx369658780/EliteSync-v10/compare/8695f70326f3e2b4e612b9c223b50247b389805a...576676421522b16d30693b0a261bb375c07880a5)

## 具名审阅入口

- [build.gradle.kts](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/android/app/build.gradle.kts)
- [AndroidManifest.xml](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/android/app/src/productionRelease/AndroidManifest.xml)
- [v2_product_build.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/app/config/v2_product_build.dart)
- [app_route_names.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/app/router/app_route_names.dart)
- [app_router.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/app/router/app_router.dart)
- [chat_room_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/features/chat/presentation/pages/chat_room_page.dart)
- [live_chat_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/features/chat/presentation/pages/live_chat_page.dart)
- [private_audio_player.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/features/chat/presentation/widgets/private_audio_player.dart)
- [voice_memo_panel.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/features/chat/presentation/widgets/voice_memo_panel.dart)
- [notification_center_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/features/notification/presentation/pages/notification_center_page.dart)
- [main_prod.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/lib/main_prod.dart)
- [invalid_route_recovery_test.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/test/app/router/invalid_route_recovery_test.dart)
- [chat_room_page_test.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/test/features/chat/presentation/pages/chat_room_page_test.dart)
- [live_chat_page_test.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/test/features/chat/presentation/pages/live_chat_page_test.dart)
- [notification_center_page_test.dart](https://github.com/zcx369658780/EliteSync-v10/blob/576676421522b16d30693b0a261bb375c07880a5/apps/flutter_elitesync_module/test/features/notification/presentation/pages/notification_center_page_test.dart)

## 定向测试回执

| 项目 | 通过范围 |
| --- | --- |
| Production Flutter 5 项 | 用 `ELITESYNC_V2_PRODUCTION_RELEASE=true`，对 Router、LiveChat、旧 ChatRoom、通知中心执行 `--name Production`。运行真实 Widget 与导航，用虚构会话和本地替身覆盖 RTC 拒绝、语音无动作、消息文字和图片读取、提交。 |
| UI-S4 配置 Flutter 128 项 | 使用 Function 与 v10.1.14/15/17/18 既有定义。覆盖来电监听、语音录放权限、私有播放器、两种会话及通知中心。4 项属于 Production 的用例按配置跳过。两项旧首页路由测试的视觉 key 失配在独立的 R2 源码归档同配置复现，未改历史结果。 |
| PHP 9 项 95 断言 | `RegistrationAgreementGateTest.php`、`MessagingLiveGateFailClosedRouteTest.php`、`V1015MessagingTest.php`，PHP 8.5.3 / SQLite 内存。 |
| Dart 静态分析 | 修改文件无 error/warning。LiveChat 两项既有 info 位于原请求体和原手势控制逻辑。 |

## 真实合并 Manifest

Gradle 8.14 / AGP 8.11.1，运行实际工程的 `processReleaseManifestForPackage` 和 `processDebugManifestForPackage`。仅为合并复用既有 Flutter AAR 与缓存依赖，AAR SHA-256 `603df6d59c678f2ce81b5c6d502fd04f1c853b04cbe4663634349dada5e1193e`。因本机 Gradle 缺制品索引，使用隔离的缓存副本、历史只读 Maven 仓库及 44 个与 Gradle 缓存散列匹配的精确坐标，6 项文件名别名按原模块清单恢复。无依赖换版，无联网下载，无 Flutter AAR 或 APK 重建。生产的示例端点与 TLS 字段仅用于离线 Gradle 配置约束。

| 读回 | Production Release | UI-S4 QA Debug |
| --- | --- | --- |
| 应用身份 | `com.elitesync / 10.1.18 / 1011804` 本地参数夹具 | `com.elitesync.v2uis4qa / 10.1.18-v2-ui-s4-qa / 1011818` |
| 合并 XML SHA-256 | `3e49ff6851e9dd9bb4f02bc2abbb939262a63175b3084cd37413a61e16c5817e` | `202598abd980428bbc1768f583ae013147e8e533e342b2f77de5bab3c74efe51` |
| `RECORD_AUDIO` / `CAMERA` | 均不声明。原生录放和通话是本轮发现的对应权限使用链；聊天、资料头像、展示和社区的图片入口用相册选择。 | 均声明 |
| `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` | 保留现有声明，未扩大本轮地图与位置范围。 | 均声明 |
| 广泛存储权限 | 无 READ/WRITE/MANAGE_EXTERNAL_STORAGE、READ_MEDIA_IMAGES、READ_MEDIA_VIDEO、READ_MEDIA_AUDIO。 | 无上述权限。 |
| 调试与备份 | `debuggable`、`testOnly` 无声明，`allowBackup=false`，引用正式网络安全 XML。 | `debuggable=true`，`allowBackup=false`，Debug 网络资源归其构建。 |

合并原件保存在仓库外 `D:/EliteSync/development/v2-release-scope-local-20261129/manifest-evidence`。Manifest-only 模式命令限 `-PelitesyncV2ProductionRelease=true -PelitesyncV2ManifestAudit=true :app:processReleaseManifestForPackage`，限定任务图。实测携带该旗标请求 `:app:assembleRelease --dry-run` 失败，正常 Production 配置缺签名失败，混用 UI-S4 QA 失败。正式 APK 合并字节、签名及 Android 实际运行留待候选验证。
