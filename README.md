# Greenwich and Tehran Digital Clock

A VHDL-2008 digital clock with a six-digit seven-segment display, switchable Greenwich and Tehran time, and 12-hour or 24-hour formatting. The same display shows a preset countdown and a stopwatch. Both timers and the clock continue in the background, and the daily alarm always uses Tehran time.

This branch contains the design through stage 4. See [main](https://github.com/nothingness-dev/vhdl-digital-clock/tree/main) for the complete clock.

## Run the simulation

Install [GHDL](https://github.com/ghdl/ghdl/releases) with VHDL-2008 support and put it on your `PATH`. From the repository root, run all stages available on the current branch.

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\check_stage.ps1
~~~

To run a single stage, pass its number. This command runs the timekeeping tests.

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\check_stage.ps1 -Stage 1
~~~

On PowerShell 7, use `pwsh -NoProfile -File ./scripts/check_stage.ps1`. Each stage prints `PASS stage N` after its self-checking tests succeed. An assertion failure ends the run with a nonzero exit code.

## Development stages

| Stage | Focus | Branch | Notes |
| --- | --- | --- | --- |
| 1 · Timekeeping | Divider, city offset, minute carry and midnight rollover | [stage-1-timekeeping](https://github.com/nothingness-dev/vhdl-digital-clock/tree/stage-1-timekeeping) | [Stage 1 results](docs/stage-1.md) |
| 2 · Display | Six digit patterns, 12/24-hour mode and view selection | [stage-2-display](https://github.com/nothingness-dev/vhdl-digital-clock/tree/stage-2-display) | [Stage 2 results](docs/stage-2.md) |
| 3 · Timers | Countdown and stopwatch controls, completion and saturation | [stage-3-timers](https://github.com/nothingness-dev/vhdl-digital-clock/tree/stage-3-timers) | [Stage 3 results](docs/stage-3.md) |
| 4 · Daily alarm | Tehran schedule, acknowledgment, disable and rearm | [stage-4-alarm](https://github.com/nothingness-dev/vhdl-digital-clock/tree/stage-4-alarm) | [Stage 4 results](docs/stage-4.md) |

Waveforms are written to `build/stageN/` in both GHW and VCD formats. Open the GHW in GTKWave to inspect VHDL arrays and records.
