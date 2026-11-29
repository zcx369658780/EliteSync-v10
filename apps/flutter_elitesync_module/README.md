# EliteSync Flutter 模块

本目录包含 EliteSync 的 Flutter 页面、应用路由、状态与业务接线。Android 集成入口见 [Android Host](../android/README.md)。

- [开发入口](lib/main_dev.dart)用于已配置的开发环境，[默认入口](lib/main.dart)委托给开发入口。
- [演示入口](lib/main_demo.dart)使用演示环境，[正式候选入口](lib/main_prod.dart)使用正式候选配置。具体运行参数依具名任务。
- [依赖定义](pubspec.yaml)、[依赖锁](pubspec.lock)、[业务代码](lib)和[测试](test)在此维护。
- 运行前查阅 [V2 工程状态](../../docs/workflow/ACTIVE_STATE.md)和 [Laravel 后端说明](../../services/backend-laravel/README.md)。
