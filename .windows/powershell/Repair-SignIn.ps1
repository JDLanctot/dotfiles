# Only undo the obsolete dotfiles Winlogon value, never an unfamiliar sign-in configuration.
[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference = 'Stop'
$key = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
$old = '"C:\Program Files\Rainmeter\Rainmeter.exe","C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Startup\FlowLauncher.exe","C:\Users\User\AppData\Local\FlowLauncher\app-1.18.0\Flow.Launcher.exe",C:\Windows\system32\userinit.exe,'
$current = Get-ItemPropertyValue -LiteralPath $key -Name Userinit
if ($current -ne $old) { return }
$exe = Join-Path ([Environment]::SystemDirectory) 'userinit.exe'
if ($exe -ne 'C:\Windows\System32\userinit.exe' -or !(Test-Path -LiteralPath $exe -PathType Leaf)) {
    throw 'Cannot verify the Windows sign-in executable'
}
if ($PSCmdlet.ShouldProcess($key, 'Remove legacy Rainmeter and Flow Launcher entries from Userinit')) {
    $backup = Join-Path $env:LOCALAPPDATA 'Dotfiles\Backups'
    $null = New-Item -ItemType Directory -Path $backup -Force
    $current | Out-File -LiteralPath (Join-Path $backup "Userinit-$(Get-Date -Format yyyyMMdd-HHmmss).txt") -NoClobber
    if ((Get-ItemPropertyValue -LiteralPath $key -Name Userinit) -ne $old) { throw 'Userinit changed' }
    Set-ItemProperty -LiteralPath $key -Name Userinit -Value "$exe,"
    if ((Get-ItemPropertyValue -LiteralPath $key -Name Userinit) -ne "$exe,") { throw 'Verification failed' }
}
