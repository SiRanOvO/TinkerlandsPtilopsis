# 《白面鸮·抚云间》开发交接

**2026-12-19 已按用户要求暂停。** 本次收尾到本地单人试玩版 1.2.0。等用户明确要求继续后再开发或开新测试。没有安装到 Steam，没有改日常存档，也没有 Git 提交或对外发布。

## 先认准这份包

- 工作目录为 `D:\WorkSpace\Mod Creation\TinkerlandsCompanion`。先读工作区和项目的 `AGENTS.md`、[玩家说明](README.md)、[本轮实测](verification/1.2.0/README.md)。
- [Ptilopsis_Among_the_Clouds_1.2.0.zip](Ptilopsis_Among_the_Clouds_1.2.0.zip) 共 118442 字节。SHA-256 为 `5345111e1dcb0c606784579a2007bdac483adc65577b2f39d22d6381c037a101`。旧的 TrailCompanion 1.0.0、1.1.0 原包已保留，勿同时加载。不要用中间包的同一版本号替代哈希核对。
- 本轮有效证据在 [verified](verification/1.2.0/verified)。[iterations](verification/1.2.0/iterations) 是本轮过程中保留的试验记录，其中旧名称、旧台词、第三项设置和部分旧截图均已过时。早期的目录名 final 也只代表当时的候选。

## 已落实的选择

1. 中文名《白面鸮·抚云间》，文件名只用英文。说明和 ZIP 注释保留《明日方舟》白面鸮「抚云间」的灵感来源。只用用户给的两张小人截图改编角色。信物为工具书，原有配方和存档标识保持不变。脚本号 64530、前缀 `TrailCompanion`、物品 `TrailCompanion@bell` 和角色记录 `following` v1 不能随显示名修改。
2. [中英台词](src/dialogue.json) 按每条英文、简中成对维护。[近身对话](src/dialogue.gml) 决定话题，[聊天栏](src/speech.gml) 管控频率、历史和语言切换。初遇使用[原作干员报到](https://prts.wiki/w/白面鸮/语音记录)，关闭聊天时转到首次当面对话。旧角色已见过同伴，不重新报到。后续结合岛屿、低语、嗜睡、记录与玩笑改写。已去掉“第三小节”及其前置对白。日常可以多说几句，战斗短而清楚。
3. [专属判断与设置](src/settings.gml) 使用正式版原生 `net_local_user_id` 返回的完整 int64，转十进制字符串再比对摘要。只在术思染本人账号触发，不能按昵称或本机当前用户自动重新绑定。不打印原始编号。没有专属开关或可填账号的选项。只在主菜单 QoL API v1 注册音量与聊天两项。局内保留「并肩作战」「专心治疗」。
4. [声音](assets/voice.py) 是三段原创合成短音和一段琴曲。[试听](verification/1.2.0/voice-preview.wav) 中的间隙仅为分隔。原作音频未打包。PRTS 中较接近需求的有普通话周年庆典开头、交谈 1 的睡音、晋升后交谈 2 的结尾，都夹有台词。若要适配原作录音，仍需用户提供相应音频。游戏只在需要时解压，须复制到固定缓冲区后播放。
5. [脑啡肽](src/care.gml) 半血自动触发，10 格内需有视线。12 声约 6 秒，共恢复上限 30% 的生命。每第三声恢复 5% 魔能，首音间隔 30 秒。当前进程用高精度计时，读档按原有日历时间还原至秒。跟随静止时每 6 帧复查路径，攻击视线只复用端点不动且原格仍有墙的结果。法阵由 [Seal.cs](assets/Seal.cs) 在构建时生成。

## 若用户以后要求继续

优先对当前哈希补齐性能、旧版升级和完整兼容验证。当前包的实测结果和未覆盖范围在[验证说明](verification/1.2.0/README.md)。上一候选计时仅作定位参考，不能并到当前结果。发现明确本体问题按工作区规定停止绕过并报告。

使用当前 Steam 正式版、D 盘隔离副本和后台桌面。日常组合只选真实已安装的六个 Mod，排除 Storage。命令在项目目录运行，示例中的 `$World`、`$Player` 分别是选定的世界目录、角色文件路径。测试程序按工作区规范复制到隔离目录，输出目录须新建。计时前先确认没有其他游戏实例。

```powershell
$Package = 'Ptilopsis_Among_the_Clouds_1.2.0.zip'
Get-FileHash -LiteralPath $Package
python3 -B -X utf8 tests/benchmark.py --package $Package --world $World --player $Player --cycles 6 --output verification/performance/resumed
python3 -B -X utf8 tests/upgrade.py --old TrailCompanion_1.1.0.zip --new $Package --world $World --player $Player --output verification/1.2.0/resumed-upgrade
python3 -B -X utf8 tests/run.py locale verification/1.2.0/resumed-locale --package $Package --world $World --player $Player --installed
```

`--profile` 仅用于计时副本，`--alone` 去掉六个日常 Mod，不传 `--package` 是无同伴对照。需要构建时用 `python3 -B -X utf8 build.py --out-dir <新候选目录>`。不要覆盖当前已验收的试玩包。
