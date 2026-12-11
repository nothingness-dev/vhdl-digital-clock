library ieee;
use ieee.std_logic_1164.all;
use work.clock_types.all;

entity timekeeper is
  port (
    clk          : in  std_logic;
    reset        : in  std_logic;
    tick_1s      : in  std_logic;
    set_utc      : in  std_logic;
    utc_preset   : in  day_seconds_t;
    utc_time     : out time_fields_t;
    tehran_time  : out time_fields_t
  );
end entity;

architecture rtl of timekeeper is
  constant TEHRAN_OFFSET : positive := 3 * 3600 + 30 * 60;
  signal utc_seconds : day_seconds_t := 0;
begin
  utc_time    <= split_time(utc_seconds);
  tehran_time <= split_time((utc_seconds + TEHRAN_OFFSET) mod SECONDS_PER_DAY);

  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        utc_seconds <= 0;
      elsif set_utc = '1' then
        utc_seconds <= utc_preset;
      elsif tick_1s = '1' then
        if utc_seconds = day_seconds_t'high then
          utc_seconds <= 0;
        else
          utc_seconds <= utc_seconds + 1;
        end if;
      end if;
    end if;
  end process;
end architecture;
