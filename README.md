# 云莓快跑 / Cloudberry Run · 0.10.0

使用本地 **Godot 4.7.2 stable** 制作的原创横版跳跃游戏。主线现有 55 关，包括风车高地、森林秘径、冰霜山口、熔岩工坊和云端归途；金币与宝石、踩敌、尖刺、移动平台、检查点、通关解锁、背景音乐和音效。默认简体中文，在主菜单或暂停菜单的「设置」中可切换 English，选择会自动保存。

**[直接在浏览器里玩](https://amosecp.github.io/cloudberry-run/)**

## 下载与启动

v0.10.0 整理了 55 关主线，并加入两项高难度终关。

| 平台 | 运行方法 |
|---|---|
| [Windows PC / Windows 掌机](https://github.com/AmoseCP/cloudberry-run/releases/download/v0.10.0/CloudberryRun-Windows.zip) | 解压并运行 `CloudberryRun.exe`。掌机切到手柄模式，用十字键选择、A 确认、B 返回。 |
| [Steam Deck / SteamOS（x86_64）](https://github.com/AmoseCP/cloudberry-run/releases/download/v0.10.0/CloudberryRun-SteamOS.tar.gz) | 在桌面模式解压，运行 `CloudberryRun.x86_64`，也可添加到 Steam 后从游戏模式启动。 |
| [macOS](https://github.com/AmoseCP/cloudberry-run/releases/download/v0.10.0/CloudberryRun-macOS.zip) | 解压并打开应用。支持 Apple Silicon 和 Intel，采用本地签名，未经过 Apple 公证。 |
| [浏览器版](https://github.com/AmoseCP/cloudberry-run/releases/download/v0.10.0/CloudberryRun-Web.zip) | 解压，在含 `index.html` 的目录运行 `python3 -m http.server 8765 --bind 127.0.0.1`，用浏览器打开 `http://127.0.0.1:8765/`。 |

### Steam Deck / SteamOS

1. 在桌面模式下载并解压 SteamOS 包，保留 `CloudberryRun` 文件夹。
2. 在 Steam 桌面客户端选择「添加游戏」→「添加非 Steam 游戏」，浏览到 `CloudberryRun.x86_64`。使用默认的原生运行方式即可，无需启用 Proton。
3. 返回游戏模式，从「非 Steam」游戏库启动。左摇杆或十字键移动，A 确认或跳跃，B 返回，Start 暂停。

[Steam Deck 桌面模式说明](https://help.steampowered.com/en/faqs/view/671A-4453-E8D2-323C)

钥匙在树冠或云台上，拾取后靠近门就会自动打开。冰面可反向制动，限时桥开始闪烁后请加速通过。

## 游戏指南

从「开始游戏」进入草甸。先练习短跳，再按住跳跃键，从低平台跳上高平台。主线现在有 **55 关**。相近的旧关挑出有代表性的路段，组成由易到难的长关。黄旗通往同一关的下一段，经过黄旗时会延续血量、道具、计时和本关收集。普通长关的各段都有自己的复活点。过最后一面绿旗才会结算整关并解锁下一关。

| 新关号 | 主要玩法 |
|---|---|
| 1–11 | 草甸与山峰、风车升降台、森林找钥匙、冰面、工坊机关，以及三种强化道具。 |
| 12–14 | 驾驶飞机躲避飞行物；潜游躲开鱼虾和螃蟹；在城市换道、避车并看红绿灯。 |
| 15–24 | 弹簧、气流、传送带、矿井升降台、光束、低重力、磁轨、顺序开关、传送门和护盾。 |
| 25–29 | 逆流与水流喷口、风切变、山城弯道、落石和混合机关冲刺。 |
| 30–38 | 攀墙、摆绳、推箱、重力翻转、软泥、潜水补氧、潮汐、滑翔和空中投递。 |
| 39–48 | 换挡、限时送电、时间残影、移动灯源、积木、岔路地图、天气切换、两栖载具、机器人和运输接力。 |
| 49–53 | 五项不同组合的全程挑战。暂停后可练习已到达的路段。 |
| 54 · 高难度关「风暴断脊」 | 限时攀墙、踩准金色弧线放绳、穿越窄滑翔环、连续翻转重力。两房间后只有一个检查点。 |
| 55 · 高难度关「零点试炼」 | 限时送电、残影双板、积木回收、低氧潜游和障碍运输。五个房间连续挑战，超时或失误扣一条命并从关卡入口重来。 |

第 54、55 关依次解锁。通过旧版主线的存档会直接解锁第 54 关。可从暂停菜单练习已到达的房间，开启时间辅助后的全程纪录单独保存。

飞行和游泳用方向键、WASD 或左摇杆调整方向。飞机会自行前进。游泳到右侧出口前先上浮，再向右游出水面。驾驶时右方向加速，左方向刹车，上下方向换道。

### 章节挑战与宝石

每章完成后可在选关页玩对应的额外挑战，共八项。每项记录通关、无伤和全宝石奖章。主线各段有三颗可选宝石，部分放在跳台上，主线合计 279 颗。旧存档的生命、钱包、已入账收集和纪录会保留。旧进度会定位到对应的新关，并从该关首段开始。

旧关卡编排见 [前 100 关路线图](docs/ROADMAP-100.md) 和 [后 100 关路线图](docs/ROADMAP-200.md)。

### 兑换生命

暂停后选择「兑换生命」。每条额外生命需要 **50 金币**或 **5 宝石**，最多持有 **9 条命**。兑换使用已通关入账的余额，累计收集纪录保留。生命用完时也可以兑换，再从本关最近的检查点继续。余额和剩余生命会自动保存。游戏内分行显示本关成绩和正式余额，兑换页面还会显示历史累计收集数。

### 操作

| 动作 | 键盘 | 手柄（Xbox 布局） |
|---|---|---|
| 移动 | A/D、左右方向键 | 左摇杆、十字键 |
| 跳跃 | Space | A |
| 升高 / 降低、上下移动 | W/S、上下方向键 | 左摇杆、十字键 |
| 加速跑 | Shift、X | X |
| 发射（持有蓝晶石） | J、C | RB |
| 暂停 / 继续 | Esc、P | Start |
| 菜单选择 / 确认 | 方向键 / Enter | 左摇杆或十字键 / A |
| 检查点重来 | R / 暂停菜单 | 暂停菜单（可在设置中绑定按钮） |
| 全屏切换 | F11 / 设置菜单 | 设置 / Settings → Toggle fullscreen |
| 菜单返回 / 暂停后继续 | Esc | B |

「设置 → 操作」可分别修改键盘键和手柄按钮，底部提示根据最近使用的键盘或手柄显示对应绑定。网页版请先将手柄连接到电脑，再聚焦游戏画面并按任意手柄按钮。「声音」可调整总音量、音乐、音效以及整体静音。「辅助选项」可独立启用延长氧气、放宽机关时间和减慢飞行与车流。最后五关支持正常纪录和不同辅助组合的各自最佳纪录，辅助通关仍能保存正式进度。

手柄断连或游戏失去焦点会自动暂停，重新连接后按 A 或 B 继续。手动从检查点重启会保留剩余的心和当前无敌时间。

按住跳跃跳得更高，松开则短跳。顶部踩中敌人可击败它。金币计 1 分，红宝石计 5 分，击败怪物计 2 分。游戏内和通关成绩都会显示本关击杀数，选关页会显示各关已保存的最高击杀数。通过检查点复活时保留本次击杀数，重玩整关时从零开始。三颗心耗尽或坠落会扣一条命并回到检查点。生命用完后，可用三条命从本关开头重试。蓝旗为检查点，绿旗为终点。过关会保存累计金币、宝石和剩余生命。重玩同一关只累计超出旧记录的部分。检查点只在本次关卡内有效。

## 开发与构建

在 Godot 导入本目录的 `project.godot`，按 F5 运行主场景。

```sh
godot --version  # 4.7.2.stable.official.ed1daf0bf
godot --editor --path .
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/smoke.gd -- --test
godot --headless --path . --script tests/handheld.gd -- --test
godot --headless --path . --fixed-fps 60 --script tests/traverse.gd -- --test
godot --headless --path . --export-release macOS
godot --headless --path . --export-release Windows
./scripts/build-steamos.sh
```

按目标平台安装对应版本的导出模板。SteamOS 包需要 Linux x86_64 release 模板。渲染器为 Compatibility；设计尺寸 1280×720，可缩放窗口。菜单完整支持手柄焦点。启动画面、标题页、窗口图标与 Windows EXE 使用自有云莓 Logo；Windows EXE 的全部六个图标尺寸均经过资源校验。

- `PLAN.txt`：先行开发计划。
- `scripts/game.gd`：关卡、交互、UI、音频与存档。
- `scripts/player.gd`：移动、跳跃缓冲、离地宽容、动画。
- `scripts/backdrop.gd`：多层视差背景。
- `tests/smoke.gd`：本地 Godot 自动化玩法检查，测试存档独立于用户进度。
- `tests/handheld.gd`：模拟手柄输入验证从标题页开始、菜单返回、移动、暂停及断连保护。
- `tests/verify_branding.py`：直接读取 Windows EXE 资源，逐字节比对六种尺寸的品牌图标。
- `tests/traverse.gd`：用移动、跳跃输入与前方地形探测完整跑通前十三关。
- `tests/flight.gd`：验证五条航线的登机、升降、避障、检查点、宝石和着陆。
- `tests/dive.gd`：验证五个水下关卡的游泳、动物行动、碰撞、珍珠、复活和上岸。
- `tests/city.gd`：验证城市通关、驾驶、换道、信号灯、宝石及检查点。
- `tests/journey.gd`：验证后半程陆地章节，包括操作机关、复合终章和三颗宝石的可达性。
- `tests/capture.gd`：有图形桌面的环境中运行，生成标题和游戏截图。
- `assets/CREDITS.txt`：素材作者、下载链接和许可。

## 验证范围

回归覆盖旧路段的跑跳、飞行、游泳与驾驶，以及合并后的连续游玩、关卡结算、旧存档和手柄操作。

已在 Mac 图形窗口检查风车高地的实机画面。实体 Windows 掌机、手柄、扬声器听感和 Steam Deck 仍待人工验收。

## 浏览器版

使用 Godot 4.7.2 的 Web 导出模板运行 `scripts/build-web.sh`，得到 `builds/CloudberryRun-Web.zip`。解压后将同一目录下的全部文件一起部署到 HTTPS 静态服务器，以 `index.html` 为入口。单线程导出需要 WebAssembly 和 WebGL 2。游戏进度与语言偏好保存在当前浏览器的站点数据中。

本机试玩可在项目目录运行 `python3 -m http.server 8765 --bind 127.0.0.1 --directory builds/web`，然后访问 `http://127.0.0.1:8765/`。点击游戏后可使用键盘游玩并启用浏览器音频。

GitHub Actions 在发布 Release 后自动部署最新版网页构建包到 GitHub Pages。手动重新部署可在 Actions 中选择 **Publish web game → Run workflow**。
