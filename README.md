# 云莓快跑 / Cloudberry Run · 0.3.0

使用本地 **Godot 4.7.2 stable** 制作的原创横版跳跃游戏。十三个关卡，包括风车高地、森林秘径、冰霜山口、熔岩工坊和云端归途；金币与宝石、踩敌、尖刺、移动平台、检查点、通关解锁、背景音乐和音效。默认简体中文，在主菜单或暂停菜单的「设置」中可切换 English，选择会自动保存。

**[直接在浏览器里玩](https://amosecp.github.io/cloudberry-run/)**

## 下载与启动

| 平台 | 运行方法 |
|---|---|
| [Windows PC / Windows 掌机](https://github.com/AmoseCP/cloudberry-run/releases/download/v0.2.2/CloudberryRun-Windows.zip) | 解压并运行 `CloudberryRun.exe`。掌机切到手柄模式，用十字键选择、A 确认、B 返回。 |
| [macOS](https://github.com/AmoseCP/cloudberry-run/releases/download/v0.2.2/CloudberryRun-macOS.zip) | 解压并打开应用。支持 Apple Silicon 和 Intel，采用本地签名，未经过 Apple 公证。 |
| [浏览器版](https://github.com/AmoseCP/cloudberry-run/releases/download/v0.2.2/CloudberryRun-Web.zip) | 解压，在含 `index.html` 的目录运行 `python3 -m http.server 8765 --bind 127.0.0.1`，用浏览器打开 `http://127.0.0.1:8765/`。 |

- Steam Deck：使用 Windows 包，在桌面模式将 EXE 添加为非 Steam 游戏，设置兼容工具 Proton，再从游戏模式启动。当前没有 Linux 原生包，Proton 和实际手柄设备尚未实测。

旧版通关存档会直接解锁第 4 关。新增关卡各有两个检查点和三颗宝石，通关保存本关最佳宝石数。钥匙在树冠或云台上，拾取后靠近门就会自动打开。冰面可反向制动，限时桥开始闪烁后请加速通过。

## 游戏指南

从「开始游戏」进入阳光草甸。先在平地练习短跳，再按住跳跃键，从低平台跳上高平台。蓝旗记录本次游玩的复活点，抵达终点绿旗后解锁下一关。宝石是可选挑战，每关三颗，共 39 颗。通关后可在「选择关卡」查看最佳收集记录并重玩。

| 关卡 | 攻略 |
|---|---|
| 1 · 阳光草甸 | 先跳上较低的悬台，再走到平台右侧起跳，够到上层金币和宝石。 |
| 2 · 琥珀沙丘 | 留出助跑距离，越过连续缺口。尖刺前稍停一下，等巡逻敌人走开再跳。 |
| 3 · 暮色山谷 | 木桥会左右移动。等桥靠近岸边再起跳，站稳后观察另一端。 |
| 4 · 风车高地 | 低处是主路。想拿高处的宝石，就在升降台接近地面时跳上去，随它上升。 |
| 5 · 森林秘径 | 顺着木台跳到树冠，拿到金钥匙后向右落回主路，靠近门即可打开。 |
| 6 · 冰霜山口 | 冰面上松开方向键仍会滑行。提前反向制动，为缺口边缘留出余量。 |
| 7 · 熔岩工坊 | 等喷火提示变成「安全」再通过。踏上限时桥后持续向前，桥掉落后会恢复。 |
| 8 · 云端归途 | 搭升降台、过冰面、走上层取钥匙，再穿过限时桥和火焰抵达终点。 |
| 9 · 蘑菇峡谷 | 红蘑菇会让角色变大，并抵挡一次伤害。 |
| 10 · 绯红果园 | 红星能让角色变红 10 秒，触碰敌人即可击败它。 |
| 11 · 晶石铸坊 | 拾取蓝晶石后，按 J、C 或手柄 RB 发射弹丸。 |
| 12 · 冰封长桥 | 在冰面缺口前减速，到稳固地面再发射。 |
| 13 · 星光城堡 | 连续穿越限时桥、喷火与更快的巡逻敌人。 |

先前通关八关的存档会解锁第 9 关。红色倒计时在暂停时停止，坠落仍会失去生命。从结算选择「下一关」会保留道具效果，损失生命时会清除效果。

### 操作

| 动作 | 键盘 | 手柄（Xbox 布局） |
|---|---|---|
| 移动 | A/D、左右方向键 | 左摇杆、十字键 |
| 跳跃 | Space、W、上方向键 | A |
| 加速跑 | Shift、X | X |
| 发射（持有蓝晶石） | J、C | RB |
| 暂停 / 继续 | Esc、P | Start |
| 菜单选择 / 确认 | 方向键 / Enter | 十字键 / A |
| 检查点重来 | R / 暂停菜单 | 暂停菜单 |
| 全屏切换 | F11 / 设置菜单 | 设置 / Settings → Toggle fullscreen |
| 菜单返回 / 暂停后继续 | Esc | B |

手柄断连或游戏失去焦点会自动暂停，重新连接后按 A 或 B 继续。

按住跳跃跳得更高，松开则短跳。顶部踩中敌人可击败它。金币计 1 分，红宝石计 5 分，踩敌计 2 分。三颗心耗尽或坠落会扣一条命并回到检查点。生命用完后，可用三条命从本关开头重试。蓝旗为检查点，绿旗为终点。过关会保存累计金币、宝石和剩余生命。重玩同一关只累计超出旧记录的部分。检查点只在本次关卡内有效。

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
- `tests/traverse.gd`：用移动、跳跃输入与前方地形探测完整跑通八关。
- `tests/capture.gd`：有图形桌面的环境中运行，生成标题和游戏截图。
- `assets/CREDITS.txt`：素材作者、下载链接和许可。

## 验证范围

已使用本机 Godot 4.7.2 无界面执行自动化测试并导出桌面包。基础及新关卡检查 63 项、掌机专项 16 项，以及 Windows EXE 图标资源校验均通过。测试覆盖三关出生落地、移动、长短跳、金币、伤害和无敌保护、检查点、暂停、通关、解锁与存档。另外已通过自动输入机器人实际跑完八个关卡的路线检查；仍不等同于人工完整通关。

已在 Mac 图形窗口检查风车高地的实机画面。实体 Windows 掌机、手柄、扬声器听感和 Steam Deck 仍待人工验收。

## 浏览器版

使用 Godot 4.7.2 的 Web 导出模板运行 `scripts/build-web.sh`，得到 `builds/CloudberryRun-Web.zip`。解压后将同一目录下的全部文件一起部署到 HTTPS 静态服务器，以 `index.html` 为入口。单线程导出需要 WebAssembly 和 WebGL 2。游戏进度与语言偏好保存在当前浏览器的站点数据中。

本机试玩可在项目目录运行 `python3 -m http.server 8765 --bind 127.0.0.1 --directory builds/web`，然后访问 `http://127.0.0.1:8765/`。点击游戏后可使用键盘游玩并启用浏览器音频。

GitHub Actions 在发布 Release 后自动部署最新版网页构建包到 GitHub Pages。手动重新部署可在 Actions 中选择 **Publish web game → Run workflow**。
