library ieee;
use ieee.std_logic_1164.all;
use work.clock_types.all;

package display_types is
  subtype segments_t is std_logic_vector(6 downto 0);
  type display_t is array (0 to 5) of segments_t;
  subtype view_select_t is std_logic_vector(1 downto 0);
  constant VIEW_CLOCK     : view_select_t := "00";
  constant VIEW_COUNTDOWN : view_select_t := "01";
  constant VIEW_STOPWATCH : view_select_t := "10";
end package;

library ieee;
use ieee.std_logic_1164.all;
use work.clock_types.all;
use work.display_types.all;

entity clock_display is
  port (
    utc_time       : in  time_fields_t;
    tehran_time    : in  time_fields_t;
    countdown      : in  time_fields_t;
    stopwatch      : in  time_fields_t;
    select_tehran  : in  std_logic;
    format_12h     : in  std_logic;
    view_select    : in  view_select_t;
    digits         : out display_t;
    am_pm_valid    : out std_logic;
    pm             : out std_logic
  );
end entity;

architecture rtl of clock_display is
  function encode(digit : natural) return segments_t is
  begin
    -- Active high, from segment a (MSB) to segment g (LSB).
    case digit is
      when 0 => return "1111110";
      when 1 => return "0110000";
      when 2 => return "1101101";
      when 3 => return "1111001";
      when 4 => return "0110011";
      when 5 => return "1011011";
      when 6 => return "1011111";
      when 7 => return "1110000";
      when 8 => return "1111111";
      when 9 => return "1111011";
      when others => return "0000000";
    end case;
  end function;

  signal local_time : time_fields_t;
  signal civil_time : time_fields_t;
  signal shown_time : time_fields_t;
begin
  local_time <= tehran_time when select_tehran = '1' else utc_time;

  process (all)
    variable formatted : time_fields_t;
  begin
    formatted := local_time;
    if format_12h = '1' then
      formatted.hours := local_time.hours mod 12;
      if formatted.hours = 0 then
        formatted.hours := 12;
      end if;
    end if;
    civil_time <= formatted;
  end process;

  with view_select select
    shown_time <= countdown when VIEW_COUNTDOWN,
                  stopwatch when VIEW_STOPWATCH,
                  civil_time when others;

  am_pm_valid <= '1' when format_12h = '1' and
                          view_select /= VIEW_COUNTDOWN and view_select /= VIEW_STOPWATCH
                 else '0';
  pm <= '1' when am_pm_valid = '1' and local_time.hours >= 12 else '0';

  digits(0) <= encode(shown_time.hours / 10);
  digits(1) <= encode(shown_time.hours mod 10);
  digits(2) <= encode(shown_time.minutes / 10);
  digits(3) <= encode(shown_time.minutes mod 10);
  digits(4) <= encode(shown_time.seconds / 10);
  digits(5) <= encode(shown_time.seconds mod 10);
end architecture;
