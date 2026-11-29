# SWAS 公网 IPv4 TLS 续期执行报告

任务 `V2-SWAS-IP-TLS-RENEWAL-20261129`，北京时间 2026-11-29。

**本次停止在 P0 维护账户认证。** 已登录阿里云 SWAS 控制台显示华东 2（上海）目标实例运行中。实例和公网 IPv4 均与私有 E04 一致。Owner 已打开同一实例的 Workbench，并从主机公钥得到 ED25519 和 RSA 指纹。两者逐算法与本机 `known_hosts` 精确匹配。当前状态为 `V2_SWAS_TLS_RENEWAL_BLOCKED`。

| 阶段 | 判定与证据 |
| --- | --- |
| P0 目标与主机身份 | PASS。控制台实例和地址匹配 E04，E04 文件 SHA-256 与既有索引一致。当前 Workbench 两条主机指纹与本机记录完全一致。第三条 ECDSA 缓存未用于连接。 |
| P0 本机密钥与连接 | 本机控制台所列密钥对应文件已存在。ACL 核查仅当前用户、系统及管理员有读取权限，无重解析点。直连采用已匹配的 ED25519 主机密钥、`StrictHostKeyChecking=yes`、禁用自动更新主机密钥、只使用具名本机密钥，尝试 1 次。 |
| P0 维护账户和 sudo | BLOCKED。Workbench 显示并已连接 `admin`，已有本机维护密钥直连该账户被拒绝（`Permission denied (publickey)`，退出 255）。未取得远程 shell；所需 sudo 权限和当前证书路径未通过验收。本机历史回执仅证明同一密钥曾用于既有特权账户，其当前授权待 Owner 核实。 |
| P1 当前证书和机制 | `NOT_RUN`。没有本轮线上证书握手或服务器端盘点。见证书回执。 |
| P2 至 P4 预演、续期、切换 | `NOT_RUN`。staging dry-run、签发、安装、`nginx -t` 及 reload 均为 0 次。 |
| P5 至 P6 外部与 Android 信任、自动化及回退 | `NOT_RUN`。Android 为 `ANDROID_SYSTEM_TRUST_PENDING`，详见机制报告。 |
| API 403 与 WSS 404 | 沿用上轮观察。新业务 GET 和 Upgrade 均 0 次，本轮根因仍 `UNKNOWN`。 |

续跑须确认与当前注册密钥匹配的现有维护账户，或指定现有 `admin` 的对应本机密钥。随后用已验证的主机密钥严格直连，确认具名维护权限，并在任何写入前盘点当前证书、有效期、引用路径和既有自动化。若当时已自动更新成功，验证现有证书并避免重复签发。Owner 控制台仅用于本轮身份取证。私有服务器资料留在 E04 与受控会话，GitHub 仅收录脱敏报告。 [历史诊断与边界](../swas-cutover-preparation-20261129/V2_SWAS_SERVICE_DIAGNOSTIC_REPORT.md) · [阿里云 SWAS 远程连接](https://help.aliyun.com/zh/simple-application-server/user-guide/connect-to-linux-server-remotely)

本轮进入时活动 Git 根 `D:/EliteSync/development/v2-cloud-r0-20261121`，origin `git@github.com:zcx369658780/EliteSync-v10.git`，分支 `codex/v2-function-completion-20261121`。本地及 GitHub 基线 commit `a7e56bfdd4e7a6fceec5e8b3b6263d0125fffd9c`、tree `265a99ded8f004d6c35b76932206598dff1eddce`，工作树和暂存区干净。固定产品源码 `576676421522b16d30693b0a261bb375c07880a5`、tree `18bed68a50976a0a9a5e1d7db6b49c8b6edcd1ec`。本次生产写入为 0，正式 APK `NOT_BUILT`，后端替换、APK 上传及版本激活 `NOT_AUTHORIZED`。

[证书回执](V2_SWAS_TLS_CERTIFICATE_RECEIPT.md) · [自动续期与回退](V2_SWAS_TLS_AUTO_RENEWAL_AND_ROLLBACK_REPORT.md)
