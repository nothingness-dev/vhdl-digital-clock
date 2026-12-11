# Stage 3 — Countdown and stopwatch

The [timer module](../rtl/interval_timers.vhd) has two independent counters. A high run input allows that counter to change on a second enable. A low run input pauses it. Loading the countdown or clearing the stopwatch takes priority over a simultaneous tick for that counter.

| Simulation time | Observed result |
| --- | --- |
| 35–46 ns | On an enabled tick, countdown changes from 60 to 59 and the stopwatch reaches 1. Both hold when the next tick is suppressed. |
| 55–86 ns | A new countdown of 2 is loaded. Pause and resume act independently. The countdown reaches zero and asserts `countdown_done` while a clear returns the stopwatch to zero. |
| 105 ns to the end | Loading zero clears the completion flag. The stopwatch holds at 99:59:59, and reset clears both counters. |

The [testbench](../sim/tb_interval_timers.vhd) passes at 3,600,106 ns. Open `build/stage3/tb_interval_timers.vcd` and zoom to 0–120 ns for the controls. Inspect `dut.elapsed` near the end for saturation.
