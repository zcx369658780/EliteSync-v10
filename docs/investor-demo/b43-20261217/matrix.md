# 功能与双端验收矩阵

每行共用[工程报告](README.md)的 APK、签名、源码和环境。编号为本表页面场景号。A 为真机，D 为辅助端，B 和 C 为预检和负对照。默认列出真机实测，双端项明确列出双方，服务对照不代替真机。末列英文名对应[实屏](screens.md)中的场景后缀，另见[服务时间线](readback.json)。

PASS 22，PASS_WITH_LIMITATION 12，INTENTIONALLY_UNAVAILABLE 2，FAIL 1，NOT_RUN 1。

| 编号 | 页面 | 操作与预期 | 结论 | 实际结果与证据 |
|---|---|---|---|---|
| F01 / P01 | 安装 | 核绑定与摘要后安装独立包 | PASS | Owner 确认后安装成功，应用冷启，既有包未变。Entry |
| F02 / P02 | 受邀注册 | 验证邀请、主动勾选协议、完成注册 | PASS | A 和 D 各一次注册 201，四账号协议均与已用邀请关联。Agree |
| F03 / P03 | 首次引导 | 首次登录跳过，进入首页 | PASS | A 可跳过，D 沿用模拟器首次状态。Guide |
| F04 / P04 | 账号切换 | 双方退出重登，A 切 B 再切回 | PASS | B 未报名，A 和 D 的联系保留，聊天撤销。Logout、Relog、SwitchMatch、BackA |
| F05 / P05 | 问卷 | 第 1 题退出后恢复并提交 | PASS | 两端从第 2 题继续，20 题完整提交。Resume、Q20 |
| F06 / P06 | 匹配资料 | 编辑、核对、确认、受控签发审核 | PASS | 输入法小写转数字，提交前改大写，两端保存城市均为 shanghai，未获正式资格。Confirm |
| F07 / P07 | 生活方式 | 分别选择五场景并确认 | PASS | 居家等四项相同，旅行不同。LifeDone、Dlife |
| F08 / P08 | 个人中心 | 打开编辑页、查看设置和隐私 | PASS_WITH_LIMITATION | 可见昵称、头像空态及资料入口，未访问相册。Settings、Privacy |
| F09 / P09 | 展示与发布 | 确认默认关闭，手选候选、送审、发布 | PASS | 预检拒存已修。A 与 D 均只发布至演示候选。Default、Scope、Pending、Pub |
| F10 / P10 | 报名 | 独立点击报名，对照不能入池 | PASS | 两端 ACTIVE，C 服务拒绝 403，B 未报名。Enroll |
| F11 / P11 | 揭晓 | 等待计划时刻并打开候选 | PASS | 2 人 1 对，时间换算一致。Round、Wait、Detail |
| F12 / P12 | 候选详情 | 回应前对照彼此简介兴趣与私密字段 | PASS | 显示授权内容，未见生日、私密履历等。Detail、CurrentScope |
| F13 / P13 | 回应与丢回执 | A 仅联系，丢一次成功回应并查回 | PASS | 单方无联系，结果查询 200，D 同意聊天后建立联系。First、D-Both |
| F14 / P14 | 聊天许可 | 双方许可未齐时拒绝，A 再单独接受 | PASS | 读写先拒绝再生效。NoChat、ChatApproved |
| F15 / P15 | 双向消息 | 选中文短句、点发送、查收与已读 | PASS | 两端对话内容一致，三条服务已读。Read1、D-Read2、StillChat |
| F16 / P16 | 断线 | 仅断 A 转发后 D 回复，恢复并点重读 | PASS_WITH_LIMITATION | A 离线只读，旧消息已读标记暂显示已发送，重连恢复已读并收到回复。Offline、Reconnect |
| F17 / P17 | 分项分享 | 从联系进入，单方邀请再双方同意 | PASS | 单方不可读，双方仅生活方式 ready。Share、ShareOne、D-InviteD、Mutual |
| F18 / P18 | 关系理解 | 对照双方输入和报告建议 | PASS | 四同一异，双方视角相反，建议可见。Report |
| F19 / P19 | 撤回比较 | D 撤回，观察 A，重用旧票据 | PASS | A 收起报告，旧票据零章节，A 自行撤回后第三条聊天仍送达。LifeStopped、OwnWithdraw、StillChat |
| F20 / P20 | 撤销聊天 | D 确认，A 原页收起并重试 | PASS | 原页无消息和输入，明确原因，服务双方拒读写，联系保留。StopDialog、Stopped、Contact、录像 |
| F21 / P21 | 关系边界 | 查联系、好友、正式关系及当前资料 | PASS | 一条联系，好友和正式关系均零，四项资料不可见。CurrentScope |
| F22 / P22 | 恢复 | 返回、重登、完整停启、冷启重读 | PASS | 双端均加载完毕，业务快照一致。BackA、Restart |
| F23 / P23 | 通知与待办 | 切换通知、待办、历史并标记一条已读 | PASS_WITH_LIMITATION | 未读 2 降为 1，待办空，历史有通知已不可用。Todo、Notices、Marked、History |
| F24 / P24 | 通知偏好 | 查看开关和系统状态 | PASS_WITH_LIMITATION | 未申请系统权限，未验证推送。Prefs |
| F25 / P25 | 八字 | 手填合成时间坐标后保存 | PASS_WITH_LIMITATION | 四柱可见，精度待核验。Bazi |
| F26 / P26 | 紫微 | 切换宫位图 | PASS_WITH_LIMITATION | 可见，精度待核验。Purple |
| F27 / P27 | 西占 | 切换西方本命盘 | PASS_WITH_LIMITATION | 可见，精度待核验。West |
| F28 / P28 | 搭子 | 打开我的搭子及发现 | PASS_WITH_LIMITATION | 接收关闭时提示先开启，未建邀请。Buddy、Discover |
| F29 / P29 | 社区 | 发布仅自己可见动态并互查 | PASS | A、D 各自仅见自己的作品，服务 SELF。Community、Post |
| F30 / P30 | 作品和收藏 | 打开作品详情、收藏再回读 | PASS | 收藏中可见合成作品。Comments、Fav |
| F31 / P31 | 评论 | 核对关闭策略 | PASS_WITH_LIMITATION | OFF 时明确不能发表评论，未测开放评论。Comments |
| F32 / P32 | 好友动态与专题 | 切换好友频道、官方专题 | PASS_WITH_LIMITATION | 无好友正例，无开放专题。Works、Topics |
| F33 / P33 | 平台合成活动 | 打开并刷新 | INTENTIONALLY_UNAVAILABLE | 本轮库不开放，连续 404，页面仅提示重试。ActivityRetry |
| F34 / P34 | 消息列表 | 撤权后重登打开消息并重试 | PASS_WITH_LIMITATION | 404 安全拒绝，列表仅提示重试，联系详情可查原因。MessagesRetry、Contact |
| F35 / P35 | 真机适配 | 核对默认字号、键盘、底栏、滚动与返回 | PASS_WITH_LIMITATION | 主按钮可达，合成中文经短句菜单发送，未验自由中文输入和 TalkBack 语音 |
| F36 / P36 | 遥测 | 回读事件结果 | FAIL | event_name 仍返回 422 |
| F37 / P37 | 非空头像和媒体 | 仅在获准路径补验 | NOT_RUN | 没有媒体路径，未读取私人媒体 |
| F38 / P38 | 其他用途 | 查看未同意项，不强开 | INTENTIONALLY_UNAVAILABLE | 人格未授权，完整双人命盘、真实数据、OS Push 和生产当前未开放 |
