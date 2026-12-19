# 开发入口

首次公开发布前，构建脚本与试玩包统一使用 `1.0.0`。日常进度在本项目的本地 Git 记录，验证包按提交、SHA-256 和证据路径区分。未经授权不推送或发布。

遵循 Mod 工作区规则。版本和脚本编号在 build.py，运行 python3 -B build.py 生成独立安装包。选项、事件与业务放在 src/main.gml，稳定标识不要跟随翻译修改。siranlib.json 的 prefix 与脚本函数前缀一致。

共用文件由 SiRanLib 维护。在工作区 SiRanLib 目录执行 python3 -B sync.py --starter <项目路径> 核对，增加 --write 才会更新公共源码。详见 SiRanLib/starter.md。

新模板的共享快捷键、背包与存档、事件及性能接口见工作区 SiRanLib/services.md。存档接口只用于自己的 Mod 数据。背包操作以实际变动量为准。
