# 贴板 Board

在一张可缩放的画布上整理本地图片、视频和项目文件。打开 Codex 或 DeepSeek Harness 时，可以在对话旁继续使用同一批素材。

**[下载 Windows x64 版本](https://github.com/OmooLab/Board/releases/latest)**　[使用指南](docs/guide.md)　[安装插件](docs/install.md)　[反馈问题](https://github.com/OmooLab/Board/issues)

## 让 DSH Desktop 或 Codex 帮你安装

在对应的桌面应用里发一句话。

> 帮我安装 https://github.com/OmooLab/Board

默认只给当前对话所在的应用安装最新正式版插件。DSH Desktop 选择 `Dsh`，Codex 选择 `Codex`。请核对应用提示的下载与安装权限，安装后重启当前应用。

[给安装助手的操作说明](AGENTS.md) 提供可直接运行的校验和安装命令。[Board Skill](skills/board/SKILL.md) 随 Codex 插件安装，供安装后操作贴板使用。

## 手动安装

| 我想用     | 从同一条 Release 下载                 | 下一步                          |
| ---------- | ------------------------------------- | ------------------------------- |
| 桌面贴板   | `Board.exe`                           | 双击运行                        |
| Codex 插件 | `Install-Board.ps1`、`SHA256SUMS.txt` | [安装到 Codex](docs/install.md) |
| DSH 插件   | `Install-Board.ps1`、`SHA256SUMS.txt` | [安装到 DSH](docs/install.md)   |

插件会自动下载并校验 Board。无需预装桌面版、Node.js 或 Rust。桌面窗口使用 Microsoft Edge WebView2。
