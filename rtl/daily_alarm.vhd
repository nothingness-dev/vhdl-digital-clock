library ieee;
use ieee.std_logic_1164.all;
use work.clock_types.all;

entity daily_alarm is
  port (
    clk          : in  std_logic;
    reset        : in  std_logic;
    tehran_time  : in  time_fields_t;
    alarm_hour   : in  hour_t;
    alarm_minute : in  minute_t;
    alarm_enable : in  std_logic;
    alarm_ack    : in  std_logic;
    alarm_active : out std_logic
  );
end entity;

architecture rtl of daily_alarm is
  constant MINUTES_PER_DAY : positive := 24 * 60;
  signal current_minute  : natural range 0 to MINUTES_PER_DAY - 1;
  signal previous_minute : natural range 0 to MINUTES_PER_DAY := MINUTES_PER_DAY;
begin
  current_minute <= tehran_time.hours * 60 + tehran_time.minutes;

  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        previous_minute <= MINUTES_PER_DAY;
        alarm_active <= '0';
      else
        previous_minute <= current_minute;
        if alarm_enable = '0' or alarm_ack = '1' then
          alarm_active <= '0';
        elsif current_minute /= previous_minute and
              tehran_time.hours = alarm_hour and tehran_time.minutes = alarm_minute then
          alarm_active <= '1';
        end if;
      end if;
    end if;
  end process;
end architecture;
