# Greenwich and Tehran Digital Clock

A VHDL-2008 digital clock with a shared six-digit seven-segment display. It shows Greenwich or Tehran time in 12-hour or 24-hour format, a preset countdown, or a stopwatch. The clock and both timers run independently of the selected view. The daily alarm always uses Tehran time.

[Source ZIP](https://github.com/nothingness-dev/vhdl-digital-clock/archive/refs/heads/main.zip) · [Verification report](docs/verification.pdf) · [Requirements checklist](docs/requirements.md)

![GTKWave screenshot showing the Greenwich display change from 11:59:59 AM to 12:00:00 PM at 45 ns.](docs/images/display-gtkwave.jpg)

*GTKWave capture of the GHDL integration run. At 45 ns, the Greenwich clock changes from 11:59:59 AM to 12:00:00 PM.*

## Run the simulation

Install [GHDL](https://github.com/ghdl/ghdl/releases) and confirm that `ghdl --version` works from PowerShell. The tests were run with GHDL 6.1.0 in VHDL-2008 mode. Run all stages available on the current branch from the repository root.

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\check_stage.ps1
~~~

On Windows with PowerShell 7, replace `powershell` with `pwsh`. Pass `-Stage` to run a single stage. The following command runs the two integration tests from stage 5.

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\check_stage.ps1 -Stage 5
~~~

If GHDL is installed outside `PATH`, pass its executable path with `-Ghdl`. Each stage prints `PASS stage N` when its self-checking testbenches succeed and writes GHW and VCD waveforms to `build/stageN/`. A failed test produces a nonzero exit code.

## Development stages

Each stage has a runnable snapshot. The complete design is on `main` and stage 5.

| Stage | Focus | Branch | Notes |
| --- | --- | --- | --- |
| 1 · Timekeeping | Divider, city offset, minute carry and midnight rollover | [stage-1-timekeeping](https://github.com/nothingness-dev/vhdl-digital-clock/tree/stage-1-timekeeping) | [Stage 1 results](docs/stage-1.md) |
| 2 · Display | Seven-segment encoding, 12/24-hour mode and view selection | [stage-2-display](https://github.com/nothingness-dev/vhdl-digital-clock/tree/stage-2-display) | [Stage 2 results](docs/stage-2.md) |
| 3 · Timers | Countdown and stopwatch controls, completion and saturation | [stage-3-timers](https://github.com/nothingness-dev/vhdl-digital-clock/tree/stage-3-timers) | [Stage 3 results](docs/stage-3.md) |
| 4 · Daily alarm | Tehran schedule, acknowledgment, disable and rearm | [stage-4-alarm](https://github.com/nothingness-dev/vhdl-digital-clock/tree/stage-4-alarm) | [Stage 4 results](docs/stage-4.md) |
| 5 · Integration | System behavior and a full simulated day | [stage-5-integration](https://github.com/nothingness-dev/vhdl-digital-clock/tree/stage-5-integration) | [Stage 5 results](docs/stage-5.md) |

## Verification and waveforms

All six testbenches pass. The [full-day test](sim/tb_full_day.vhd) checks the six displayed digits in both cities at every second through both midnight rollovers. The testbench also verifies two Tehran alarms 86,400 simulated seconds apart.

![GTKWave screenshot of the GHDL integration run showing display selection, timer counters, alarm acknowledgment, alarm active, and countdown completion.](docs/images/integration-gtkwave.jpg)

The [integration test](sim/tb_digital_clock.vhd) moves from Tehran midnight at marker A (65 ns) to an active alarm in stopwatch view at B (75 ns). Acknowledgment clears the alarm at C (95 ns). The countdown finishes in clock view at D (125 ns).

Open `build/stage5/tb_digital_clock.vcd` in GTKWave and display `shown_bcd` in hexadecimal to read all six digits as `HHMMSS`. Use `tb_digital_clock.ghw` from the same directory to inspect the individual segment buses and VHDL records.

## Design and controls

The [top-level entity](rtl/digital_clock.vhd) uses one rising-edge clock and a synchronous active-high reset. Set `CLOCK_HZ` to the input clock frequency, which defaults to 50 MHz. The integration test sets it to 2, so every two rising edges represent one simulated second. The block diagram shows how the time and timer values feed the display and alarm.

~~~mermaid
flowchart LR
    Tick["Second enable"] --> Time["Timekeeper"]
    Tick --> Timers["Countdown and stopwatch"]
    Time -->|"Greenwich and Tehran"| Display["Six-digit display"]
    Timers --> Display
    Time -->|"Tehran"| Alarm["Daily alarm"]
~~~

| Control | Behavior |
| --- | --- |
| `reset`, `set_utc`, `utc_preset` | Reset sets Greenwich to 00:00:00 and Tehran to 03:30:00. Pulse `set_utc` with a preset from 0 to 86,399 seconds to set Greenwich time. |
| `select_tehran`, `format_12h` | High selects Tehran or 12-hour time, respectively. Low selects Greenwich or 24-hour time. Tehran uses a fixed +03:30 offset. |
| `view_select` | `00` and `11` show the clock, `01` the countdown, and `10` the stopwatch. |
| `digits`, `am_pm_valid`, `pm` | Six active-high `abcdefg` buses show `HHMMSS` from left to right. In 12-hour clock view, `am_pm_valid=1` and `pm` indicates AM (0) or PM (1). |
| `countdown_preset`, `countdown_load`, `countdown_run` | Load a duration from 0 to 359,999 seconds and run or pause the timer. When a positive duration expires, `countdown_done` stays high until the next load or reset. |
| `stopwatch_run`, `stopwatch_clear` | Run, pause, or clear the stopwatch. It holds at its maximum of 99:59:59. |
| `alarm_hour`, `alarm_minute`, `alarm_enable`, `alarm_ack` | Set a 24-hour Tehran time and enable the alarm. Acknowledge, disable, or reset to clear `alarm_active`. |

The [stage 5 notes](docs/stage-5.md) list the full port contract and signal priorities.

## Course archive

The course brief specifies `MiniProject_StudentID_StudentName.zip` containing `MiniProject_StudentID_StudentName.pdf`, the VHDL design and testbenches, and a README. The student report covers design decisions, waveform analysis, and the disclosure required by the course's AI-use rules.
