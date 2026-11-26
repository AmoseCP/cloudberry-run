# 云莓快跑 / Cloudberry Run v0.1.1

使用 Godot 4.7.2 制作的横版闯关游戏，包含草甸、沙丘和暮色山谷三个关卡、音乐与音效、金币和宝石、踩敌、尖刺、移动平台、检查点与进度保存。

## 下载

- **Windows PC / Windows 掌机（x86_64）**：下载 `CloudberryRun-Windows.zip`，解压并运行 `CloudberryRun.exe`。无需安装 Godot。掌机切换到手柄 / XInput 模式。
- **macOS（Apple Silicon / Intel）**：下载 `CloudberryRun-macOS.zip`，解压并打开应用。本地开发包采用 ad-hoc 签名，未经过 Apple 公证。
- `SHA256SUMS.txt` 用于验证下载文件完整性。

## 本版本

- Windows 默认全屏、最高 60 FPS，保持画面比例。
- 键盘与手柄全流程操作：摇杆/十字键移动，A 跳跃或确认，X 加速跑，Start 暂停，B 返回。
- 手柄断连或窗口失去焦点时自动暂停；设置菜单可用手柄切换全屏。
- 自有云莓 Logo 用于启动画面、标题页、窗口及程序图标，替换默认 Godot 图标。
- 美术和音效使用 Kenney CC0 素材，音乐来自 Mopz 的 CC0 曲目。作者与许可见项目 `assets/CREDITS.txt`。

## 验证与限制

- 47 项基础检查、16 项手柄专项检查通过，自动操作机器人跑通三个关卡。
- Windows EXE 六种尺寸的图标资源均已核对；Mac 和 Windows 导出包的自有启动 PNG 可正常解码。
- 尚未完成实体 Windows 掌机、Windows 桌面、扬声器听感及图形画面的人工验收。
- Steam Deck 可尝试通过 Proton 使用 Windows 包，尚未实测；本版不含 Linux 原生包。
- 首版游戏界面为英文。
