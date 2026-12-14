# EliteSync · R1-04 最终 11 项与版本排序定向核验

2026-12-14 · R1_04_FINAL_FOLLOWUP_READY_FOR_ADVISOR_REVIEW

文案 11/11 已完成。排序核验有明确结论，QA_ORDERING_PARTIAL，存在 6 个可复现的 QA 分支异常，未修复。此次状态仅表示材料可复核。R1 待顾问与 Owner 最终接受，R2 未启动。Stable 保持 10.1.20 / 1012002，10.1.21 RELEASE_BLOCKED。

## 历史文案

按派发 cc6ccb815f00c3bc51a9e3be2741ffb1a42ffc6e 和既有历史记录核实。C041、C043、C044 收窄为发现等四页、通话播放、动态及媒体加载等当年已交付范围。C051 为保存提示及画像、星盘刷新。C055 为当年同城内容展示与排序。两项用精确版本映射，不改通用术语转换。C056 仅从用户历史隐藏。C057 对应 0.01.08，改为“优化登录输入、底部导航和页面切换体验。”C058 至 C061 分别对应匹配详情、聊天滚动和问卷进度、主动检查入口、按钮及出生地列表。

完整 64 项现为 55 IMPLEMENTED、6 HIDDEN_USER_ONLY、2 KEEP、1 QA_VERIFIED_PROD_NOT_RUN。旧 2 项暂缓与 8 项事实不足已按新批准的收窄范围处理。历史描述不代表当前已开放同城、实时语音或视频。原始 JSON blob 仍为 7fe1d653f4529a415c08dd36e847460b12904a3c。两种主题的 28 条原历史和 27 条新历史逐条核实可见范围、换行与顺序，未发现目标文字截断，抽查紫微、轻量问卷、路线和盘面限制展开。其余 53 项沿用前包，未重拍全部页面。

## 更新排序

原同名画面对应已安装 1012105、目标 1012106，合成响应 has_update=true。该例显示可更新合理。不能据它证明 QA 按码排序。

- 隔离 Android 直接加载真实版本中心。安装包和查询都为 com.elitesync.ux121qa / 10.1.21-ux-qa / 1012105。12 组合成响应均核对请求、返回值和屏幕，另有 4 组深色复核。QA 取来源与渠道后信任 has_update，未自行比较版本码。C064“测试数据源”只标来源。来源缺失或未知时均保留未确认。正常同码、同码异名及较低码配 false 均未提示更新。
- QA 的 6 个失败为 absent、invalid、equalTrue、aliasTrue、lowerTrue、higherFalse。缺码加 false 误称当前已是可用版本，非法码加 true 提示更新，同码同名、同码异名和低码加 true 误报，高码加 false 漏报。QA 定向 Widget 测试 6 PASS / 6 FAIL 与 Android 结果一致。Widget 带合成下载地址，更新时只点稍后。Android 无下载地址，只核对页面文字。
- 最小复现见 after/light/lowerTrue.trace 和同名 PNG。已装 1012105，返回 stable、database、同名 1012104、has_update=true，点击手动检查后出现“发现可用版本”。产品逻辑在 about_update_page.dart 的 sourceKnown、hasUpdate 分支，本次未改。建议另行授权后明确 QA 是否兼容旧服务。对有版本码的响应按可信整数排序，缺码、非法码、同码异名等身份矛盾时保留未知，避免错误下载提示。此次未调整任何更新、强更、最低版本或下载策略。
- 正式配置只用本地 Flutter Widget 合成安装身份和 example.invalid 响应。12/12 通过。校验通过后按整数码比较，同码异名、目标码缺失或非法、来源未知均未确认。另测无效安装码和原有同名 1012108 至 1012109 用例，均通过。未验证生产真实服务或正式 APK。
- version_order.csv 的 update 表示提示更新，current 表示未提示更新并显示当前可用，unknown 表示来源未确认。QA 同码异名配 false 以不误报更新为验收条件，正式分支该情形要求 unknown。测试中的异名仅用于身份冲突样例。

## 工程身份与限制

- 本地基线 2f04c642b6c44766dd1101eaa3ac05bff3fbb5fd，树 a135fca7a77c5cdfb8a05471ed67669868731c2c。
- 本地终点 00a6185027403056799fe8c4c95395dbe2349151，树 53b7578ee717c1feccf8dd3977e8148130e32f4c。仅版本中心历史展示和两份测试文件变化。QA 导出副本使用单独合成入口，版本中心源码与终点逐字节一致。
- 前包 APK SHA-256 为 c40b79c503376965e98cc6e3c43883bb02e7e83ebaab3cb8bd7f87df8dc11362。前图从上轮已核验原包复用。
- 新 Debug QA APK SHA-256 为 531b270a1b63f7e0eb0b1773f8038afc2c6713e756ac55c5c00bebe33c4ae28d，安装回读一致。QA 证书 9c3fc6b545c35a0033adfbebf6c010536a616464094caf2981321644762f4b09。沿用 QA 版本码，1080 × 2400 / 420 dpi。
- 相关回归 63 PASS，含原版本中心默认测试、文案矩阵和按对象分享，排除单列排序组。3 个变更文件静态分析无问题。新增排序组有 6 个 QA 失败，未将这些失败并入通过数。上轮历史 93 PASS / 1 FAIL、116 PASS / 2 FAIL、39 PASS、15 PASS 和静态 0 error / 0 warning / 1 info（exit 1）原样保留，未修旧断言。
- NOT_RUN 包括全量 R1 重测、正式 APK、生产、真实账号及日用手机、实际下载与安装更新、TLS、外部试用和投资人演示。未改服务端、数据、权限或算法。

## 本地补充包

Advisor-R1-04-FINAL-11-00a61850.zip，42 张版本中心截图，114 项文件摘要复验一致。SHA-256 为 9be46eeda97d30974dba3c72871ffcef48a17d5e164990770a4fae993145032e。报告内的 CSV、trace 和截图路径相对于该本地 ZIP。GitHub 只存去敏报告与状态。
