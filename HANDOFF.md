# 《白面鸮·抚云间》开发交接

当前开发包为 `Ptilopsis_Among_the_Clouds_1.0.0.zip`。**首次发布前版本号固定为 1.0.0**，用本地 Git、ZIP 的 SHA-256 和本机验证记录区分开发进度。保留根目录早期试玩包用于升级验证。一次只加载一个同伴包。仅支持单人模式。源码远端为私有仓库 `SiRanOvO/TinkerlandsPtilopsis`，本次未安装至日常 Steam 目录，也未发布 Release。

当前包 SHA-256 为 `b2e047166a79f2bf04e134c298168450356a0686002894322e5aa22befce28d5`。本机交付和验收在 `verification/closing-27515571/`。修复前的同号包为 `b126c697`，位于 `verification/ui-performance-27515571/complete-lines/`。公开分发所涉及的素材许可另行核实。参阅[中英文使用说明](README.md)、[更新说明](docs/RELEASE-NOTES.md)、[素材署名](docs/CREDITS.md)和[构建说明](docs/BUILD.md)。

## 工作入口

- [项目规则](AGENTS.md)和本机工作区的 `../AGENTS.md`、`../docs/isolated-testing.md` 适用。在本目录使用 `python3 -B -X utf8 build.py --out-dir <独立候选目录>`。从候选包完成检查后再更新根目录同名包、核对哈希。素材、安装包和隔离证据留在本机。
- [跟随记录恢复](src/care.gml)只在当前记录不可用且有有效 v1 备份时执行。由 SiRanLib 的 RestoreRecord 提升备份并重读，随后由游戏的正常存档落盘。两份无效或版本不兼容时，使用信物会显示本地化警告。禁止通过空白记录覆盖原进度。[回归测试](tests/backup.gml)需要重新启动一次。
- 旧角色的物品键 `TrailCompanion@bell`、NPC 键 `TrailCompanion@partner`、脚本号 64530、函数前缀 `TrailCompanion` 和角色记录 `following` v1 沿用原值。原生送礼会更新 NPC 好感度和当日记录。专精跟随 `following.mastery` 保存，旧记录缺少该字段时为 0。已有记录缺少 `met` 视作已见面。
- 信物的普通工作台配方只在 [content.json](src/content.json) 维护。材料均为原生物品，JEI 直接读取原生表。修改后验证工作台制作、旧配方不再成立、材料不足、扣除数量、已有信物读档和 JEI 的正反查询。
- [信物使用回调](src/summon.gml)单独登记为 `TrailCompanion_Ring`（64531），与物品的 `cs_onitemuse` 同名。只在主脚本中声明这个函数时，游戏可以使用信物，但 JEI 1.10.0 将它标记为 `missing_script` 并从普通列表隐藏。验证时使用 `jei` 用例，在非开发者模式搜索并点开详情。
- [角色注册](src/main.gml)保留跟随同伴的非居民身份。正式版 27515571 中原生 NPC 图鉴列表会跳过数据库末槽。按图书管理员的访客字段注册，末尾留空，召唤后登记发现。用原生图鉴按键、NPC 标签及头像实际点击验证，不能只给详情页赋值。
- [好感与训练](src/bond.gml)按游戏的 AmityMax 判断。达到 60% 解锁脑啡肽和公共彩蛋，满值后三次训练。训练材料和数量只在该文件维护，技能页和对话浮窗均读同一份。训练前先核全套材料及保护标记，再按实际扣除数保存。共用背包操作来自 SiRanLib。普通赠送保留原生入口、当日限制及 QoL 送礼简化逻辑。
- [治疗](src/care.gml)保留 3 声急救和 12、13、14、20 声脑啡肽。首音决定本轮强度和冷却，升级不重置。使用当帧经过时间并保留节拍余差。暂停期间停止演奏。范围、治疗预算及魔力频次见[玩家说明](README.md#治疗效果)。

## 界面与素材

- [当面对话](src/dialogue.gml)按原版 NPC 底图和排列绘制新增选项。游戏的普通赠送按钮与输入保留。控制器直接重绑自定义点击方法的隔离试验失败，因此新增操作由模组处理按下和松开。[技能页](src/skills.gml)参照吟游诗人曲目页，只展示急救和当前等级的脑啡肽。退出技能页须等到手势结束再显示原对话。
- 「专精训练」只在满好感且尚可升级时显示。没有常驻操作提示、专精已满字样或对话框内的绿色说明。技能说明用整轮恢复占各自上限的百分比。测试时检查中英文语义换行、技能大小和专精素材，并从实际入口核实点击区域。
- [贴图构建](assets/TrailTextures.cs)使用玩家给的两张小人截图、立绘、两张技能图和四张专精图标。图鉴和对话框保留原生头像布局，框内直接过滤显示 164 × 164 的立绘细节。对应完整原图左上角坐标 (911, 253)。四张 `mastery-0.png` 至 `mastery-3.png` 为玩家上传的 50 × 45 透明图，按原始通道顺序打包。`portrait-reference.png` 与 `mastery-reference.png` 只用于核对。
- 急救和脑啡肽分别使用 `first-aid.png` 和 `enkephalin.png`。两张 128 × 128 原图在技能页绘制时四边各去掉 5 像素，保留中心 118 × 118。技能页、操作按钮和训练浮窗在新对话、语言、窗口或专精变化时重新排版。库存数量和冷却照常刷新。实际训练仍复核整组材料。
- [中英文对白](src/dialogue.json)来自本地 `assets/voice-lines-1.png` 至 `voice-lines-3.png`。中英文同一条分成两列，按完整语义换行。[聊天栏](src/speech.gml)和对话共用原句和四条公共彩蛋。高好感时按 10% 抽取。首次报到、送礼、战斗、治疗和指令不抽取。切换战术的回应只在当面对话显示。
- [账号与设置](src/settings.gml)使用原生 int64 的完整十进制字符串判定原有专属称呼，不打印原始编号。只对作者账号的特定原句换称呼。四条改编彩蛋对所有账号开放。QoL 主菜单保留音量和聊天两项。
- [音频构建](assets/voice.py)将玩家提供的 `assets/voice/*.wav` 七条日语录音和原有短音、琴曲拼为 ZIP 首个未压缩成员。每段记录偏移、字节数、采样率和是否为真人台词。额外测试包应保留首成员、压缩方法及偏移。
- [配音播放](src/voice.gml)按需读取片段，手动和自动触发都等当前录音时长加 1 秒，并核实播放已结束。交谈、战术和离队不打断录音，不排队。离队后延迟释放正在使用的缓冲区，期间重新召唤可复用。非零音量调整原位生效，静音立即停止并释放。

## 验证

使用 D 盘正式版单人隔离副本及后台桌面。只传入复制源的路径，测试入口会复制到独立目录。不要让探针在日常目录运行。按照包哈希分别记录结果。不同项目同时做测试时，计时先等机器空闲。

~~~powershell
$Package = 'Ptilopsis_Among_the_Clouds_1.0.0.zip'
Get-FileHash -LiteralPath $Package
python3 -B -X utf8 tests/run.py backup verification/local-check/backup --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py skills verification/local-check/skills --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py bond verification/local-check/bond --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py voice verification/local-check/voice --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py speech verification/local-check/speech --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py jei verification/local-check/jei --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/benchmark.py --interface --profile --package $Package --world $World --player $Player --output verification/local-check/ui
python3 -B -X utf8 tests/benchmark.py --audio --cycles 24 --package $Package --world $World --player $Player --output verification/local-check/audio
python3 -B -X utf8 tests/run.py tastes verification/local-check/tastes --package $Package --world $World --player $Player
python3 -B -X utf8 tests/upgrade.py --old Ptilopsis_Among_the_Clouds_1.2.0.zip --new $Package --world $World --player $Player --output verification/local-check/upgrade
~~~

`$World` 为世界目录，`$Player` 为角色文件。每次指定新的输出目录。`skills` 测试入口、语义排版、返回手势和下一次点击。`bond` 经过原生礼盒、图鉴、训练及重启。`levels` 实际计时五档效果。`identity`、`identity_other` 和 `asides` 区分两种身份、好感阈值与聊天彩蛋。不同账号用单独测试副本模拟。角色原图、专精图标和原始对白仅作本机开发素材。
