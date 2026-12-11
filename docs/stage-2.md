# Stage 2 — Seven-segment display

The [display driver](../rtl/clock_display.vhd) emits six active-high segment buses, ordered left to right as `HHMMSS`. The bits on each bus follow the `abcdefg` order, and leading zeroes are always shown.

| Simulation time | Observed result |
| --- | --- |
| 10 ns | The 24-hour clock shows midnight as 00:00:00. |
| 20 and 30 ns | The 12-hour clock shows midnight as 12:00:00 AM and noon as 12:00:00 PM. |
| 40 and 50 ns | Greenwich evening and Tehran morning both show the correct AM/PM indicator. |
| 60 and 70 ns | Countdown 12:34:56 and stopwatch 98:07:00 appear with the AM/PM indicator disabled. |
| 80 ns | View `11` returns to the clock. |

The [testbench](../sim/tb_clock_display.vhd) verifies the pattern for all ten digits. Open `build/stage2/tb_clock_display.ghw` and inspect the `digits` array with `view_select`, `format_12h`, `am_pm_valid`, and `pm`.
