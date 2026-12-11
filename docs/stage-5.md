# Stage 5 — System integration and verification

The [top-level entity](../rtl/digital_clock.vhd) uses named port maps to connect the divider, timekeeper, display, interval timers, and Tehran alarm.

## Port contract

| Port or setting | Behavior |
| --- | --- |
| `clk`, `reset`, `CLOCK_HZ` | Rising-edge clock and synchronous active-high reset. The default frequency is 50 MHz. |
| `set_utc`, `utc_preset` | Load Greenwich in seconds since midnight, from 0 to 86,399. Reset sets Greenwich to 00:00:00 and Tehran to 03:30:00. An explicit load takes priority over a same-edge tick. |
| `select_tehran`, `format_12h` | High selects Tehran or 12-hour format, respectively. Low selects Greenwich or 24-hour format. |
| `view_select`, `digits` | `00` and `11` display clock time, `01` countdown, and `10` stopwatch. Digits are active high in `abcdefg` order. |
| `am_pm_valid`, `pm` | In 12-hour clock view, valid is high and `pm` is low for AM, high for PM. Both flags are low in other formats and views. |
| `countdown_load`, `countdown_preset`, `countdown_run` | Load a duration from 0 to 359,999 seconds. Hold run high to count or low to pause. A positive duration reaching zero latches `countdown_done` until the next load or reset. |
| `stopwatch_run`, `stopwatch_clear` | Run, pause, or clear the stopwatch. It saturates at 99:59:59. |
| `alarm_hour`, `alarm_minute`, `alarm_enable`, `alarm_ack`, `alarm_active` | Set a 24-hour Tehran time. The alarm observes entry into the target minute on the following rising edge. Acknowledge, disable, or reset to clear it. |

Apply load, clear, and acknowledge as one-cycle commands. City, format, view, run, and the alarm schedule are external inputs. The project provides six parallel segment buses. Board wiring and pin assignments depend on the target display hardware.

## Results

| Testbench | Observed result |
| --- | --- |
| [Integration](../sim/tb_digital_clock.vhd) | The clock crosses noon, both timers continue behind other display views, the alarm fires in stopwatch view, the hidden countdown completes, and reset clears the state. Pass at 147 ns. |
| [Full day](../sim/tb_full_day.vhd) | Every second in both cities is checked across their natural rollovers. The Tehran alarm fires twice, exactly 86,400 simulated seconds apart. Pass at 864,628 ns. |

Both tests write GHW and VCD files to `build/stage5/`. In the integration VCD, view `shown_bcd` in hexadecimal and compare it with `view_select`, `countdown_done`, and `alarm_active`. See the GTKWave screenshots of the [noon transition](images/display-gtkwave.jpg) and [timer and alarm trace](images/integration-gtkwave.jpg), or open the [verification report](verification.pdf).
