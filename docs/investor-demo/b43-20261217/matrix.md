# B4.3 功能矩阵 · 2026-12-17

版本、签名与环境统一见[工程回执](README.md)。以下为本表场景和页面编号。A 为指定真机，D 为辅助模拟器，B 为预检模拟器账号，C 为拒绝对照。除预检外均指同一最终 APK。真机安装阻断后各行仅记录待验步骤与辅助端观察。证据名见[实屏索引](screens.md)，业务状态见[服务回读](readback.json)。

| 功能 / 页面 | 操作与预期 | 真机 A | 辅助端或服务实测 |
|---|---|---|---|
| F01 / 安装 | 核对绑定，安装独立包并核摘要 | BLOCKED | PASS 模拟器已核包。真机安装受限，恢复条件见回执 |
| F02 / 注册 | 验证一次性邀请、主动同意、密码登录 | NOT_RUN | PASS D 正常入口注册 201，登录 200，协议关联有效 |
| F03 / 引导 | 首次进入并跳过 | NOT_RUN | PASS_WITH_LIMITATION 预检 C 已跳过，D 沿用设备状态 |
| F04 / 账号 | 退出、重登、切换后核对隔离 | NOT_RUN | PASS_WITH_LIMITATION D 退出重登，跨账号切换仅预检 |
| F05 / 问卷 | 中断后重入、提交完整答案 | NOT_RUN | PASS Dresume、Dqcomplete，第 2 题恢复，20 题提交 200 |
| F06 / 匹配准备 | 确认资料、回答五场景、查看审核 | NOT_RUN | PASS Dlife、DserviceBack，五项准备完成 |
| F07 / 个人中心与设置 | 打开资料、设置、隐私范围 | NOT_RUN | PASS_WITH_LIMITATION Dprivacy，核对入口，未测非空头像 |
| F08 / 展示草稿 | 默认关闭，手动选候选、送审并发布 | NOT_RUN | PASS blocked 为 B 预检失败，Dprivate、Dscope、Dpub 为修复后结果 |
| F09 / 访问范围 | 未获权者不应读到展示 | NOT_RUN | PASS B、C 跨读均 404，未核已匹配路径 |
| F10 / 首页与通知 | 刷新待办、通知、历史，查看偏好 | NOT_RUN | PASS_WITH_LIMITATION Dtodo、Dprefs，站内空态及开关可见，未发系统通知 |
| F11 / 报名揭晓 | 双方报名、拒绝对照、按计划执行与揭晓 | NOT_RUN | NOT_RUN 无轮次，C 仅核拒绝状态 |
| F12 / 候选详情 | 回应前核公开内容及私有字段 | NOT_RUN | NOT_RUN 无提案 |
| F13 / 回应与联系 | 单方回应、双方回应、分辨联系好友与正式关系 | NOT_RUN | NOT_RUN |
| F14 / 聊天许可 | 仅联系与愿意聊天分开选择，再补同意 | NOT_RUN | NOT_RUN |
| F15 / 聊天历史 | 中文双向收发、已读、断线与历史一致 | NOT_RUN | NOT_RUN |
| F16 / 关系理解 | 未授权、单方邀请、双方授权及其他用途 | NOT_RUN | NOT_RUN |
| F17 / 生活方式比较 | 查看共同点、差异和交流建议 | NOT_RUN | NOT_RUN |
| F18 / 撤回比较 | D 撤回，A 收起，旧票据失效，聊天保留 | NOT_RUN | NOT_RUN |
| F19 / 撤销聊天 | 原页收起、拒绝读写、保留联系，核 A 入口与反馈 | NOT_RUN | NOT_RUN 仅专项测试 |
| F20 / 恢复 | 离线重试、返回栈、重登、服务停启查终态 | NOT_RUN | PASS_WITH_LIMITATION Doffline、DserviceBack、readiness，仅准备阶段 |
| F21 / 回执丢失 | 核对已提交结果与重试幂等性 | NOT_RUN | NOT_RUN |
| F22 / 出生资料 | 保存合成输入，重读确认版本 | NOT_RUN | PASS_WITH_LIMITATION 503 后补齐依赖、补全输入，版本 2 回读成功 |
| F23 / 八字 | 打开合成四柱 | NOT_RUN | PASS_WITH_LIMITATION 可见，含推算日期的原图留本机 |
| F24 / 紫微 | 切换并查看宫位 | NOT_RUN | PASS_WITH_LIMITATION DpurpleOK，独立核验待完成 |
| F25 / 西占 | 切换查看盘面 | NOT_RUN | PASS_WITH_LIMITATION DwestOK，独立核验待完成 |
| F26 / 搭子 | 打开列表与发现页 | NOT_RUN | PASS_WITH_LIMITATION 仅空状态 |
| F27 / 社区动态 | 发布仅自己可见内容，核跨读 | NOT_RUN | PASS D 发布 201，SELF，B、C 不可见 |
| F28 / 作品与好友动态 | 查看作品、好友范围与可用操作 | NOT_RUN | NOT_RUN 尚无好友正例 |
| F29 / 评论 | 核对评论策略与可用入口 | NOT_RUN | PASS_WITH_LIMITATION 本条 OFF，仅核关闭状态 |
| F30 / 真机适配 | 字号、键盘、滚动、底栏、返回和主按钮 | NOT_RUN | NOT_RUN 模拟器不能判定真机 |
| F31 / 未开放范围 | OS Push、真实资料、完整双人命盘、生产及公众注册 | INTENTIONALLY_UNAVAILABLE | INTENTIONALLY_UNAVAILABLE 当前未开放 |
| F32 / 遥测 | 记录内部事件校验 | NOT_RUN | FAIL event_name 422，保留原限制 |
