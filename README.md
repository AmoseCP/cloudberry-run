# 云莓快跑 / Cloudberry Run · 0.1.1

使用本地 **Godot 4.7.2 stable** 制作的原创横版跳跃游戏。三个关卡：草甸、沙丘、暮色山谷；金币与宝石、踩敌、尖刺、移动平台、检查点、通关解锁、背景音乐和音效。首版游戏界面为英文。

## 直接游玩

从 GitHub 仓库页面的 **Releases** 下载对应平台 ZIP；下面的 `builds/` 路径指本地构建产物，安装包不存放在源码仓库中。

- Mac：解压 `builds/CloudberryRun-macOS.zip`，打开其中的应用。包含 Apple Silicon 和 Intel 架构。本地开发包未经过 Apple 公证。
- Windows PC / Windows 掌机（x86_64）：解压 `builds/CloudberryRun-Windows.zip`，运行 `CloudberryRun.exe`，无需安装 Godot。默认全屏，最高 60 帧；16:9 和 16:10 屏幕保持画面比例。掌机控制模式设为手柄 / XInput，避免桌面鼠标模式。进入菜单后用十字键或摇杆选择、A 确认、B 返回。
- Steam Deck：使用 Windows 包，在桌面模式将 EXE 添加为非 Steam 游戏，设置兼容工具 Proton，再从游戏模式启动。当前没有 Linux 原生包，Proton 和实际手柄设备尚未实测。

## 操作

| 动作 | 键盘 | 手柄（Xbox 布局） |
|---|---|---|
| 移动 | A/D、左右方向键 | 左摇杆、十字键 |
| 跳跃 | Space、W、上方向键 | A |
| 加速跑 | Shift、X | X |
| 暂停 / 继续 | Esc、P | Start |
| 菜单选择 / 确认 | 方向键 / Enter | 十字键 / A |
| 检查点重来 | R / 暂停菜单 | 暂停菜单 |
| 全屏切换 | F11 / 设置菜单 | Sound & controls → Toggle fullscreen |
| 菜单返回 / 暂停后继续 | Esc | B |

手柄断连或游戏失去焦点会自动暂停，重新连接后按 A 或 B 继续。

按住跳跃跳得更高，松开则短跳。顶部踩中敌人可击败它。金币计 1 分，红宝石计 5 分，踩敌计 2 分。三颗心耗尽或掉落后自动回到检查点；无限重试。蓝旗为检查点，绿旗为终点。解锁进度、音量自动保存，关内金币和检查点只在当前游玩保留。

## 开发与构建

在 Godot 导入本目录 `project.godot`，按 F6/F5 运行。运行主场景请用 F5。

```sh
godot --version  # 4.7.2.stable.official.ed1daf0bf
godot --editor --path .
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/smoke.gd -- --test
godot --headless --path . --script tests/handheld.gd -- --test
godot --headless --path . --fixed-fps 60 --script tests/traverse.gd -- --test
godot --headless --path . --export-release macOS
godot --headless --path . --export-release Windows
```

需要对应版本的 macOS 和 Windows release 导出模板。本机已安装。渲染器为 Compatibility；设计尺寸 1280×720，可缩放窗口。菜单完整支持手柄焦点。启动画面、标题页、窗口图标与 Windows EXE 使用自有云莓 Logo；Windows EXE 的全部六个图标尺寸均经过资源校验。

- `PLAN.txt`：先行开发计划。
- `scripts/game.gd`：关卡、交互、UI、音频与存档。
- `scripts/player.gd`：移动、跳跃缓冲、离地宽容、动画。
- `scripts/backdrop.gd`：多层视差背景。
- `tests/smoke.gd`：本地 Godot 自动化玩法检查，测试存档独立于用户进度。
- `tests/handheld.gd`：模拟手柄输入验证从标题页开始、菜单返回、移动、暂停及断连保护。
- `tests/verify_branding.py`：直接读取 Windows EXE 资源，逐字节比对六种尺寸的品牌图标。
- `tests/traverse.gd`：用移动、跳跃输入与前方地形探测完整跑通三关。
- `tests/capture.gd`：有图形桌面的环境中运行，生成标题和游戏截图。
- `assets/CREDITS.txt`：素材作者、下载链接和许可。

## 验证范围

已使用本机 Godot 4.7.2 无界面执行自动化测试并导出桌面包。基础检查 47 项、掌机专项 16 项，以及 Windows EXE 图标资源校验均通过。测试覆盖三关出生落地、移动、长短跳、金币、伤害和无敌保护、检查点、暂停、通关、解锁与存档。另外已通过自动输入机器人实际跑完三个关卡的路线检查；仍不等同于人工完整通关。

当前自动化执行环境没有可用的 macOS 显示服务，图形窗口启动报 OpenGL 上下文错误，因此尚未完成画面截图、实际扬声器听感、实体手柄、Windows 和 Steam Deck 真机验收。
