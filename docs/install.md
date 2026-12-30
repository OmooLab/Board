# Windows x64 安装指南

桌面版、Codex 和 DeepSeek Harness（DSH）共用一个 Board 程序。只运行所需的安装命令。安装插件需要先装好对应的桌面宿主。

## 选择版本

在 [发布页](https://github.com/OmooLab/Board/releases) 选择版本。默认用最新正式版。若只有候选版，先确认是否试用。安装助手只使用用户指定或同意的版本，不自动切换到预发布版。

`v0.1.0-rc.1` 的安装脚本在 Windows PowerShell 5.1 中无法运行，请选择更新的版本。

## 下载与校验

在空目录打开 PowerShell，运行下面的命令并输入发布页上的完整标签。下载或校验失败时请停止安装。

```powershell
$tag = Read-Host 'Release tag'
if ($tag -cnotmatch '^v\d+\.\d+\.\d+(-rc\.[1-9]\d*)?$') { throw 'Invalid tag' }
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

请先启动一次 DSH Desktop，让它创建桌面配置。安装前从托盘完全退出 DSH。只关闭窗口可能仍有后台进程。

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Install-Board.ps1 -Client Dsh
```

重启 DSH Desktop，在项目对话右侧栏打开「贴板」。

### 桌面

只想试用时，直接下载并运行 `Board.exe`。需要安装到插件共用的目录或升级程序时，先退出运行中的贴板和已连接的宿主，再运行以下命令。

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Install-Board.ps1 -Client Desktop
```

程序位于 `%LOCALAPPDATA%\Programs\Board\Board.exe`。升级后可用同一版本的脚本重新安装所需插件。

## 安装助手注意事项

检查系统和桌面宿主，使用 [OmooLab/Board 的发布记录](https://api.github.com/repos/OmooLab/Board/releases) 获取同一版本的附件。仅使用官方发布附件。若 Windows 阻止脚本运行，请告知用户检查来源与系统策略。不要更改全局执行策略。检查安装命令退出码和已注册的插件，区分注册成功与重启后的实际显示。不要代替用户信任钩子、关闭正在使用的程序或修改项目数据。

[返回首页](../README.md)
