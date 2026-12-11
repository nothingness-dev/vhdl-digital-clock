library ieee;
use ieee.std_logic_1164.all;
use std.env.all;
use work.clock_types.all;
use work.display_types.all;

entity tb_clock_display is
end entity;

architecture test of tb_clock_display is
  signal utc_time      : time_fields_t := (0, 0, 0);
  signal select_tehran : std_logic := '0';
  signal format_12h    : std_logic := '0';
  signal view_select   : view_select_t := VIEW_CLOCK;
  signal digits        : display_t;
  signal am_pm_valid   : std_logic;
  signal pm            : std_logic;

  constant PATTERNS : display_t := (
    "1111110", "0110000", "1101101", "1111001", "0110011", "1011011"
  );
begin
  dut : entity work.clock_display
    port map (utc_time => utc_time, tehran_time => (3, 30, 0),
              countdown => (12, 34, 56), stopwatch => (98, 7, 0),
              select_tehran => select_tehran, format_12h => format_12h,
              view_select => view_select, digits => digits,
              am_pm_valid => am_pm_valid, pm => pm);

  stimulus : process
    procedure expect_display(expected : display_t; valid, afternoon : std_logic) is
    begin
      wait for 10 ns;
      assert digits = expected report "Unexpected seven-segment pattern" severity failure;
      assert am_pm_valid = valid and pm = afternoon report "Unexpected AM/PM" severity failure;
    end procedure;
  begin
    expect_display((others => PATTERNS(0)), '0', '0');
    format_12h <= '1';
    expect_display((PATTERNS(1), PATTERNS(2), others => PATTERNS(0)), '1', '0');
    utc_time <= (12, 0, 0);
    expect_display((PATTERNS(1), PATTERNS(2), others => PATTERNS(0)), '1', '1');
    utc_time <= (23, 45, 59);
    expect_display((PATTERNS(1), PATTERNS(1), PATTERNS(4), PATTERNS(5),
                    PATTERNS(5), "1111011"), '1', '1');
    select_tehran <= '1';
    expect_display((PATTERNS(0), PATTERNS(3), PATTERNS(3), others => PATTERNS(0)), '1', '0');

    view_select <= VIEW_COUNTDOWN;
    expect_display((PATTERNS(1), PATTERNS(2), PATTERNS(3), PATTERNS(4),
                    PATTERNS(5), "1011111"), '0', '0');
    view_select <= VIEW_STOPWATCH;
    expect_display(("1111011", "1111111", PATTERNS(0), "1110000",
                    PATTERNS(0), PATTERNS(0)), '0', '0');
    view_select <= "11";
    expect_display((PATTERNS(0), PATTERNS(3), PATTERNS(3), others => PATTERNS(0)), '1', '0');

    report "PASS: segment maps for all digits, view selection, city, 12/24-hour mode and AM/PM";
    finish;
  end process;
end architecture;
