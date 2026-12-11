# Stage 1 — Timekeeping

The [timekeeper](../rtl/timekeeper.vhd) stores Greenwich time as seconds since midnight and derives Tehran time with a fixed +03:30 offset. The [clock divider](../rtl/second_tick.vhd) emits one enable per two rising edges during this test.

| Simulation time | Observed result |
| --- | --- |
| 5 ns | Reset sets Greenwich to 00:00:00 and Tehran to 03:30:00. |
| 25 ns | The first second enable advances both clocks by one second. |
| 45 ns | Greenwich advances from 00:00:59 to 00:01:00. |
| 65 ns | Tehran rolls to 00:00:00 as Greenwich reaches 20:30:00. |
| 85 ns | Greenwich rolls to 00:00:00 and Tehran continues to 03:30:00. |
| 105 ns | Reset takes priority over loading a preset. |

The [testbench](../sim/tb_timekeeper.vhd) passes at 106 ns. In `build/stage1/tb_timekeeper.ghw`, inspect `tick_1s`, `set_utc`, and the two time records. In the VCD, `dut.utc_seconds` and `tehran_seconds_probe` provide the corresponding counts in seconds.
