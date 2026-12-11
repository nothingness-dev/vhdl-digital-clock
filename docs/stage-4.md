# Stage 4 — Tehran daily alarm

The [alarm module](../rtl/daily_alarm.vhd) compares the current Tehran hour and minute with the configured schedule. When an enabled alarm enters the configured minute, its output latches high. Acknowledgment, disable, and reset clear the output.

| Simulation time | Observed result |
| --- | --- |
| 25–45 ns | The midnight alarm activates, stays high after the scheduled minute, and clears on acknowledgment. |
| 65–85 ns | The alarm reactivates at the next simulated midnight and stays low once acknowledged within that minute. |
| 105–115 ns | The alarm stays low when the scheduled minute is entered with the alarm disabled. Enabling it in the same minute leaves the output low. |
| 135 and 145 ns | The alarm activates on the next matching entry and clears when disabled. |

The [testbench](../sim/tb_daily_alarm.vhd) passes at 156 ns. In `build/stage4/tb_daily_alarm.vcd`, compare `dut.current_minute` with `alarm_enable`, `alarm_ack`, and `alarm_active`.
