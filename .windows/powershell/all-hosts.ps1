# Use a uv-managed default without marking every directory as an active project.
# Respect environments inherited from an IDE, a parent shell, or Conda.
$uvShell = "$env:LOCALAPPDATA\uv\shell\Scripts"
if (!$env:VIRTUAL_ENV -and !$env:CONDA_PREFIX -and (Test-Path -LiteralPath "$uvShell\python.exe")) {
    $pathEntries = $env:Path.Split(';') -ne $uvShell
    $env:Path = "$uvShell;" + ($pathEntries -join ';')
}

# Keep activation and completion without spawning conda.exe or activating base.
$condaHook = 'C:\tools\miniconda3\shell\condabin\conda-hook.ps1'
if (Test-Path -LiteralPath $condaHook) { . $condaHook }
