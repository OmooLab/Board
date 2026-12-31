# Windows PowerShell 5.1. The desktop and both Git plugins share OneBoard.exe.
[CmdletBinding()]
param(
    [ValidateSet('Desktop','Codex','Dsh')][string]$Client = 'Desktop',
    [string]$Directory = (Join-Path $env:LOCALAPPDATA 'Programs\OneBoard'),
    [uri]$Url,
    [string]$FilePath,
    [ValidatePattern('^[0-9a-fA-F]{64}$')][string]$Sha256,
    [string]$Version = '0.0.0'
)
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -eq 5) { $env:PSModulePath = "$PSHOME\Modules;$env:PSModulePath" }
$ProgressPreference = 'SilentlyContinue'
$root = [IO.Path]::GetFullPath($Directory)
$binary = Join-Path $root 'OneBoard.exe'
function Get-OneBoardTag([string]$Repo) {
    $base = "https://github.com/OmooLab/$Repo/releases"
    $url = curl.exe -fsSIL --retry 3 --proto '=https' -o NUL -w '%{url_effective}' "$base/latest"
    if ($LASTEXITCODE -or $url -cnotmatch ('^' + [regex]::Escape($base) + '/tag/(v\d+\.\d+\.\d+)$')) { throw "Invalid release for $Repo" }
    return $Matches[1]
}

function Install-OneBoard {
    if (!$Url -and !$FilePath) {
        $data = Invoke-RestMethod -Uri 'https://api.github.com/repos/OmooLab/OneBoard/releases/latest' -TimeoutSec 30
        if ($data.draft -or $data.prerelease -or $data.tag_name -cnotmatch '^v(\d+\.\d+\.\d+)$') { throw 'Invalid OneBoard release' }
        $Version = $Matches[1]
        $asset = @($data.assets | Where-Object { $_.name -ceq 'OneBoard.windows-x64.exe' })
        $Url = "https://github.com/OmooLab/OneBoard/releases/download/v$Version/OneBoard.windows-x64.exe"
        if ($asset.Count -ne 1 -or $asset[0].browser_download_url -cne $Url -or $asset[0].digest -cnotmatch '^sha256:([0-9a-f]{64})$') {
            throw 'A verified Windows x64 release is not available.'
        }
        $Sha256 = $Matches[1]
    } elseif (!$Sha256 -or ($Url -and $FilePath)) {
        throw 'Supply one download or file and its trusted SHA256.'
    } elseif ($Url -and (!$Url.IsAbsoluteUri -or ($Url.Scheme -ne 'https' -and !($Url.Scheme -eq 'http' -and $Url.Host -eq '127.0.0.1')))) {
        throw 'OneBoard requires an HTTPS release URL.'
    }
    [void][IO.Directory]::CreateDirectory($root)

    # The fourth component orders release candidates before the final build.
    function Get-OneBoardVersion([string]$Value) {
        if ($Value -notmatch '^(\d+\.\d+\.\d+)(?:-rc\.([1-9]\d*))?$') {
            throw "Invalid OneBoard version: $Value"
        }
        $revision = if ($Matches[2]) { [int]$Matches[2] } else { [int]::MaxValue }
        return [version]"$($Matches[1]).$revision"
    }

    function Confirm-OneBoardHash([string]$File) {
        if ((Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash -ne $Sha256) {
            throw 'OneBoard SHA256 mismatch. No executable was installed or replaced.'
        }
    }

    [void](Get-OneBoardVersion $Version)

    # Installers acquire the same OS-owned lock before checking or downloading.
    $lockPath = Join-Path $root 'installation.lock'
    $deadline = [DateTime]::UtcNow.AddMinutes(4)
    while ($true) {
        try {
            $lock = [IO.FileStream]::new(
                $lockPath, [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite,
                [IO.FileShare]::None, 4096, [IO.FileOptions]::DeleteOnClose
            )
            break
        } catch [IO.IOException] {
            if (($_.Exception.HResult -band 65535) -ne 32 -or [DateTime]::UtcNow -ge $deadline) { throw }
            Start-Sleep -Milliseconds 150
        }
    }
    try {
        $receipt = Join-Path $root 'installed.json'
        $current = if ([IO.File]::Exists($binary)) {
            (Get-FileHash -LiteralPath $binary -Algorithm SHA256).Hash
        }
        $download = $current -ne $Sha256
        if ($current -and $download) {
            $installed = if ([IO.File]::Exists($receipt)) {
                ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($receipt))
            }
            if ($installed.sha256 -ne $current) {
                throw 'OneBoard SHA256 mismatch. Refusing to replace an unknown executable.'
            }
            if ((Get-OneBoardVersion $installed.version) -ge (Get-OneBoardVersion $version)) {
                throw 'Refusing to replace a same-version or newer executable.'
            }
        }
        if ($download -and $current) {
            # A running desktop or relay holds its executable. Never terminate either.
            try {
                [IO.File]::Open($binary, 'Open', 'ReadWrite', 'None').Dispose()
            } catch {
                throw 'OneBoard is in use. Close OneBoard and connected clients before upgrading.'
            }
        }
        if ($download) {
            $partial = Join-Path $root ("OneBoard-" + [guid]::NewGuid() + '.part')
            try {
                if ($FilePath) {
                    [IO.File]::Copy($FilePath, $partial)
                } else {
                    Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $partial -TimeoutSec 180
                }
                Confirm-OneBoardHash $partial
                if ($current) {
                    [IO.File]::Replace($partial, $binary, "$partial.bak")
                    [IO.File]::Delete("$partial.bak")
                } else {
                    [IO.File]::Move($partial, $binary)
                }
            } finally {
                [IO.File]::Delete($partial)
            }
        }
        if ($download -or ![IO.File]::Exists($receipt)) {
            $record = ConvertTo-Json -InputObject @{version = $version; sha256 = $Sha256} -Compress
            [IO.File]::WriteAllText($receipt, $record)
        }
    } finally {
        $lock.Dispose()
    }
}

if (($Url -or $FilePath -or $Sha256 -or $PSBoundParameters.ContainsKey('Version')) -and
    ($Client -ne 'Desktop' -or !$PSBoundParameters.ContainsKey('Directory'))) {
    throw 'Custom assets require a separate desktop installation directory.'
}
if ($Client -ne 'Desktop') {
    $repo = if ($Client -eq 'Codex') { 'OneBoard-Codex' } else { 'OneBoard-DSH' }
    $tag = Get-OneBoardTag $repo
    if ([version]$tag.Substring(1) -lt [version]'0.2.0') { throw 'OneBoard plugin 0.2.0 or later required.' }
}
if ($Client -eq 'Desktop' -or ![IO.File]::Exists($binary)) { Install-OneBoard }
if ($Client -eq 'Desktop') { Write-Output $binary; return }
$installed = Get-Content -Raw -LiteralPath "$root\installed.json" | ConvertFrom-Json
if ($installed.sha256 -ne (Get-FileHash -LiteralPath $binary).Hash) { throw 'Cannot verify installed OneBoard. Check the core installation.' }

if ($Client -eq 'Dsh') {
    $cli = Get-Command dsh -ErrorAction SilentlyContinue
    if (!$cli) { $cli = Join-Path $env:LOCALAPPDATA 'Programs\DeepSeek Harness\resources\runtime\cli\bin\dsh.cmd' }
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
