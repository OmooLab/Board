# Windows x64 安装贴板

仅在用户主动要求安装或更新时操作。用户只说「帮我安装 https://github.com/OmooLab/Board」时，按当前对话宿主安装一个插件。用户指定插件仓库时优先按仓库选择。只有无法识别目标时才询问。

| 目标        | 第一行的 `$client` | 验收结果                                                   |
| ----------- | ------------------ | ---------------------------------------------------------- |
| DSH Desktop | `Dsh`              | 桌面配置的 bundles 包含来自 OmooLab/Board-DSH 的 dsh-board |
| Codex       | `Codex`            | Git 市场 omoolab-board 中的 board 已启用                   |

在权限界面申请下载、写入用户安装目录和注册所选插件的权限。只使用正式版。无需扫描工作区、手动克隆、单独安装 Skill 或运行 npm。拒绝授权时停止。

## 安装或更新插件

按上表设置第一行，然后执行。脚本仅在缺少共享核心时安装核心。后续插件更新使用宿主自带的插件命令。不要自行退出宿主、信任钩子或覆盖用户配置。

```powershell
$client = 'Dsh'
$ErrorActionPreference = 'Stop'
$script = Join-Path ([IO.Path]::GetTempPath()) ('Board-' + [guid]::NewGuid() + '.ps1')
curl.exe -fsSL --retry 3 --proto '=https' -o $script https://raw.githubusercontent.com/OmooLab/Board/main/Install-Plugin.ps1
if ($LASTEXITCODE) { throw 'Download failed' }
if ((Get-FileHash -LiteralPath $script).Hash -ne '7addc80f7138e8dca62c1dc9abf204996a5dc552997e8c867ba23938488dd5e5') { throw 'SHA256 mismatch' }
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File $script -Client $client
if ($LASTEXITCODE) { throw 'Plugin installation failed' }
```

若检测到旧版 Codex 本地插件 `board@board-app`，按[迁移说明](docs/install.md)提示用户确认后再移除旧插件并重试。保留开发版和其他插件。安装成功后提醒重启宿主。DSH 需从托盘退出再打开，在右侧栏选择贴板。Codex 可在重启后说「打开贴板」。只有亲自看到侧栏后才能声称界面已打开。

用户明确要求桌面版或更新核心时，按[核心安装说明](docs/install.md)操作。不要用更新插件代替更新核心。
