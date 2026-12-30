# Windows x64 安装与更新

贴板、DSH 和 Codex 共用一个核心。两个插件分别由各自宿主管理。

## 安装插件

先启动一次对应宿主。把「帮我安装 https://github.com/OmooLab/Board」发给 DSH Desktop 或 Codex 即可。你也可以在 PowerShell 中运行[安装助手说明](../AGENTS.md)里的命令，第一行选 `Dsh` 或 `Codex`。Git 来源需要宿主可使用 Git。

安装完成后重启宿主。DSH 从托盘退出后重新打开，在对话右侧栏选择贴板。Codex 重启后发送「打开贴板」。按需检查并信任 Stop 钩子。

## 从旧版迁移

- DSH 旧版使用本地路径。执行一次新版插件安装，检查桌面配置中 `dsh-board` 已指向 GitHub 的正式标签。
- Codex 旧版使用本地市场 `board-app`。先在插件管理中卸载该市场下的贴板，或确认后执行 `codex plugin remove board@board-app`，再安装新版。请保留开发用的 `board-local` 和已有素材。

## 更新插件

- [DSH](https://github.com/OmooLab/Board-DSH) 通过宿主更新 Git 来源，或重跑安装命令以切换到最新正式标签。
- [Codex](https://github.com/OmooLab/Board-Codex) 刷新 Git 市场 `omoolab-board`，再更新 `board` 插件。

更新插件不会替换已经安装的核心。

## 安装或更新核心

桌面独立使用时，从[正式版](https://github.com/OmooLab/Board/releases/latest)下载 `Board.exe` 双击运行。桌面窗口使用 Microsoft Edge WebView2。

有托盘更新入口的版本会检查新版本，点击下载后再选择退出并安装。先保存工作并退出仍连接贴板的宿主。旧版没有更新入口时，可手动升级。

手动安装到共享目录或升级时，请退出贴板和连接中的宿主。把同一条正式版的 `Install-Board.ps1`、`SHA256SUMS.txt` 和 `Board.exe` 下载到空目录，打开 PowerShell 运行

```powershell
$ErrorActionPreference = 'Stop'
foreach ($file in 'Install-Board.ps1','Board.exe') {
    $hash = (Get-FileHash -LiteralPath $file).Hash.ToLowerInvariant()
    if ((Get-Content .\SHA256SUMS.txt) -cnotcontains "$hash  $file") { throw 'SHA256 mismatch' }
}
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Install-Board.ps1
if ($LASTEXITCODE) { throw 'Installation failed' }
```

共享程序位于 `%LOCALAPPDATA%\Programs\Board\Board.exe`。单独下载到其他目录的便携版需在它自己的位置更新。

[返回首页](../README.md)
