library ieee;
use ieee.std_logic_1164.all;
use work.clock_types.all;

entity interval_timers is
  port (
    clk               : in  std_logic;
    reset             : in  std_logic;
    tick_1s           : in  std_logic;
    countdown_load    : in  std_logic;
    countdown_preset  : in  timer_seconds_t;
    countdown_run     : in  std_logic;
    stopwatch_clear   : in  std_logic;
    stopwatch_run     : in  std_logic;
    countdown        : out time_fields_t;
    stopwatch        : out time_fields_t;
    countdown_done   : out std_logic
  );
end entity;

architecture rtl of interval_timers is
  signal remaining : timer_seconds_t := 0;
  signal elapsed   : timer_seconds_t := 0;
begin
  countdown <= split_time(remaining);
  stopwatch <= split_time(elapsed);

  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        remaining <= 0;
        countdown_done <= '0';
      elsif countdown_load = '1' then
        remaining <= countdown_preset;
        countdown_done <= '0';
      elsif tick_1s = '1' and countdown_run = '1' and remaining > 0 then
        remaining <= remaining - 1;
        if remaining = 1 then
          countdown_done <= '1';
        end if;
      end if;
    end if;
  end process;

  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' or stopwatch_clear = '1' then
        elapsed <= 0;
      elsif tick_1s = '1' and stopwatch_run = '1' and elapsed < timer_seconds_t'high then
        elapsed <= elapsed + 1;
      end if;
    end if;
  end process;
end architecture;
