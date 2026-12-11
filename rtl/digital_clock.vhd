library ieee;
use ieee.std_logic_1164.all;
use work.clock_types.all;
use work.display_types.all;

entity digital_clock is
  generic (CLOCK_HZ : positive := 50_000_000);
  port (
    clk               : in  std_logic;
    reset             : in  std_logic;
    set_utc           : in  std_logic;
    utc_preset        : in  day_seconds_t;
    select_tehran     : in  std_logic;
    format_12h        : in  std_logic;
    view_select       : in  view_select_t;
    countdown_load    : in  std_logic;
    countdown_preset  : in  timer_seconds_t;
    countdown_run     : in  std_logic;
    stopwatch_clear   : in  std_logic;
    stopwatch_run     : in  std_logic;
    alarm_hour        : in  hour_t;
    alarm_minute      : in  minute_t;
    alarm_enable      : in  std_logic;
    alarm_ack         : in  std_logic;
    digits            : out display_t;
    am_pm_valid       : out std_logic;
    pm                : out std_logic;
    countdown_done    : out std_logic;
    alarm_active      : out std_logic
  );
end entity;

architecture structural of digital_clock is
  signal tick_1s     : std_logic;
  signal utc_time    : time_fields_t;
  signal tehran_time : time_fields_t;
  signal countdown   : time_fields_t;
  signal stopwatch   : time_fields_t;
begin
  divider : entity work.second_tick
    generic map (CLOCK_HZ => CLOCK_HZ)
    port map (clk => clk, reset => reset, tick_1s => tick_1s);

  clock_core : entity work.timekeeper
    port map (
      clk => clk, reset => reset, tick_1s => tick_1s,
      set_utc => set_utc, utc_preset => utc_preset,
      utc_time => utc_time, tehran_time => tehran_time
    );

  timers : entity work.interval_timers
    port map (
      clk => clk, reset => reset, tick_1s => tick_1s,
      countdown_load => countdown_load, countdown_preset => countdown_preset,
      countdown_run => countdown_run, stopwatch_clear => stopwatch_clear,
      stopwatch_run => stopwatch_run, countdown => countdown,
      stopwatch => stopwatch, countdown_done => countdown_done
    );

  display : entity work.clock_display
    port map (
      utc_time => utc_time, tehran_time => tehran_time,
      countdown => countdown, stopwatch => stopwatch,
      select_tehran => select_tehran, format_12h => format_12h,
      view_select => view_select, digits => digits, am_pm_valid => am_pm_valid, pm => pm
    );

  alarm : entity work.daily_alarm
    port map (
      clk => clk, reset => reset, tehran_time => tehran_time,
      alarm_hour => alarm_hour, alarm_minute => alarm_minute,
      alarm_enable => alarm_enable, alarm_ack => alarm_ack, alarm_active => alarm_active
    );
end architecture;
