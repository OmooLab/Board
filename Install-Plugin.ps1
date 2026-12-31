# Windows PowerShell 5.1. Install the shared core only if missing.
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('Dsh','Codex')][string]$Client)
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -eq 5) { $env:PSModulePath = "$PSHOME\Modules;$env:PSModulePath" }
$root = Join-Path $env:LOCALAPPDATA 'Programs\OneBoard'
$binary = Join-Path $root 'OneBoard.exe'
function Get-OneBoardTag([string]$Repo) {
    $base = "https://github.com/OmooLab/$Repo/releases"
    $url = curl.exe -fsSIL --retry 3 --proto '=https' -o NUL -w '%{url_effective}' "$base/latest"
    if ($LASTEXITCODE -or $url -cnotmatch ('^' + [regex]::Escape($base) + '/tag/(v\d+\.\d+\.\d+)$')) { throw "Invalid release for $Repo" }
    return $Matches[1]
}

if (!(Test-Path -LiteralPath $binary -PathType Leaf)) {
    $tag = Get-OneBoardTag 'OneBoard'
    $stage = Join-Path ([IO.Path]::GetTempPath()) ('OneBoard-' + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $stage | Out-Null
    try {
        foreach ($file in 'Install-OneBoard.ps1','SHA256SUMS.txt','OneBoard.exe') {
            curl.exe -fsSL --retry 3 --proto '=https' -o (Join-Path $stage $file) "https://github.com/OmooLab/OneBoard/releases/download/$tag/$file"
            if ($LASTEXITCODE) { throw "Download failed: $file" }
        }
        $sums = Get-Content -LiteralPath "$stage\SHA256SUMS.txt"
        foreach ($file in 'Install-OneBoard.ps1','OneBoard.exe') {
            $digest = (Get-FileHash -Algorithm SHA256 -LiteralPath "$stage\$file").Hash.ToLowerInvariant()
            if ($sums -cnotcontains "$digest  $file") { throw "SHA256 mismatch: $file" }
        }
        & "$stage\Install-OneBoard.ps1" -Directory $root
    } finally {
        foreach ($name in 'Install-OneBoard.ps1','SHA256SUMS.txt','OneBoard.exe') { [IO.File]::Delete((Join-Path $stage $name)) }
        [IO.Directory]::Delete($stage)
    }
}
$installed = Get-Content -Raw -LiteralPath "$root\installed.json" | ConvertFrom-Json
if ($installed.sha256 -ne (Get-FileHash -LiteralPath $binary).Hash) { throw 'Cannot verify installed OneBoard. Check the core installation.' }

if ($Client -eq 'Dsh') {
    $cli = Get-Command dsh -ErrorAction SilentlyContinue
    if (!$cli) { $cli = Join-Path $env:LOCALAPPDATA 'Programs\DeepSeek Harness\resources\runtime\cli\bin\dsh.cmd' }
    $tag = Get-OneBoardTag 'OneBoard-DSH'
    & $cli plugin --profile desktop add "git+https://github.com/OmooLab/OneBoard-DSH.git#$tag"
    if ($LASTEXITCODE) { throw 'DSH plugin installation failed' }
    $homeDir = if ($env:DSH_HOME) { $env:DSH_HOME } else { "$HOME\.dsh" }
    $profileDir = Join-Path $homeDir 'profiles\desktop'
    $config = Get-Content -Raw -Encoding UTF8 "$profileDir\package.json" | ConvertFrom-Json
    $plugin = Get-Content -Raw -Encoding UTF8 "$profileDir\node_modules\dsh-oneboard\package.json" | ConvertFrom-Json
    if ($config.dsh.profile.bundles -notcontains 'dsh-oneboard' -or "v$($plugin.version)" -ne $tag) { throw 'Check DSH registration' }
} else {
    $cli = Get-Command codex -ErrorAction SilentlyContinue
    if (!$cli) { $cli = Join-Path (Get-AppxPackage -Name OpenAI.Codex).InstallLocation 'app\resources\codex.exe' }
    $homeDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { "$HOME\.codex" }
    $tag = Get-OneBoardTag 'OneBoard-Codex'
    if (Test-Path "$homeDir\config.toml") {
        $config = Get-Content -Raw -Encoding UTF8 "$homeDir\config.toml"
    }
    if ($config -match '(?m)^\[marketplaces\.omoolab-oneboard\]') {
        if ($config -notmatch '(?ms)^\[marketplaces\.omoolab-oneboard\][^\[]*?^source\s*=\s*"https://github\.com/OmooLab/OneBoard-Codex\.git"\s*$') { throw 'Unexpected omoolab-oneboard marketplace source.' }
        & $cli plugin marketplace upgrade omoolab-oneboard
    } else {
        & $cli plugin marketplace add https://github.com/OmooLab/OneBoard-Codex.git
    }
    if ($LASTEXITCODE) { throw 'Codex marketplace registration failed' }
    & $cli plugin add oneboard@omoolab-oneboard
    if ($LASTEXITCODE) { throw 'Codex plugin installation failed' }
    $plugin = Join-Path $homeDir "plugins\cache\omoolab-oneboard\oneboard\$($tag.Substring(1))"
    if (!(Test-Path "$plugin\.mcp.json") -or !(Test-Path "$plugin\skills\oneboard\SKILL.md")) { throw 'Check Codex registration' }
}
Write-Output "$Client $tag"
