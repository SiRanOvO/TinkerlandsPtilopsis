# 本地构建 / Local build

[简体中文](../README.md) · [English](README.en.md) · [Credits](CREDITS.md)

## 构建条件

在 Windows 上使用 Python 3.10 以上版本、Windows PowerShell 和 System.Drawing。普通玩家直接安装原样 ZIP。Git 仓库保留构建脚本、测试和双语文本，不含图片、原声录音、安装包及存档。只有在本地具备下表输入时才能重建模组。

Use Python 3.10 or later, Windows PowerShell and System.Drawing on Windows. Players only need the original ZIP. The repository includes scripts, tests and bilingual text. Building requires the separate source media below. Screenshots, recordings, installation ZIPs and saves are excluded from Git.

| 位置 / Location | 输入 / Files | 本次构建 / Reference inputs |
| --- | --- | --- |
| `assets/` | `standing.jpg`, `playing.jpg` | 1280 × 824 |
| `assets/` | `illustration.png` | 1920 × 1080 |
| `assets/` | `first-aid.png`, `enkephalin.png` | 128 × 128 |
| `assets/` | `mastery-0.png` … `mastery-3.png` | 50 × 45 |
| `assets/voice/` | `干员报到.wav`, `任命助理.wav`, `交谈1.wav`, `问候.wav`, `作战中1.wav`, `作战中3.wav`, `作战中4.wav` | 44.1 kHz, 16-bit mono PCM |

在仓库根目录执行。Run from the repository root.

```powershell
python3 -B -X utf8 build.py --out-dir build
Get-FileHash -Algorithm SHA256 -LiteralPath 'build/Ptilopsis_Among_the_Clouds_1.0.0.zip'
```

[构建器](../build.py)只读取原始图片与声音。像素坐标由[贴图代码](../assets/TrailTextures.cs)决定。语音按原始采样率排列在 ZIP 首个未压缩成员中，另由[音频脚本](../assets/voice.py)合成三段短音和琴声。不要对产物再次压缩。玩家无需安装 FFmpeg、Python 或额外的游戏库。

[The builder](../build.py) reads the source media without modifying it. [Texture code](../assets/TrailTextures.cs) uses fixed coordinates. The first ZIP member stores uncompressed samples at their source rates. [The audio script](../assets/voice.py) also generates three cues and a zither passage. Do not repack the ZIP. Players need no FFmpeg, Python or separate runtime library.

## 存档验收 / Save checks

[备份回归测试](../tests/backup.gml)只用于隔离的角色和世界副本。它会故意移除当前同伴记录、保存副本、重启，再核对自动跟随、离队、重召、战术、专精和冷却。损坏与不兼容的输入应提示失败且保留原值。

[The recovery test](../tests/backup.gml) deliberately removes a record from a disposable character, saves the copy, restarts and checks that the companion returns. It then tests dismissal, resummoning, tactics, mastery and cooldowns. Damaged or incompatible records must remain intact. The test runner uses the parent workspace's SiRanLib and isolated Tinkerlands test tools. They are development tools only.
