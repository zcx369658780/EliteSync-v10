# R4-F2-R1 10.1.20 正式发布准备度

2026-12-04，北京时间。Owner 带阻断接受 F1 本机集成，确认正式候选 10.1.20 / 1012000，授权阿里云只读核查和临时隔离建设、本机正式签名、专用模拟器同签名升级及前向恢复、远程合成评审与匹配验收。生产切换及最终发布另依 Owner 决定。 [F1/F2 基线](https://github.com/zcx369658780/EliteSync-v10/commit/1dfacf1cb35df61359c94e4bfded82f43a35d78f)

**R4_F2_R1_PARTIAL / LOCAL_SIGNED_APKS_VERIFIED / OFFLINE_UPGRADE_AND_RECOVERY_PASS / REMOTE_ENVIRONMENT_BLOCKED / OWNER_RELEASE_AUTHORIZATION_PENDING**

## 阿里云与 TLS

- 12:38:50 只读盘点为 2 vCPU、总内存 1,613 MiB、可用内存 270 MiB、无 swap。随后三次采样约 265–277 MiB，磁盘 20 GiB 可用。生产 Laravel、队列、WSS、边缘和 MariaDB 健康或在运行。Beta 仍有自己独立的 MariaDB、Laravel、队列和媒体卷。已有数据库及卷继续按各自业务用途保护。
- 以现行同类容器限额为参照，独立 Laravel、WSS、Worker、边缘和 MariaDB 合计约 528 MiB 限额。预留宿主波动和命盘计算空间后，规划约 750 MiB 可用内存作为重新评估的起点，仍需并发实测。现有公网 443 已由 stable 使用，正式包继续采用同一具名 IPv4、443 与 IP SAN。另需可用的独立验收入口。阿里云安全组控制面读回为 UNKNOWN，主机 UFW 未启用，已核对实际监听。
- 远程临时环境 **BLOCKED / NOT_RUN**。资源与隔离入口条件均待解决。没有在阿里云创建临时实例、修改生产库或使用 Beta 库。远程迁移、Android 公网联调、完整 Laravel Worker 实际轮次、容量和后端回退随之未运行。
- 公网 stable 12:40 回读为 HTTPS 200，10.1.18 / 1011804，无强更、同版无更新，注册协议 `available=false`。生产配置和源码读回仍使用 `questionnaire_bilateral_v1017`，生产 WSS 容器健康。匿名 TLS Upgrade 返回 502，同一请求的正式边缘日志记录上游提前关闭。正式候选的 Android TLS 及授权 WSS 连接仍为 NOT_RUN。
- 当前公网证书 IP SAN 和标准信任校验通过，TLS 1.3，有效至 12 月 10 日 09:18:08。此前 12 月 4 日 21:28 的未换证条件不成立。当前 certbot 定时器仍启用，最近一次服务退出码 1，日志有续期失败记录。自动续期可靠性待 TLS 专项确认。

## 本机后端制品

- Android Host 和 Flutter 仍来自 `e3e445905452b619f7f0cb82770cd3015c5b2d42`。本轮 Laravel 接续为 `eea711e9cb7860d91dadb81e11cf23b8ad59c54d`，Laravel tree `62a01f07ab34d64a076fbfe0c99ccc7c5840e582`。客户端树与 F1 相同。固定求解器与 `21ec3938a7f8443f43d60a70eaada680d5040c1e` 一致。
- 已在本机无网络构建运行镜像 `sha256:415d0aa264d529d134171fad2e531df8cf7b8c41d1e66caba70b680326eea88b`。镜像归档 SHA-256 为 `0d013eb231a252c9d68964b76979d9b6e2fea054688b6c651944b71bac0f0302`。复用 Laravel 13.39.0、PHP 8.4 工具链、MariaDB 10.11、Python 3.11、Node 22.23.5、Skyfield 1.55 和锁定的 lunar-php 1.4.7、iztro 2.5.8。NetworkX 3.5 在镜像内验证。DE440s 和合成池按 F1 固定摘要另行只读挂载。远程部署时仍需核对实际依赖、历法配置、合成池及 8 项增量迁移。 [依赖与固定素材](https://github.com/zcx369658780/EliteSync-v10/blob/1dfacf1cb35df61359c94e4bfded82f43a35d78f/docs/evidence/relationship-understanding-r4-f1-f2-20261204/R4_F1_F2_REPORT.md)
- 新策略启用开关默认关闭。启用条件包含生产运行环境、冻结版本、具名审批引用、匹配执行授权、有效摘要密钥，以及数据库主机、数据库名、认证账号和实际 server ID 一致。执行前校验固定求解器及 NetworkX 3.5。原合成数据库身份门禁仍独立有效。批准身份加入冻结指纹，策略版本随轮次账本保留。
- 本机隔离 MariaDB 完成 106 项空库迁移。默认贪心、配置缺失、错误版本、错配数据库或混用 QA 开关的行为均已验证。依赖错误时账本失败、写入 0 对，显式重试完成无候选结案。实际本机镜像再次验证租约过期、旧执行者被拒、Worker 显式重试及已提交任务不可重领。正式形态的测试库仅含合成资料，本轮正样本全旅程仍以 F1 本机原冻结环境为限。
- 生产正样本还有独立业务门禁。当前 `TrustedIdentityService::participationAllowed` 只有隔离测试凭据路径，普通生产账号的真实参与凭据发行仍未开启。批准策略配置本身不会开放生产匹配。这项缺口和远程完整轮次均待独立闭合。

## 正式签名、同签名升级和隐私

两份实际 APK 通过发行包身份、签名、版本、ARM64、明文和备份策略审计。正式候选的合成盲评案例和答案由服务端按权限提供。签名证书 SHA-256 为 `57c27d5cb722e0f6d05965a9e61b35988c1b084d1b2999fd46812e0dcc1b2dd4`，与 stable 一致。首次因校验工具生成 Python 缓存而中止的签名已修复，第二次本机签名通过。

| 制品 | 构建源码 | APK SHA-256 |
| --- | --- | --- |
| stable 10.1.18 / 1011804 | `edd6a299462682ee72ca1b51e734e100272fcbae` | `70f3642d23ba926929a38bac498f533ee4da890ae4938b5eadc2b655cf97ff88` |
| 正式候选 10.1.20 / 1012000 | `e3e445905452b619f7f0cb82770cd3015c5b2d42` | `5323f72c4b6a1f30cd4ce9df0b8407fd9765fae5bf52aa2df0fefb12f8998aeb` |
| 专用恢复演练 10.1.20a / 1012001 | `edd6a299462682ee72ca1b51e734e100272fcbae` | `c516450a1bf60f2e625b629f5287871136f0c0388a27d36ad9a255694eca1fb6` |

- **PASS，限 API 36 专用模拟器离线安装及启动**。同一 `com.elitesync` 实际完成 1011804 → 1012000 → 1012001 两次同签名覆盖安装。两次均保留 Android 应用 ID、首次安装时间和应用语言设置，覆盖后应用均能启动。恢复包按 stable 源码构建，用于专用模拟器演练。 [原图及摘要](SCREENSHOT_MANIFEST.md)
- **NOT_RUN**。带登录状态、业务资料及聊天缓存的升级与恢复，正式包活跃命盘的最近任务保护、远程 Android HTTPS/WSS 及 API 26–35 实机行为仍待隔离联调。离线演练使用访客状态。正式制品与恢复包均留本机。

## 恢复与发布停点

- 远程验收需同时满足独立数据和独立网络。先确认满足实测余量的已存在计算资源和可独立使用的 IPv4、443、IP SAN。确认后从固定镜像开空库，绑定单独账号、媒体卷、队列和任务账本。然后完成合成评审、完整匹配轮次、故障、容量和正式候选远程 Android 验收。涉及额外费用或改变现行入口时由 Owner 独立决策。
- 生产切换前固定数据库与私有媒体配对备份、镜像、依赖、策略和任务账本。暂停新轮次，等待在途轮次提交或按租约收口。验 8 项迁移与旧镜像的读写兼容后，再按批准窗口逐项打开。异常时先暂停 Worker 和更新渠道，保留新写入和媒体，后续轮次回退贪心；已提交候选保持账本终态。前向恢复 APK 单独留本机演练。
- 发布矩阵目前为 A 合成远程评审 **BLOCKED**，B 真实本人画像 **BLOCKED**，C 真实双人报告 **BLOCKED**，D ES-MATCH-V1 生产启用 **BLOCKED**，E 全量内测及注册 **BLOCKED**。待批准项目为生产部署和迁移、策略激活、APK 上传发布、实际受邀账号、真实本人资料、继续关闭的功能与正式变更窗口。R4-E1 四组盲评、独立答案与意见表保留原身份。 [R4-E1 评审材料](https://github.com/zcx369658780/EliteSync-v10/commit/c2af80bcea2c6b2bd3efa6b4589d9d5e449920e8)
- 10.1.19 历史 RELEASE_BLOCKED_PARTIAL，Stable 保持 10.1.18 / 1011804，公众注册关闭，Issue #16 OPEN。正式设备未覆盖，正式后端及生产数据未改动。 [Issue #16](https://github.com/zcx369658780/EliteSync-v10/issues/16)
