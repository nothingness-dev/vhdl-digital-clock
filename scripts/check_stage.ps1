[CmdletBinding()]
param(
    [ValidateRange(1, 5)]
    [int] $Stage,

    [string] $Ghdl = 'ghdl'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$ghdlExecutable = (Get-Command $Ghdl -CommandType Application | Select-Object -First 1).Source

$plan = @(
    [pscustomobject] @{ Name = 'Timekeeping'; Units = @('clock_types', 'second_tick', 'timekeeper'); Benches = @('tb_timekeeper') }
    [pscustomobject] @{ Name = 'Display'; Units = @('clock_display'); Benches = @('tb_clock_display') }
    [pscustomobject] @{ Name = 'Timers'; Units = @('interval_timers'); Benches = @('tb_interval_timers') }
    [pscustomobject] @{ Name = 'Daily alarm'; Units = @('daily_alarm'); Benches = @('tb_daily_alarm') }
    [pscustomobject] @{ Name = 'Integration'; Units = @('digital_clock'); Benches = @('tb_digital_clock', 'tb_full_day') }
)

if ($PSBoundParameters.ContainsKey('Stage')) {
    if ($Stage -gt $plan.Count) {
        throw "Stage $Stage is unavailable in this branch. Available stages: 1 to $($plan.Count)."
    }
    $selectedStages = @($Stage)
} else {
    $selectedStages = 1..$plan.Count
}

function Invoke-Ghdl {
    param([string[]] $Arguments)

    & $ghdlExecutable @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "GHDL exited with code $LASTEXITCODE during $($Arguments[0])."
    }
}

foreach ($number in $selectedStages) {
    $current = $plan[$number - 1]
    $sources = foreach ($step in $plan[0..($number - 1)]) {
        foreach ($unit in $step.Units) {
            Join-Path (Join-Path $root 'rtl') "$unit.vhd"
        }
    }
    $benches = foreach ($bench in $current.Benches) {
        Join-Path (Join-Path $root 'sim') "$bench.vhd"
    }
    $build = Join-Path (Join-Path $root 'build') "stage$number"
    New-Item -ItemType Directory -Force -Path $build | Out-Null

    Write-Host "Stage $number - $($current.Name)"
    Push-Location -LiteralPath $build
    try {
        Invoke-Ghdl -Arguments (@('-a', '--std=08') + $sources + $benches)
        foreach ($bench in $current.Benches) {
            Invoke-Ghdl -Arguments @('-e', '--std=08', $bench)
            Invoke-Ghdl -Arguments @(
                '-r', '--std=08', $bench, '--assert-level=error',
                "--wave=$bench.ghw", "--vcd=$bench.vcd"
            )
        }
    } finally {
        Pop-Location
    }
    Write-Host "PASS stage $number - waveforms in $build"
}
