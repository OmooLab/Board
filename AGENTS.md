# Windows x64 安装一览

安装前确认核心正式版包含 `OneBoard.exe`，对应插件正式版包含 `OneBoard-Codex.zip` 或 `OneBoard-DSH.zip`。如尚未发布，告知用户并停止安装。

仅在用户主动要求安装或更新时操作。用户只说「帮我安装 https://github.com/OmooLab/OneBoard」时，按当前对话宿主安装一个插件。用户指定插件仓库时优先按仓库选择。只有无法识别目标时才询问。

| 目标        | 第一行的 `$client` | 验收结果                                                         |
| ----------- | ------------------ | ---------------------------------------------------------------- |
| DSH Desktop | `Dsh`              | 桌面配置的 bundles 包含来自 OmooLab/OneBoard-DSH 的 dsh-oneboard |
| Codex       | `Codex`            | Git 市场 omoolab-oneboard 中的 oneboard 已启用                   |

在权限界面申请下载、写入用户安装目录和注册所选插件的权限。只使用正式版。无需扫描工作区、手动克隆、单独安装 Skill 或运行 npm。拒绝授权时停止。

## 安装或更新插件

按上表设置第一行，然后执行。脚本仅在缺少共享核心时安装核心。后续插件更新使用宿主自带的插件命令。不要自行退出宿主、信任钩子或覆盖用户配置。

```powershell
$client = 'Dsh'
$ErrorActionPreference = 'Stop'
$script = Join-Path ([IO.Path]::GetTempPath()) ('OneBoard-' + [guid]::NewGuid() + '.ps1')
curl.exe -fsSL --retry 3 --proto '=https' -o $script https://raw.githubusercontent.com/OmooLab/OneBoard/main/Install-Plugin.ps1
if ($LASTEXITCODE) { throw 'Download failed' }
if ((Get-FileHash -LiteralPath $script).Hash -ne 'ee1ec73f368512b7c752be85daccb4d1ab16fd35cad83b6272ca7513c49f06bc') { throw 'SHA256 mismatch' }
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File $script -Client $client
if ($LASTEXITCODE) { throw 'Plugin installation failed' }
```

安装成功后提醒重启宿主。DSH 需从托盘退出再打开，在右侧栏选择 OneBoard。Codex 可在重启后说「打开一览」。只有亲自看到侧栏后才能声称界面已打开。

用户明确要求桌面版或更新核心时，按[核心安装说明](docs/install.md)操作。不要用更新插件代替更新核心。
