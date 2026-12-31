# 一览 Windows x64

独立使用只需从[正式版](https://github.com/OmooLab/OneBoard/releases/latest)下载 `OneBoard.windows-x64.exe`，双击运行。需要 Microsoft Edge WebView2。可在托盘检查更新，在设置中查看第三方许可。

## 手动安装插件

先安装 Git，启动一次对应宿主。在 PowerShell 中运行下面对应的一段命令。脚本会校验程序下载，准备共享程序，并让宿主通过 Git 安装插件。无需下载 ZIP 或源码。

### Codex

```powershell
$script = Join-Path $env:TEMP ("OneBoard-" + [guid]::NewGuid() + ".ps1")
curl.exe -fsSL --proto '=https' -o $script https://raw.githubusercontent.com/OmooLab/OneBoard/main/Install-OneBoard.ps1
if ($LASTEXITCODE -or (Get-FileHash -LiteralPath $script).Hash -ne 'e189f9d7a491a562a48e74e4005c6484b339dcf430f09bab86cba804423da938') { throw 'Check download' }
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $script -Client Codex
```

重启 Codex，发送「打开一览」。按需查看并信任 Stop 钩子。更新时刷新插件市场 `omoolab-oneboard`，再更新 `oneboard`。

### DSH

```powershell
$script = Join-Path $env:TEMP ("OneBoard-" + [guid]::NewGuid() + ".ps1")
curl.exe -fsSL --proto '=https' -o $script https://raw.githubusercontent.com/OmooLab/OneBoard/main/Install-OneBoard.ps1
if ($LASTEXITCODE -or (Get-FileHash -LiteralPath $script).Hash -ne 'e189f9d7a491a562a48e74e4005c6484b339dcf430f09bab86cba804423da938') { throw 'Check download' }
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $script -Client Dsh
```

从托盘退出并重新打开 DeepSeek Harness，在右侧栏选择 OneBoard。更新时在宿主中检查 Git 来源，或重新运行以上命令。

## 共享程序

两个插件使用同一份 `%LOCALAPPDATA%\Programs\OneBoard\OneBoard.exe`。安装插件只在缺少程序时下载。更新插件不会替换已有的共享程序。

仅安装或更新共享程序时，退出一览及连接中的宿主，把上方命令最后的 `-Client Codex` 或 `-Client Dsh` 改成 `-Client Desktop` 后运行。独立下载的程序仍在原位置更新。

[返回首页](../README.md)
