# P4 原始运行截图

独立候选 `com.elitesync.v2weeklydatingp4qa / 1011830 / 90c47874a20641a9c6fd1e5b885db7974e60c12c`，APK SHA-256 `23a92abb4d0828082354a1452c116644425969a821f1ea496eefc560bad53441`。A、B 为分别登录虚构账号的两台 Android 16 模拟器，均已核对安装摘要。图片为 1080 × 2400 整屏原始 PNG，数据来自本机隔离服务。

| 原图 | 模拟器 | 验收场景 | SHA-256 |
| --- | --- | --- | --- |
| [01-one-accepted.png](png/01-one-accepted.png) | A | 自己已接受，等待对方独立回应。 | `86644bbd24d3e5fa3cbd2a827e383fde9fe60a6250b12779d4467f193d0b8665` |
| [02-both-accepted.png](png/02-both-accepted.png) | B | 双方已接受，状态区出现联系入口。 | `7cfaa6f426913c98e978cbf62525bd78d323c8e4b4e5f44501890d9a9f3a62f3` |
| [03-incoming-contact.png](png/03-incoming-contact.png) | B | 通过站内通知查看收到的联系请求。 | `73e5143907b9c108b39c03355e50b8d2c20693ebaf58c8abe488c98953a1f700` |
| [04-contact-established.png](png/04-contact-established.png) | B | 已建立联系，聊天尚未开启。 | `c66a669889813fd538e0a3b9bc502ac84254d9fcef7251613112163502e90719` |
| [05-one-chat-consent.png](png/05-one-chat-consent.png) | A | 自己已确认聊天许可，仍在等待对方。 | `9b64cc5e08ca13216d8c96b3901ed4c7c9b6711026174b0e69831f2b985fe463` |
| [06-both-chat-consents.png](png/06-both-chat-consents.png) | B | 双方已确认聊天许可，进入消息可用。 | `d50b5505eeebd82a3756fed813eca5e1673b89933070c36c19ca77a9367918a9` |
| [07-message-received.png](png/07-message-received.png) | B | 在实际会话收到 A 发出的合成文字。 | `2dad00b66756a5886cb6ca5d4d273d0bb3c957f6fed2c10a05b47f7ef524a47b` |
| [08-chat-revoked.png](png/08-chat-revoked.png) | B | 许可撤销后关闭在线聊天，原联系状态可查。 | `34137a14d95dc013d25df134efd58b1a3e61d4ae2ec0e5683e106587b2ac9d7f` |
