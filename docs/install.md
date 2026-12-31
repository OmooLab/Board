# Windows x64 安装与更新

一览、DSH 和 Codex 共用一个核心。两个插件分别由各自宿主管理。

## 安装插件

先启动一次对应宿主。把「帮我安装 https://github.com/OmooLab/OneBoard」发给 DSH Desktop 或 Codex 即可。你也可以在 PowerShell 中运行[安装助手说明](../AGENTS.md)里的命令，第一行选 `Dsh` 或 `Codex`。Git 来源需要宿主可使用 Git。

安装完成后重启宿主。DSH 从托盘退出后重新打开，在对话右侧栏选择 OneBoard。Codex 重启后发送「打开一览」。按需检查并信任 Stop 钩子。

## 更新插件

- [DSH](https://github.com/OmooLab/OneBoard-DSH) 通过宿主更新 Git 来源，或重跑安装命令以切换到最新正式标签。
- [Codex](https://github.com/OmooLab/OneBoard-Codex) 刷新 Git 市场 `omoolab-oneboard`，再更新 `oneboard` 插件。

更新插件不会替换已经安装的核心。

## 安装或更新核心

桌面独立使用时，从[正式版](https://github.com/OmooLab/OneBoard/releases/latest)下载 `OneBoard.exe` 双击运行。桌面窗口使用 Microsoft Edge WebView2。

通过托盘检查新版本，点击下载后再选择退出并安装。先保存工作并退出仍连接一览的宿主。

手动安装到共享目录或升级时，请退出一览和连接中的宿主。把同一条正式版的 `Install-OneBoard.ps1`、`SHA256SUMS.txt` 和 `OneBoard.exe` 下载到空目录，打开 PowerShell 运行

```powershell
$ErrorActionPreference = 'Stop'
foreach ($file in 'Install-OneBoard.ps1','OneBoard.exe') {
    $hash = (Get-FileHash -LiteralPath $file).Hash.ToLowerInvariant()
    if ((Get-Content .\SHA256SUMS.txt) -cnotcontains "$hash  $file") { throw 'SHA256 mismatch' }
}
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Install-OneBoard.ps1
if ($LASTEXITCODE) { throw 'Installation failed' }
```

共享程序位于 `%LOCALAPPDATA%\Programs\OneBoard\OneBoard.exe`。单独下载到其他目录的便携版需在它自己的位置更新。

[返回首页](../README.md)
