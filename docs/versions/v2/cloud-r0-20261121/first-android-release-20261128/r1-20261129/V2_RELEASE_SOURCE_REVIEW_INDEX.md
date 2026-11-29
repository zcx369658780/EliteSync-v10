# EliteSync V2 正式 Android 发布源码复审索引

顾问已接受打包设计及原报告列明的工程自测范围。新增源码的独立复核仍为 `ADVISOR_SOURCE_REVIEW_PENDING`。以下链接固定到提交。

| 身份 | Commit | Tree |
| --- | --- | --- |
| UI-S4 固定产品源码 | `0ca97a15c35e9730a3c1c68a03fbdc5c09afd0f9` | `8c1adbd7ee1b15a6b2c04565b6cc4b6da9cb125a` |
| 发布准备源码父提交 / 同步前开发分支 | `1a02568169440c6aebade435e7edc64a6b7b267f` | `5b82c3fa712fac0344115cc20cd1d722807c85c0` |
| 发布准备源码 | `30e8162acc9bc05ef0009d92544b67aa842bbc59` | `2ede724373034d9e1ea44688a4f9f3328e5e79b9` |
| 上一轮发布准备材料 | `0bbca542c9f760183aff7206e9ae59047a41da2a` | `9ba1a4cad35a48b12bd0eaa1a767efea717261db` |

开发分支从 `1a025681` 快进同步至 `0bbca542` 后，通过 Git fetch 回读 tip、tree、父链及关键 Blob，再由 GitHub 文件接口独立取下列 Blob ID。 [源码提交](https://github.com/zcx369658780/EliteSync-v10/commit/30e8162acc9bc05ef0009d92544b67aa842bbc59) · [UI-S4 至发布准备的完整差异](https://github.com/zcx369658780/EliteSync-v10/compare/0ca97a15c35e9730a3c1c68a03fbdc5c09afd0f9...30e8162acc9bc05ef0009d92544b67aa842bbc59) · [开发分支](https://github.com/zcx369658780/EliteSync-v10/tree/codex/v2-function-completion-20261121)

| 优先复审文件 | 远端 Blob ID |
| --- | --- |
| [build.gradle.kts](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/android/app/build.gradle.kts) | `f7f373f540438c63464cae56117e8ef367ed30ca` |
| [AndroidManifest.xml](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/android/app/src/main/AndroidManifest.xml) | `3fa5aadde8d6fca22df1baf3244cb03288ec7350` |
| [network_security_config.xml](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/android/app/src/main/res/xml/network_security_config.xml) | `6115950862363ee36769a4cc0323679f04e62e83` |
| [main_prod.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/main_prod.dart) | `b8952f0c4897171b09c4f89ae3858de4ef402670` |
| [v2_product_build.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/app/config/v2_product_build.dart) | `4142c12e5046383700a400c37e761b716f28f775` |
| [v2_product_build_test.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/test/v2_product_build_test.dart) | `7ad54f51de74bf7d2ad7afe6cbb08425f10aa1be` |
| [release_v2_android.py](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/tools/android-release/release_v2_android.py) | `b10a20ee2ae41653fbf869972697f039f28887ea` |
| [test_release_v2_android.py](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/tools/android-release/test_release_v2_android.py) | `1fd29f82941536352aba1e87a147fff2c0cd8429` |
| [ReleaseManagement.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/app/Services/Admin/ReleaseManagement.php) | `6c016b481e40db2d36819144ccbbf6152b29fb20` |
| [AppReleaseUpsertCommand.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/app/Console/Commands/AppReleaseUpsertCommand.php) | `a6fe306754ee7d4dfee08fa8ea2135bdc85679ec` |
| [AppVersionController.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/app/Http/Controllers/Api/V1/AppVersionController.php) | `2ccf13bf18c6dd9cb857443b4df1bffa1910f48c` |
| [FormalReleaseLifecycleTest.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/tests/Feature/FormalReleaseLifecycleTest.php) | `ffd88511e3dc281f439df18483411b7be2ea67b2` |
| [V1008ReleaseTest.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/tests/Feature/V1008ReleaseTest.php) | `9b86874fbf5e81b12cb71c03784ba0b03935e7fe` |
| [AppVersionApiTest.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/tests/Feature/AppVersionApiTest.php) | `5fc1ae8a510b889fa4c7f86f88cf8030e32d9e06` |

Manifest 与主网络安全 XML 在此区间未改。另核对 [Debug Manifest](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/android/app/src/debug/AndroidManifest.xml) 和 [Debug 网络覆盖](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/android/app/src/debug/res/xml/network_security_config.xml)。QA 的本地 TLS 信任和测试入口只允许进入各自 Debug 路径。

## 产品、发布、测试文件变更清单

范围为 UI-S4 固定产品源码至发布准备源码，以 `apps/`、`services/`、`tools/` 为准。全量比较另含 UI-S4 报告、矩阵及流程文档。

- M [apps/android/app/build.gradle.kts](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/android/app/build.gradle.kts)
- M [apps/android/app/proguard-rules.pro](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/android/app/proguard-rules.pro)
- M [apps/android/app/src/main/java/com/elitesync/MainActivity.kt](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/android/app/src/main/java/com/elitesync/MainActivity.kt)
- M [apps/android/app/src/main/java/com/elitesync/network/ApiClient.kt](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/android/app/src/main/java/com/elitesync/network/ApiClient.kt)
- M [apps/android/app/src/main/java/com/elitesync/network/ApiService.kt](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/android/app/src/main/java/com/elitesync/network/ApiService.kt)
- M [apps/flutter_elitesync_module/lib/app/config/chat_socket_endpoint.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/app/config/chat_socket_endpoint.dart)
- A [apps/flutter_elitesync_module/lib/app/config/v2_product_build.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/app/config/v2_product_build.dart)
- M [apps/flutter_elitesync_module/lib/app/router/app_router.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/app/router/app_router.dart)
- M [apps/flutter_elitesync_module/lib/app/router/app_shell.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/app/router/app_shell.dart)
- M [apps/flutter_elitesync_module/lib/core/network/api_transport_policy.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/core/network/api_transport_policy.dart)
- M [apps/flutter_elitesync_module/lib/design_system/components/layout/ui_s3_canvas.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/design_system/components/layout/ui_s3_canvas.dart)
- M [apps/flutter_elitesync_module/lib/features/chat/presentation/pages/live_conversation_list_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/features/chat/presentation/pages/live_conversation_list_page.dart)
- M [apps/flutter_elitesync_module/lib/features/home/presentation/pages/home_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/features/home/presentation/pages/home_page.dart)
- M [apps/flutter_elitesync_module/lib/features/lifestyle_discovery/lifestyle_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/features/lifestyle_discovery/lifestyle_page.dart)
- M [apps/flutter_elitesync_module/lib/features/me/presentation/pages/account_status_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/features/me/presentation/pages/account_status_page.dart)
- M [apps/flutter_elitesync_module/lib/features/me/presentation/pages/me_landing_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/features/me/presentation/pages/me_landing_page.dart)
- M [apps/flutter_elitesync_module/lib/features/me/presentation/pages/me_purpose_pages.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/features/me/presentation/pages/me_purpose_pages.dart)
- M [apps/flutter_elitesync_module/lib/features/profile/presentation/pages/about_update_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/features/profile/presentation/pages/about_update_page.dart)
- M [apps/flutter_elitesync_module/lib/features/progress/presentation/pages/progress_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/features/progress/presentation/pages/progress_page.dart)
- M [apps/flutter_elitesync_module/lib/features/slow_dating_v1012/slow_dating_journey_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/features/slow_dating_v1012/slow_dating_journey_page.dart)
- M [apps/flutter_elitesync_module/lib/features/user_automation/user_state_page.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/features/user_automation/user_state_page.dart)
- M [apps/flutter_elitesync_module/lib/main_prod.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/lib/main_prod.dart)
- A [apps/flutter_elitesync_module/test/v2_product_build_test.dart](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/apps/flutter_elitesync_module/test/v2_product_build_test.dart)
- M [services/backend-laravel/app/Console/Commands/AppReleaseUpsertCommand.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/app/Console/Commands/AppReleaseUpsertCommand.php)
- M [services/backend-laravel/app/Http/Controllers/Api/V1/AppVersionController.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/app/Http/Controllers/Api/V1/AppVersionController.php)
- M [services/backend-laravel/app/Services/Admin/ReleaseManagement.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/app/Services/Admin/ReleaseManagement.php)
- M [services/backend-laravel/tests/Feature/AppVersionApiTest.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/tests/Feature/AppVersionApiTest.php)
- A [services/backend-laravel/tests/Feature/FormalReleaseLifecycleTest.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/tests/Feature/FormalReleaseLifecycleTest.php)
- M [services/backend-laravel/tests/Feature/V1008ReleaseTest.php](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/services/backend-laravel/tests/Feature/V1008ReleaseTest.php)
- A [tools/android-release/release_v2_android.py](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/tools/android-release/release_v2_android.py)
- A [tools/android-release/test_release_v2_android.py](https://github.com/zcx369658780/EliteSync-v10/blob/30e8162acc9bc05ef0009d92544b67aa842bbc59/tools/android-release/test_release_v2_android.py)

## 请顾问核对的三项

1. Production Release 的独立 variant、签名和系统 TLS 门禁。重点核对原生/Dart API 与 WSS、UI-S4 产品与视觉选择、更新渠道，以及 QA 登录引导和合成配置是否真正从 Release 构建排除。正式 APK 字节与运行同样留待实测。
2. 只读 Plan、独立 Upload/Stage/Activate/Rollback、Server 信任与摘要边界，以及失败、并发和首次变更签名时的恢复约束。关注首次激活必须有同签名活动基线、公开版本接口与内部体验分发权限。
3. Laravel 正式通道验证及事务审计，既有开发渠道及版本接口兼容性。上一轮为 PHP 8.5.3 / SQLite 20 项、157 断言，Dart 3 项，Python 5 项及具名 Gradle/QA 负测。目标 PHP/MariaDB、正向构建和实际设备验证待做。 [上一轮报告](../V2_FIRST_ANDROID_RELEASE_READINESS_REPORT.md)
