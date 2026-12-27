# 《白面鸮·抚云间》开发交接

[白面鸮 1.2.0](https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/tag/v1.2.0) 的安装文件为 `Ptilopsis_Among_the_Clouds_1.2.0.zip`。仅支持单人模式，一次只加载一份同伴包。本机验收见 `verification/companion-1.2.0/README.md`，发布记录见 `verification/1.2.0-release/`。

参阅[中英文使用说明](README.md)、[更新说明](https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases)、[素材署名](docs/CREDITS.md)和[构建说明](docs/BUILD.md)。

跟随时白面鸮不受敌人伤害。并肩作战按三格内威胁、Boss、其他敌人的顺序选择最近的可攻击目标。普攻按生命上限的 66% 加 20，再应用等级加成。治疗只在第一声判定距离和视线，脑啡肽将整轮生命恢复量的四分之一取整后分配给首音。本机的 1.1.0 验收说明位于 `verification/companion-1.1.0/README.md`，发布记录位于 `verification/1.1.0-release/`。圣诞岛伤害和治疗跟随记录见 `verification/1.0.2-release/` 和 `verification/combat-1.0.2/`。

本机保留历次安装和发布记录，1.0.3 头像实机对照见 `verification/portrait-1.0.3-unframed/README.md` 的木框一栏。复现旧版信物错位要带上 ModList 已移除物品的历史。`workbench` 在隔离配置中准备此条件。不要删除玩家的 `modlist.ini`，也不要把备用槽批量当成信物转换。

## 工作入口

- [项目规则](AGENTS.md)和本机工作区的 `../AGENTS.md`、`../docs/isolated-testing.md` 适用。在本目录使用 `python3 -B -X utf8 build.py --out-dir <独立候选目录>`。从候选包完成检查后再更新根目录同名包、核对哈希。原始素材、安装包和隔离证据不纳入 Git。玩家从独立仓库的 Releases 下载原样 ZIP。
- [跟随记录恢复](src/care.gml)只在当前记录不可用且有有效 v1 备份时执行。由 SiRanLib 的 RestoreRecord 提升备份并重读，随后由游戏的正常存档落盘。两份无效或版本不兼容时，使用信物会显示本地化警告。禁止通过空白记录覆盖原进度。[回归测试](tests/backup.gml)需要重新启动一次。
- 旧角色的物品键 `TrailCompanion@bell`、NPC 键 `TrailCompanion@partner`、脚本号 64530、函数前缀 `TrailCompanion` 和角色记录 `following` v1 沿用原值。原生送礼会更新 NPC 好感度和当日记录。专精跟随 `following.mastery` 保存，旧记录缺少该字段时为 0。已有记录缺少 `met` 视作已见面。
- 信物的普通工作台配方只在 [content.json](src/content.json) 维护。材料均为原生物品，JEI 直接读取原生表。SiRanLib 的 [content.gml](src/content.gml) 在 ModList 初始整理完成后注册，以物品键 `TrailCompanion@bell` 作为产物。修改后验证工作台制作、成品悬停、旧配方不再成立、材料不足、扣除数量、已有信物读档和 JEI 的正反查询。原生浮窗在 OnModDrawGUIEnd 之后绘制，下一帧 OnModUpdate 截图才能看到完整说明。
- [信物使用回调](src/summon.gml)单独登记为 `TrailCompanion_Ring`（64531），与物品的 `cs_onitemuse` 同名。只在主脚本中声明这个函数时，游戏可以使用信物，但 JEI 1.10.0 将它标记为 `missing_script` 并从普通列表隐藏。验证时使用 `jei` 用例，在非开发者模式搜索并点开详情。
- [角色注册](src/main.gml)保留跟随同伴的非居民身份。正式版 27515571 中原生 NPC 图鉴列表会跳过数据库末槽。按图书管理员的访客字段注册，末尾留空，召唤后登记发现。用原生图鉴按键、NPC 标签及头像实际点击验证，不能只给详情页赋值。
- [好感与训练](src/bond.gml)按游戏的 AmityMax 判断。达到 60% 解锁脑啡肽和公共彩蛋，满值后三次训练。训练材料和数量只在该文件维护，技能页和对话浮窗均读同一份。训练前先核全套材料及保护标记，再按实际扣除数保存。共用背包操作来自 SiRanLib。普通赠送保留原生入口、当日限制及 QoL 送礼简化逻辑。
- [普攻](src/combat.gml)按角色生命上限和当前技能等级计算基础值，保留原生魔法弹、伤害结算和玩家归属。[治疗](src/care.gml)保留 3 声急救和 12、13、14、20 声脑啡肽。生命与魔力整轮各取整一次，按各自恢复次数分配。首音决定本轮强度和冷却，升级不重置。范围、数值和频次见[玩家说明](README.md#战术与治疗)。

## 界面与素材

- [当面对话](src/dialogue.gml)按原版 NPC 底图和排列绘制新增选项。游戏的普通赠送按钮与输入保留。控制器直接重绑自定义点击方法的隔离试验失败，因此新增操作由模组处理按下和松开。[技能页](src/skills.gml)参照吟游诗人曲目页，只展示急救和当前等级的脑啡肽。退出技能页须等到手势结束再显示原对话。
- 「专精训练」只在满好感且尚可升级时显示。技能页和专精训练共用下一阶预览，按普通堆叠计数，另标明受保护的材料。没有常驻操作提示、专精已满字样或对话框内的绿色说明。技能说明用整轮恢复占各自上限的百分比。测试时检查中英文语义换行、技能大小和专精素材，并从实际入口核实点击区域。
- [材料查询](src/materials_jei.gml)复用 JEI 1.11.0 的目录和详情绘制，在对话内独立维护选中物品。关闭后等完整手势结束再返回。运行 [materials](tests/materials.gml) 时传入 `--installed` 验证八种来源及返回，省略该参数验证白面鸮独立运行。
- [贴图构建](assets/TrailTextures.cs)使用两张小人截图、43 × 43 像素头像 `assets/portrait.png`、两张技能图和四张专精图标。图鉴详情、对话和技能页共用头像，原点 (21, 21)，木框画在人物后面。保留原有列表小头像。四张 `mastery-0.png` 至 `mastery-3.png` 为玩家上传的 50 × 45 透明图，按原始通道顺序打包。`portrait-reference.png` 与 `mastery-reference.png` 只用于核对。
- 急救和脑啡肽分别使用 `first-aid.png` 和 `enkephalin.png`。两张 128 × 128 原图在技能页绘制时四边各去掉 5 像素，保留中心 118 × 118。技能页、操作按钮和训练浮窗在新对话、语言、窗口或专精变化时重新排版。库存数量和冷却照常刷新。实际训练仍复核整组材料。
- [中英文对白](src/dialogue.json)包含本地 `assets/voice-lines-1.png` 至 `voice-lines-3.png` 中的原句和模组原创对白。中英文同一条分成两列，按完整语义换行。[聊天栏](src/speech.gml)和对话共用原句和四条公共彩蛋。高好感时按 10% 抽取。首次报到、送礼、战斗、治疗和指令不抽取。切换战术的回应只在当面对话显示。
- [书签](tests/bookmark.gml)使用角色的 `following` v1 可选字段 `bookmark`。缺失或 0 为未开始，1 为待续，2 为已完成。首次触发要求满好感且本次载入后普通闲聊至少两次，后半句可跨存档重载。治疗、训练和战术写入时保留进度。
- [归来送礼](src/bond.gml)在随行满好感且从主岛洞穴回到地表或由外岛返航时触发。[送礼测试](tests/presents.gml)使用已随行的满好感专三旧角色。角色记录 `following` v1 的可选字段 `present` 保存待送物品键、下次可送时间和最近实际送达的五种物品。按背包实际增加数量确认交付。满包或受保护时保留原物品，完成书签后才把一摞书加入候选。
- [账号与设置](src/settings.gml)使用原生 int64 的完整十进制字符串判定原有专属称呼，不打印原始编号。只对作者账号的特定原句换称呼。四条改编彩蛋对所有账号开放。QoL 主菜单提供音量、聊天栏对白和随行语音。旧配置缺少 `autoVoice` 时沿用原聊天开关。
- [音频构建](assets/voice.py)只将玩家提供的 `assets/voice/*.wav` 七条日语录音拼为 ZIP 首个未压缩成员。每段记录偏移、字节数和采样率。没有配音的对白只显示文字，保留信物原生使用音。额外测试包应保留首成员、压缩方法及偏移。
- [配音播放](src/voice.gml)按需读取片段，手动和自动触发都等当前录音时长加 1 秒，并核实播放已结束。对话音量默认 70，沿用已有设置。播放时只降低正在播放的 `mus*` 音乐，语音结束由原生控制器自然恢复。只对新创建的白面鸮实例关闭 `sndDoesStepSound`。交谈、战术和离队不打断录音，不排队。离队后延迟释放正在使用的缓冲区，期间重新召唤可复用。非零音量调整原位生效，静音立即停止并释放。

## 验证

使用 D 盘正式版单人隔离副本及后台桌面。只传入复制源的路径，测试入口会复制到独立目录。不要让探针在日常目录运行。按照包哈希分别记录结果。不同项目同时做测试时，计时先等机器空闲。

~~~powershell
$Package = 'Ptilopsis_Among_the_Clouds_1.2.0.zip'
Get-FileHash -LiteralPath $Package
python3 -B -X utf8 tests/run.py workbench verification/local-check/workbench --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py mix verification/local-check/mix --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py combat verification/local-check/combat --package $Package --world $World --player $AdvancedPlayer --installed
python3 -B -X utf8 tests/run.py backup verification/local-check/backup --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py skills verification/local-check/skills --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py bond verification/local-check/bond --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py voice verification/local-check/voice --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py speech verification/local-check/speech --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/run.py jei verification/local-check/jei --package $Package --world $World --player $Player --installed
python3 -B -X utf8 tests/benchmark.py --interface --profile --package $Package --world $World --player $Player --output verification/local-check/ui
python3 -B -X utf8 tests/benchmark.py --audio --cycles 24 --package $Package --world $World --player $Player --output verification/local-check/audio
python3 -B -X utf8 tests/run.py tastes verification/local-check/tastes --package $Package --world $World --player $Player
python3 -B -X utf8 tests/run.py presents verification/local-check/presents --package $Package --world $World --player $FullAmityPlayer --installed
python3 -B -X utf8 tests/upgrade.py --old $LegacyPackage --new $Package --world $World --player $Player --output verification/local-check/upgrade
~~~

`$FullAmityPlayer` 指向满好感、专三、白面鸮已随行且尚未收过礼物的角色。`$LegacyPackage` 指向早期 `TrailCompanion` 试玩包或 2026-12-19 的 1.2.0 试玩包。后者与本次正式包同名，按旧包 SHA-256 `5345111e1dcb0c606784579a2007bdac483adc65577b2f39d22d6381c037a101` 核对。

`$World` 为世界目录，`$Player` 为 40 生命、20 魔力的测试角色。`$AdvancedPlayer` 为 500 生命、300 魔力、快捷栏已有一本信物、好感不足 60、未召唤且使用并肩作战的角色。每次指定新的输出目录。`skills` 测试入口、语义排版、返回手势和下一次点击。`bond` 经过原生礼盒、图鉴、训练及重启。`levels` 实际计时五档效果。`identity`、`identity_other` 和 `asides` 区分两种身份、好感阈值与聊天彩蛋。不同账号用单独测试副本模拟。角色原图、专精图标和原始对白仅作本机开发素材。
