# Windows x64 安装指南

桌面版、Codex 和 DeepSeek Harness（DSH）共用一个 Board 程序。只运行所需的安装命令。安装插件需要先装好对应的桌面宿主。

在 DSH Desktop 或 Codex 里说「帮我安装 https://github.com/OmooLab/Board」，默认给当前应用安装[最新正式版](https://github.com/OmooLab/Board/releases/latest)插件。助手可按[安装说明](../AGENTS.md)完成下载、校验和注册。

## 下载与校验

手动安装时，在空目录打开 PowerShell，运行下面的命令。下载或校验失败时请停止安装。

```powershell
$ErrorActionPreference = 'Stop'
$url = curl.exe -fsSIL --proto '=https' -o NUL -w '%{url_effective}' https://github.com/OmooLab/Board/releases/latest
if ($LASTEXITCODE -or $url -cnotmatch '^https://github\.com/OmooLab/Board/releases/tag/(v\d+\.\d+\.\d+)$') { throw 'Invalid release URL' }
$tag = $Matches[1]
foreach ($file in 'Install-Board.ps1', 'SHA256SUMS.txt') {
    curl.exe --fail --location --proto '=https' --output $file "https://github.com/OmooLab/Board/releases/download/$tag/$file"
    if ($LASTEXITCODE) { throw "Download failed: $file" }
}
$hash = (Get-FileHash -Algorithm SHA256 .\Install-Board.ps1).Hash.ToLowerInvariant()
if ((Get-Content .\SHA256SUMS.txt) -cnotcontains "$hash  Install-Board.ps1") { throw 'SHA256 mismatch' }
```

也可以手动下载同一版本的两个附件，再运行最后两行核对脚本。脚本会校验同目录的 `Board.exe` 或从该版本下载程序，再写入当前用户的安装目录。

### Codex

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Install-Board.ps1 -Client Codex
```

关闭后重新打开 Codex，检查插件列表中的「贴板」，再发送「打开当前项目的贴板」。需要自动收集项目图片和视频时，请自行检查并信任 Board 的 Stop 钩子。

### DSH

请先启动一次 DSH Desktop，让它创建桌面配置。首次安装时可以保持 DSH 打开。

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Install-Board.ps1 -Client Dsh
```

安装成功后从托盘退出并重新打开 DSH Desktop，在项目对话右侧栏选择「贴板」。如果程序正在使用且升级被阻止，请先保存工作，退出贴板和相关宿主后重试。

### 桌面

只想试用时，直接下载并运行 `Board.exe`。需要安装到插件共用的目录或升级程序时，先退出运行中的贴板和已连接的宿主，再运行以下命令。

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Install-Board.ps1 -Client Desktop
```

程序位于 `%LOCALAPPDATA%\Programs\Board\Board.exe`。升级后可用同一版本的脚本重新安装所需插件。

[返回首页](../README.md)
