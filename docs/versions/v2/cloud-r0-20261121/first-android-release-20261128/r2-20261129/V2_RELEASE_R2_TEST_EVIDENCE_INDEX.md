# EliteSync V2 R2 测试与源码证据索引

待独立复审源码 `8c3c74b73d7ad6c6a8b8b59399d0175c9f082029`，tree `49b7b84da3a5d7f2934d66dc2219e3abf484ae2d`，父提交为 R1 文档 `8695f70326f3e2b4e612b9c223b50247b389805a`。本轮按本地工程范围交付，顾问可据以下本地固定提交比较完整差异。源码尚未同步至 GitHub。

```powershell
git show --stat 8c3c74b73d7ad6c6a8b8b59399d0175c9f082029
git diff 8695f70326f3e2b4e612b9c223b50247b389805a..8c3c74b73d7ad6c6a8b8b59399d0175c9f082029 -- apps services tools
```

| 领域 | 定向验证 | 对应源码或测试 |
| --- | --- | --- |
| Python 3.11 | 13 项通过。覆盖无副作用 Plan、逐动作确认、公网 IPv4/特殊地址、证据分端点、IP SAN 类型与错 IP、证书时效、下载指纹错误前置拒绝、文件 SHA、首发/暂停/修复恢复及邀请渠道工具隔离。远端、下载/TLS 握手均用 mock。 | [release_v2_android.py](../../../../../../tools/android-release/release_v2_android.py) · [test_release_v2_android.py](../../../../../../tools/android-release/test_release_v2_android.py) |
| Dart / Flutter | 3 项通过，具名 Production define；地址矩阵、QA bootstrap 拒绝、导航/design 入口。修改文件静态分析通过。 | [v2_product_build.dart](../../../../../../apps/flutter_elitesync_module/lib/app/config/v2_product_build.dart) · [v2_product_build_test.dart](../../../../../../apps/flutter_elitesync_module/test/v2_product_build_test.dart) |
| Gradle 8.14 | 使用实际 Gradle 校验函数与共享向量的离线脚本通过。真实 Android 工程 `:app:help` 四个具名配置用例均按预期拒绝：合法配置到达缺签名门禁，不同公网 IP、错误 IP SAN 和回环类地址各由自己的门禁拒绝。无 APK/AAR 构建任务。 | [build.gradle.kts](../../../../../../apps/android/app/build.gradle.kts) · [check_gradle_ipv4_policy.py](../../../../../../tools/android-release/check_gradle_ipv4_policy.py) · [ipv4-policy-fixtures.json](../../../../../../tools/android-release/ipv4-policy-fixtures.json) |
| PHP 8.5.3 / SQLite 内存 | 24 项、242 断言通过。涵盖下载 IPv4、暂存、首发批准、修订/摘要/活动版本阻断、无历史首发、普通激活、暂停、恢复、过往暂停审计误复用、DB 失效及旧配置回退关闭；辅以 Android development Web 回归。 | [AppReleaseUpsertCommand.php](../../../../../../services/backend-laravel/app/Console/Commands/AppReleaseUpsertCommand.php) · [AppVersionController.php](../../../../../../services/backend-laravel/app/Http/Controllers/Api/V1/AppVersionController.php) · [ReleaseManagement.php](../../../../../../services/backend-laravel/app/Services/Admin/ReleaseManagement.php) · [AppVersionApiTest.php](../../../../../../services/backend-laravel/tests/Feature/AppVersionApiTest.php) · [FormalReleaseLifecycleTest.php](../../../../../../services/backend-laravel/tests/Feature/FormalReleaseLifecycleTest.php) |

红测先确认 R1 的 IPv4 入口拒绝、PHP 普通首发无单独门禁与旧配置回退。PHP 补跑时为 Blade 提供隔离临时编译目录后，旧 Web 回归通过。Gradle、Dart、PHP、Python 共用 40 个地址格式向量（7 个允许、24 个特殊地址、9 个非规范形式）。证书 SAN 测试使用具名结构化收据，下载指纹测试使用模拟叶证书字节。

## 本地复验命令

```powershell
# 活动根目录
python -B -m unittest discover -s tools/android-release -p test_release_v2_android.py
python -B tools/android-release/check_gradle_ipv4_policy.py <已缓存Gradle8.14的可执行文件>
# apps/flutter_elitesync_module
flutter test --no-pub --dart-define=ELITESYNC_V2_PRODUCTION_RELEASE=true test/v2_product_build_test.dart
dart analyze lib/app/config/v2_product_build.dart test/v2_product_build_test.dart
# services/backend-laravel，APP_ENV=testing、DB_CONNECTION=sqlite、DB_DATABASE=:memory:
# VIEW_COMPILED_PATH 指向本机空的临时目录
php vendor/bin/phpunit tests/Feature/FormalReleaseLifecycleTest.php tests/Feature/AppVersionApiTest.php tests/Feature/V1008ReleaseTest.php
```

生产 API、WSS、证书、在线版本记录、真实制品及签名都未实测。MariaDB 锁竞争和并发首发/暂停/恢复须在目标 PHP 8.4 和隔离 MariaDB 上后续复测。 [主报告](V2_FIRST_ANDROID_RELEASE_READINESS_R2_REPORT.md)
