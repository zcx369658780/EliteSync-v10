# 10.1.20 正式包原图复核

供网页 GPT 产品顾问独立查看。六张原始 PNG 均来自拍摄于 2026-12-04 维护窗口的专用 API 36 模拟器。客户端为 `com.elitesync / 10.1.20 / 1012000`，APK SHA-256 为 `5323f72c4b6a1f30cd4ce9df0b8407fd9765fae5bf52aa2df0fefb12f8998aeb`，源码为 `e3e445905452b619f7f0cb82770cd3015c5b2d42`。取证经公网 HTTPS 指向维护窗口的独立合成环境。 [运行及授权证据](../relationship-understanding-r4-f2-r2-maintenance-window-01-20261204/R4_F2_R2_MAINTENANCE_WINDOW_01_REPORT.md)

| 原图 | 复核内容 | PNG SHA-256 |
| --- | --- | --- |
| [1012000-invited-review-entry.png](1012000-invited-review-entry.png) | 受邀账号实际打开理想匹配画像 | `d35a1790b3405c69b2f3ccce73443c31844e1d8ea209cd8b4f56acd026cb0d93` |
| [1012000-composite-portrait.png](1012000-composite-portrait.png) | 综合画像和西方星盘同源选择 | `7f5702e25a1ec232ea5301c74271e3e435f569dd0398864bca8fd8dc5e5ab181` |
| [1012000-same-subject-bazi.png](1012000-same-subject-bazi.png) | 同一合成候选的八字双盘和规则分项 | `7d6fac045052981dc7b67c58fd79b7b71477069e22c3d8daac85190f4be792a6` |
| [1012000-blind-review.png](1012000-blind-review.png) | 独立编号盲评和确认解盲入口 | `67d0c835e35710bdce14b164ca1526484ed0cf1ea1f59907b6cbc580d5f46b6c` |
| [1012000-actual-overview-while-portrait-expanded.png](1012000-actual-overview-while-portrait-expanded.png) | 八字结果展开后进入 Android 最近任务 | `29ebd901667bb14bbd81dfbb831ade127086cffb1d14c95a53249b1d6fb27434` |
| [1012000-ordinary-account-no-review.png](1012000-ordinary-account-no-review.png) | 切换普通合成账号后的界面 | `2e390f77c79e7cceffe426e447ca845f61aac3fcaf6f5122075656c257e06c71` |

2026-12-04，网页 GPT 顾问在固定提交 8fa5940560d0769a82f90629cb95f65009f98cbc 独立查看并接受上列六张 PNG 的可见范围。完整画面门禁为 **ADVISOR_VISUAL_REVIEW_PARTIAL_ACCEPTED**。 [R4-F3 执行记录](R4_F3_RELEASE_REPORT.md)

## 2026-12-04 R4-F3 正式评审门禁补图

下列原图取证于北京时间 19:11–19:12。APK、客户端源码及签名与首组一致。专用 API 36 模拟器实际登录正式评审形态的合成测试账号，后端为 R4-F3 固定镜像，源码 67ee22e5d73e69e04a8107798e9b4201bdde892e，本机 OCI manifest sha256:1c8d65909210b52474223a9b34cf7f46398693a5720ce95996fcfd06bceb8cdf。数据、会话和评审授权都在独立 MariaDB。Android 沿用正式 IP SAN 信任链，通过私有回环连接隔离后端，取证期间正式公网路由照常服务。撤权由同一隔离后端执行。

| 原图 | 复核内容 | PNG SHA-256 |
| --- | --- | --- |
| [1012000-ziwei-twelve-palaces.png](1012000-ziwei-twelve-palaces.png) | 合成参考甲完整紫微十二宫，命宫、身宫、星曜和方位 | `5d58c1dbcb4279f3e19c42777e3222fb79c80d7d9aea37bffb2ccaf0817b312f` |
| [1012000-ziwei-candidate-twelve-palaces.png](1012000-ziwei-candidate-twelve-palaces.png) | 同一画像所选合成对象的完整紫微十二宫 | `a881d143c930284867608af0f78640144c3d4e269fbc13f76f00131dcef41465` |
| [1012000-ziwei-palace-detail.png](1012000-ziwei-palace-detail.png) | 点选夫妻宫后显示宫干支、星曜、辅星及实际规则触发依据 | `476c85e8976f72ecc9883e0bf0762548d5316172a5e45cba9fe406052d1529ce` |
| [1012000-western-double-wheel.png](1012000-western-double-wheel.png) | 同一画像内完整西占双层盘，蓝橙两盘全图 | `c7453af2fe6574188b8bd44154531778461db688561043660b5ed00644175d4b` |
| [1012000-server-revocation.png](1012000-server-revocation.png) | 服务端撤销授权后，原页清除盘面及规则结果 | `54d86015fd2b04e891a99251cabb99d4d5d0141a8eaabe7fea17bde06a5d68c9` |

顾问在固定提交 8af34c9e5a88cb47febc18a003b4d2d19a0c86d2 独立查看并接受以上五张补图，累计接受 11 张公开原图。状态为 **ADVISOR_VISUAL_REVIEW_11_OF_11_AVAILABLE_ACCEPTED / SUPPLEMENTARY_CHART_REVIEW_ACCEPTED / PRIVATE_CONFIRMED_ANSWER_REVIEW_PENDING / NO_APK_REBUILD_REQUESTED**。仅余原维护窗口的 1012000-confirmed-answer.png 待 Owner 从本机受限证据区私下提供给顾问。
