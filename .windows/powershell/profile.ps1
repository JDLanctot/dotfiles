[Diagnostics.CodeAnalysis.SuppressMessageAttribute("PSAvoidUsingInvokeExpression", "", Justification = "Starship and zoxide emit initialization code for the current interactive session.")]
param()

$env:EDITOR = "code"
$env:VISUAL = "code"
$env:STARSHIP_CONFIG = "$HOME\.starship\starship.toml"
$env:STARSHIP_DISTRO = "者 "
Invoke-Expression (starship init powershell --print-full-init | Out-String)

Invoke-Expression (zoxide init powershell | Out-String)

# Let PSFzf own subsequent key presses. Invoke its matching handler immediately
# so the first shortcut works even when the module hasn't been loaded yet.
function Invoke-FirstFzfKey([string]$handler) {
    $module = Import-Module PSFzf -Global -PassThru -ErrorAction Stop
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r' -PSReadlineChordSetLocation 'Alt+c'
    & $module { param($name) & $name } $handler
}
Set-PSReadLineKeyHandler -Chord Ctrl+t -BriefDescription 'Fzf Provider Select' -ScriptBlock {
    Invoke-FirstFzfKey Invoke-FzfPsReadlineHandlerProvider
}
Set-PSReadLineKeyHandler -Chord Ctrl+r -BriefDescription 'Fzf Reverse History Select' -ScriptBlock {
    Invoke-FirstFzfKey Invoke-FzfPsReadlineHandlerHistory
}
Set-PSReadLineKeyHandler -Chord Alt+c -BriefDescription 'Fzf Set Location' -ScriptBlock {
    Invoke-FirstFzfKey Invoke-FzfPsReadlineHandlerSetLocation
}

# Faster moving
function .. { Set-Location .. }

# Only open an editor after a selection.
function fzn { $file = fzf --preview="bat --color=always {}"; if ($file) { nvim -- $file } }
function fzc { $file = fzf --preview="bat --color=always {}"; if ($file) { code $file } }

# uv + Ruff
function ua {
    param([ValidateNotNullOrEmpty()][string]$envName = '.venv')
    # Bare names are shared across projects. Use .\name for a local path.
    if ($envName -match '^[a-zA-Z0-9_-][a-zA-Z0-9_.-]*$') {
        $envName = Join-Path "$env:LOCALAPPDATA\uv\envs" $envName
    }
    $activate = Join-Path $envName 'Scripts\Activate.ps1'
    if (!(Test-Path -LiteralPath $activate -PathType Leaf)) {
        if (Test-Path -LiteralPath $envName) { throw "Missing $activate. Refusing to replace an existing directory." }
        uv venv --managed-python -- $envName
        if ($LASTEXITCODE) { throw "uv could not create $envName" }
    }
    . $activate
}
function uaz {
    param([Parameter(Mandatory)][string]$envName)
    $target = $envName
    if (!(Test-Path -LiteralPath $target -PathType Container)) {
        $target = zoxide query -- $envName
        if ($LASTEXITCODE -or !$target) { throw "No directory found for $envName" }
    }
    Set-Location -LiteralPath $target -ErrorAction Stop
    ua
}
Set-Alias ca ua
Set-Alias caz uaz
function uvenvs {
    Get-ChildItem -LiteralPath "$env:LOCALAPPDATA\uv\envs" -Directory -ErrorAction Ignore |
        Where-Object { Test-Path -LiteralPath "$($_.FullName)\pyvenv.cfg" } |
        Select-Object -ExpandProperty Name
}

# Unseeded uv environments have no pip.exe. Never fall through to a parent pip.
function pip {
    if ($env:VIRTUAL_ENV -and !(Test-Path -LiteralPath "$env:VIRTUAL_ENV\Scripts\pip.exe")) {
        uv pip @args
    } else {
        python -m pip @args
    }
}
function uvs { uv sync @args }
function uvr { uv run @args }
function uvt { uv run pytest @args }
function rufffix {
    uv run ruff check . --fix
    if ($LASTEXITCODE -eq 0) {
        uv run ruff format .
    }
}

# Enhanced Listing
function ll {eza -ll}
function la {eza -la}
function lsize { eza -ls @args }

# Git Shortcuts
function gs { git status }
function ga { git add . }
function gcommit { git commit -m "$args" }
function gpush { git push @args }
function g { __zoxide_z github }
function gcl { git clone @args }
function gcom {
    git add .
    git commit -m "$args"
}

# Quick Access to System Information
function sysinfo { Get-ComputerInfo }
# Limit only the requested command and its children. Leave interactive defaults alone.
function balanced {
    $Command = $args[0]
    $arguments = @($args | Select-Object -Skip 1)
    if (!$Command) { throw 'Usage: balanced <command> [arguments]' }
    $workers = [math]::Max(1, [math]::Floor([Environment]::ProcessorCount / 2))
    $saved = @{}
    try {
        foreach ($key in 'OMP_NUM_THREADS','OPENBLAS_NUM_THREADS','MKL_NUM_THREADS','NUMEXPR_NUM_THREADS',
            'RAYON_NUM_THREADS','CARGO_BUILD_JOBS','CMAKE_BUILD_PARALLEL_LEVEL','GOMAXPROCS',
            'VITEST_MAX_THREADS','VITEST_MAX_FORKS','PYTEST_XDIST_AUTO_NUM_WORKERS') {
            $saved[$key] = [Environment]::GetEnvironmentVariable($key)
            if (!$saved[$key] -or ($saved[$key] -as [int]) -gt $workers) {
                [Environment]::SetEnvironmentVariable($key, "$workers")
            }
        }
        & $Command @arguments
    } finally {
        foreach ($key in $saved.Keys) {
            [Environment]::SetEnvironmentVariable($key, $saved[$key])
        }
    }
}
function topcpu {
    param([ValidateRange(1,60)][int]$Seconds = 3)
    $before = @{}
    Get-Process | ForEach-Object { $before[$_.Id] = $_.CPU }
    $timer = [Diagnostics.Stopwatch]::StartNew()
    Start-Sleep -Seconds $Seconds
    $capacity = $timer.Elapsed.TotalSeconds * [Environment]::ProcessorCount
    Get-Process | Where-Object { $null -ne $before[$_.Id] -and $null -ne $_.CPU } |
        Select-Object Id, ProcessName, @{n='CPUPercent'; e={
            [math]::Round(100 * ($_.CPU - $before[$_.Id]) / $capacity, 1)
        }}, @{n='MemoryMiB'; e={ [int]($_.WorkingSet64 / 1MB) }} |
        Sort-Object CPUPercent -Descending | Select-Object -First 10
}

# Clipboard Utilities
function cpy { Set-Clipboard $args[0] }
function pst { Get-Clipboard }

# Neofetch
function ff { fastfetch }

# Clear corrupted SHADA Files
function cltmp {
    param(
        [string]$Path = (Join-Path $env:LOCALAPPDATA 'nvim-data\shada')
    )

    # Get all files that match the pattern 'main.shada.tmp.*'
    $files = Get-ChildItem -Path $Path -Filter "main.shada.tmp.*" -File -ErrorAction SilentlyContinue

    # Remove all matching files if found
    if ($files) {
        Remove-Item -Path $files.FullName -Force
    }
}

$env:FZF_DEFAULT_COMMAND = 'ag --hidden --ignore .git -l -g ""'

# Import the Chocolatey Profile that contains the necessary code to enable
# tab-completions to function for `choco`.
# Be aware that if you are missing these lines from your profile, tab completion
# for `choco` will not function.
# See https://ch0.co/tab-completion for details.
$ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if (Test-Path($ChocolateyProfile)) {
  Import-Module "$ChocolateyProfile"
}

# Skill Foundry - conda-style skill/agent category activation
$ClaudeCategoriesScript = "$HOME\Skill Foundry\tools\claude-categories.ps1"
if (Test-Path $ClaudeCategoriesScript) { . $ClaudeCategoriesScript }

# On Windows, Ctrl+C on `pnpm dev` can orphan sst.exe / node children, leaving
# multiple orchestrators fighting over Pulumi state ("Access is denied" on
# deploy). These find/kill them. Pass -Match to scope to a repo (default: legal-locker).
function sstps {
    param([string]$Match = 'legal-locker')
    Get-CimInstance Win32_Process | Where-Object {
        (($_.Name -eq 'sst.exe') -or
         ($_.Name -eq 'node.exe' -and $_.CommandLine -match 'sst[\\/]bin[\\/]sst\.mjs')) -and
        $_.CommandLine -match $Match
    } | Select-Object ProcessId, Name, CommandLine
}

function sstkill {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute("PSAvoidUsingWriteHost", "", Justification = "Display color-coded process status without writing to the pipeline.")]
    param([string]$Match = 'legal-locker')
    $procs = Get-CimInstance Win32_Process | Where-Object {
        (($_.Name -eq 'sst.exe') -or
         ($_.Name -eq 'node.exe' -and $_.CommandLine -match 'sst[\\/]bin[\\/]sst\.mjs')) -and
        $_.CommandLine -match $Match
    }
    if (-not $procs) { Write-Host "No SST processes matching '$Match'." -ForegroundColor Green; return }
    foreach ($p in $procs) {
        try {
            Stop-Process -Id $p.ProcessId -Force -ErrorAction Stop
            Write-Host "killed $($p.ProcessId) $($p.Name)" -ForegroundColor Yellow
        } catch {
            Write-Host "could not kill $($p.ProcessId): $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

function sstdev {
    sstkill
    Start-Sleep -Seconds 1
    pnpm dev
}
