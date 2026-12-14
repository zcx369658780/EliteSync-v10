# R2 界面和核心功能复核

2026-12-15 · LOCAL_QA_PARTIAL · 等待 GPT 顾问复核和 Owner 最终接受

[总报告](r2_functional_regression_report.md) · [注册调查](r2_registration_investigation.md) · [逐项结果](r2_core_function_regression.csv) · [缺陷与观察](r2_regression_defects.csv) · [界面、读屏与测试](r2_final_ui_closeout_report.md) · [批准表](r2_owner_accepted_copy_direction_candidates.csv) · [截图清单](screenshot_manifest.csv) · [公开文件校验](SHA256SUMS.txt)

公众注册保持关闭。同事具体原因待核。注册读取问题已在隔离 QA 修复。问卷草稿读取与提交失败时的提示仍待改进。优先复核下列实拍。

|关闭状态|读取失败|手动重试|
|---|---|---|
|![关闭](images/light-1-03-retryClosed.png)|![读取失败](images/light-1-04-refused.png)|![重试](images/light-1-05-refresh.png)|

|提交失败|重试后返回准备页|模拟撤销确认|
|---|---|---|
|![问卷](images/light-1-48-rejected.png)|![准备页](images/light-1-49-retry.png)|![退出](images/light-1-53-confirmed.png)|

|密集盘深色|浅色 2 倍|版本历史 2 倍|
|---|---|---|
|![深色盘](images/dark-1-wheel_01.png)|![浅色盘](images/light-2.0-wheel_01.png)|![版本历史](images/dark-2.0-history_01.png)|

其余选图见 [images](images)。公开索引中的 file 为此目录相对路径，path 对应本地完整索引。受保护源码、APK、完整截图、读屏合成表单和原始日志保留本地。完整本地清单 SHA-256 为 d2f905d9d8f94d3c38e69467b65c8842fbb941efe992906adb71f020038aa5d0。
