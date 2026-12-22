# Disable only Discord's per-user startup entry. Leave running instances alone.
[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference = 'Stop'
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$entry = Get-ItemPropertyValue -LiteralPath $run -Name Discord -ErrorAction Ignore
if (!$entry -or !$entry.StartsWith('"' + $env:LOCALAPPDATA + '\Discord\Update.exe" --processStart Discord.exe', [StringComparison]::OrdinalIgnoreCase)) { return }
if ($PSCmdlet.ShouldProcess('Discord', 'Remove automatic launch at sign-in')) {
    $backup = Join-Path $env:LOCALAPPDATA 'Dotfiles\Backups'
    $null = New-Item -ItemType Directory -Path $backup -Force
    $entry | Set-Content -LiteralPath (Join-Path $backup 'Discord-Run.txt')
    Remove-ItemProperty -LiteralPath $run -Name Discord
}
