# Run from the same directory for each comparison. Git status affects prompt cost.
param([ValidateRange(1, 50)][int]$Runs = 5)

$oldTerm = $env:TERM
try {
    if ($env:TERM -eq 'dumb') { $env:TERM = 'xterm-256color' }
    $samples = foreach ($run in 1..$Runs) {
        foreach ($mode in 'Bare', 'Profile') {
            $flags = if ($mode -eq 'Bare') { '-NoProfile' } else { '-NoLogo' }
            $timer = [Diagnostics.Stopwatch]::StartNew()
            & "$PSHOME\pwsh.exe" $flags -Command 'prompt | Out-Null' | Out-Null
            $timer.Stop()
            if ($LASTEXITCODE) { throw "PowerShell exited with $LASTEXITCODE" }
            [pscustomobject]@{ Mode = $mode; Milliseconds = $timer.ElapsedMilliseconds }
        }
    }
    foreach ($group in ($samples | Group-Object Mode)) {
        $ms = $group.Group.Milliseconds | Sort-Object
        $mid = [math]::Floor($Runs / 2)
        [pscustomobject]@{
            Mode = $group.Name
            MedianMs = ($ms[$mid] + $ms[$Runs - 1 - $mid]) / 2
            SamplesMs = $group.Group.Milliseconds -join ', '
        }
    }
} finally {
    $env:TERM = $oldTerm
}
