# EliteSync 项目规则入口 V2.0

自 2026-11-29 起遵守[项目运行规则 V2.0](docs/workflow/PROJECT_OPERATING_RULES_V2.md)及后续具名 Owner 决定。开工前核对本机工程根、remote、分支、HEAD、工作区和暂存区，读 [ACTIVE_STATE](docs/workflow/ACTIVE_STATE.md)、[CURRENT_WORKFLOW](docs/workflow/CURRENT_WORKFLOW.md)和本轮具名授权。

- **Owner** 决定产品方向、优先级、重大取舍、最终接受和下一阶段授权。真实设备、数据、供应商、费用、生产、签名、发布及不可逆操作按具名授权执行。
- **本地 Codex** 负责工程方案、实现、调试、定向测试、构建、工程自验、依赖与许可证、常规 Git 和交付材料。普通工程事项在已授权范围内自主执行。
- **网页 GPT 产品顾问** 提供产品方向、用户流程、视觉及交互设计建议。代码设计、实现、审查、测试与工程验收由本地 Codex 负责，产品接受由 Owner 决定。
- **成熟组件优先**。通用能力先调查官方与成熟开源组件，优先试用兼容方案。确需自研时记录候选与原因。匹配、关系、同意、隐私、受众、数据权利、安全及玄学计算语义由 EliteSync 保持。
- **Laravel 长期保留**。重构期间保留现有 GitHub 后端源码及必要材料。成熟组件替换、必要联调和 Owner 接受完成后才更新同一稳定版本的 Flutter、Android Host 和 Laravel 配套备份。
- 保全未提交成果、暂存区、独立工作树、既有验收标准和原始证据。现行隐私、安全、FD02、UAC、G2/APK/ADB 及具名预算仍按原决定执行。UAC 仍须 Owner 当场确认“我在”并具名授权。公开 GitHub 只同步可公开材料。

- **Android 模拟器**。每次测试使用本机默认 AVD 冷启动，禁用加载和保存快照。测试结束不留存额外虚拟磁盘镜像或 RAM 快照。见[运行规则 §7.3](docs/workflow/PROJECT_OPERATING_RULES_V2.md#73-执行与交付)。

## Flutter / Android 界面工作

本项目长期启用已安装的 `ui-ux-pro-max` 技能。涉及 Flutter 或 Android 的界面设计、实现或体验复核时，先读取该技能的 `SKILL.md`，按实际问题查询 Flutter 指南。采用最新 Owner 决定以及本项目现行视觉、交互、可访问性与隐私规范。技能建议用于补充设计与自验。

Flutter / Android 的现有产品流程审查启用 `product-design:audit`。按实际运行界面采证，逐步记录入口、反馈、失败恢复及可访问性风险，并给出优化优先级。仅审查任务保留当前产品代码和构建。
