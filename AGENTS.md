# 在 Windows x64 安装贴板

以下流程只用于用户主动要求安装 Board 的对话。用户指定的目标和版本优先。

## 确定安装目标

用户只说「帮我安装 https://github.com/OmooLab/Board」时，默认给当前对话宿主安装插件。按对话环境判断，即使电脑上同时装了两款应用，也只安装当前这一款。

| 对话宿主                        | `$client` | 注册结果                          |
| ------------------------------- | --------- | --------------------------------- |
| DeepSeek Harness Desktop（DSH） | `Dsh`     | 桌面配置中的 `dsh-board`          |
| Codex                           | `Codex`   | 本地市场 `board-app` 中的 `board` |

只有用户明确要独立桌面版时才选 `Desktop`。宿主无法判断时再询问。无需扫描工作区、克隆仓库、安装 Node.js 或单独安装 Skill。GitHub 仓库地址是使用指南，插件由 Release 中的安装脚本注册。

## 下载、校验、安装

按上表设置第一行，默认安装[最新正式版](https://github.com/OmooLab/Board/releases/latest)。用宿主的权限确认界面申请本次下载、写入用户安装目录和注册插件所需的权限。权限被拒绝时停止。首次安装期间可保持宿主运行。

```powershell
$client = 'Dsh'
$ErrorActionPreference = 'Stop'
$url = curl.exe -fsSIL --proto '=https' -o NUL -w '%{url_effective}' https://github.com/OmooLab/Board/releases/latest
if ($LASTEXITCODE -or $url -cnotmatch '^https://github\.com/OmooLab/Board/releases/tag/(v\d+\.\d+\.\d+)$') { throw 'Invalid release URL' }
$tag = $Matches[1]
$dir = Join-Path ([IO.Path]::GetTempPath()) ('Board-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $dir | Out-Null
foreach ($file in 'Install-Board.ps1', 'SHA256SUMS.txt', 'Board.exe') {
    curl.exe --fail --silent --show-error --location --retry 3 --proto '=https' --output (Join-Path $dir $file) "https://github.com/OmooLab/Board/releases/download/$tag/$file"
    if ($LASTEXITCODE) { throw "Download failed: $file" }
}
$script = Join-Path $dir 'Install-Board.ps1'
$hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $script).Hash.ToLowerInvariant()
if ((Get-Content (Join-Path $dir 'SHA256SUMS.txt')) -cnotcontains "$hash  Install-Board.ps1") { throw 'SHA256 mismatch' }
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File $script -Client $client
if ($LASTEXITCODE) { throw 'Board installation failed' }
if (!(Test-Path "$env:LOCALAPPDATA\Programs\Board\Board.exe")) { throw 'Board.exe missing' }
if ($client -eq 'Dsh') {
    $root = if ($env:DSH_HOME) { $env:DSH_HOME } else { "$HOME\.dsh" }
    $profileData = Get-Content -Raw -Encoding UTF8 "$root\profiles\desktop\package.json" | ConvertFrom-Json
    if ($profileData.dsh.profile.bundles -notcontains 'dsh-board') { throw 'DSH registration missing' }
} elseif ($client -eq 'Codex') {
    $root = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { "$HOME\.codex" }
    $plugin = Join-Path $root "plugins\cache\board-app\board\$($tag.Substring(1))"
    if (!(Test-Path "$plugin\.mcp.json") -or !(Test-Path "$plugin\skills\board\SKILL.md")) { throw 'Codex registration missing' }
}
```

脚本会校验同目录的 `Board.exe`。保留系统安全策略，勿自动信任钩子或替用户退出应用。

## 确认结果

确认已注册后，提示用户重启当前宿主。DSH 需从托盘退出，再到右侧栏打开贴板。Codex 可在重启后发送「打开贴板」。没有实际看到面板时只报告注册结果。
