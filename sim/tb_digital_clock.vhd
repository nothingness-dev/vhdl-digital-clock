library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;
use work.clock_types.all;
use work.display_types.all;

entity tb_digital_clock is
end entity;

architecture test of tb_digital_clock is
  signal clk                  : std_logic := '0';
  signal reset                : std_logic := '1';
  signal set_utc              : std_logic := '0';
  signal utc_preset           : day_seconds_t := 0;
  signal select_tehran        : std_logic := '0';
  signal format_12h            : std_logic := '0';
  signal view_select          : view_select_t := VIEW_CLOCK;
  signal countdown_load       : std_logic := '0';
  signal countdown_run        : std_logic := '0';
  signal stopwatch_run        : std_logic := '0';
  signal alarm_enable         : std_logic := '0';
  signal alarm_ack            : std_logic := '0';
  signal digits               : display_t;
  signal am_pm_valid          : std_logic;
  signal pm                   : std_logic;
  signal countdown_done       : std_logic;
  signal alarm_active         : std_logic;
  signal shown_bcd            : std_logic_vector(23 downto 0);
  signal seconds_ones_abcdefg : segments_t;

  type pattern_table_t is array (0 to 9) of segments_t;
  constant PATTERNS : pattern_table_t := (
    "1111110", "0110000", "1101101", "1111001", "0110011",
    "1011011", "1011111", "1110000", "1111111", "1111011"
  );

  function decode(pattern : segments_t) return std_logic_vector is
  begin
    for digit in PATTERNS'range loop
      if pattern = PATTERNS(digit) then
        return std_logic_vector(to_unsigned(digit, 4));
      end if;
    end loop;
    return "XXXX";
  end function;
begin
  clk <= not clk after 5 ns;
  seconds_ones_abcdefg <= digits(5);
  shown_bcd <= decode(digits(0)) & decode(digits(1)) & decode(digits(2))
             & decode(digits(3)) & decode(digits(4)) & decode(digits(5));

  dut : entity work.digital_clock
    generic map (CLOCK_HZ => 2)
    port map (
      clk => clk, reset => reset, set_utc => set_utc, utc_preset => utc_preset,
      select_tehran => select_tehran, format_12h => format_12h, view_select => view_select,
      countdown_load => countdown_load, countdown_preset => 3, countdown_run => countdown_run,
      stopwatch_clear => '0', stopwatch_run => stopwatch_run,
      alarm_hour => 0, alarm_minute => 0, alarm_enable => alarm_enable, alarm_ack => alarm_ack,
      digits => digits, am_pm_valid => am_pm_valid, pm => pm,
      countdown_done => countdown_done, alarm_active => alarm_active
    );

  stimulus : process
    procedure step is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;

    procedure expect_display(expected : std_logic_vector(23 downto 0);
                             valid : std_logic := '0'; afternoon : std_logic := '0') is
    begin
      assert shown_bcd = expected
        report "Expected " & to_hstring(expected) & ", got " & to_hstring(shown_bcd)
        severity failure;
      assert am_pm_valid = valid and pm = afternoon report "Unexpected AM/PM" severity failure;
    end procedure;
  begin
    step;
    expect_display(x"000000");
    assert countdown_done = '0' and alarm_active = '0' severity failure;

    reset <= '0';
    step;
    expect_display(x"000000");
    step;
    expect_display(x"000001");
    select_tehran <= '1';
    wait for 1 ns;
    expect_display(x"033001");

    select_tehran <= '0';
    format_12h <= '1';
    utc_preset <= 11 * 3600 + 59 * 60 + 59;
    set_utc <= '1';
    step;
    set_utc <= '0';
    expect_display(x"115959", '1', '0');
    step;
    expect_display(x"120000", '1', '1');

    utc_preset <= 20 * 3600 + 29 * 60 + 59;
    set_utc <= '1';
    alarm_enable <= '1';
    countdown_load <= '1';
    countdown_run <= '1';
    stopwatch_run <= '1';
    view_select <= VIEW_COUNTDOWN;
    step;
    set_utc <= '0';
    countdown_load <= '0';
    expect_display(x"000003");

    step;
    expect_display(x"000002");
    assert alarm_active = '0' report "Alarm sampled the new minute too early" severity failure;
    countdown_run <= '0';
    view_select <= VIEW_STOPWATCH;
    step;
    expect_display(x"000001");
    assert alarm_active = '1' report "Alarm missed Tehran midnight in the stopwatch view" severity failure;

    select_tehran <= '1';
    format_12h <= '0';
    step;
    expect_display(x"000002");
    assert alarm_active = '1' report "Display controls affected the alarm" severity failure;
    alarm_ack <= '1';
    step;
    alarm_ack <= '0';
    assert alarm_active = '0' severity failure;

    stopwatch_run <= '0';
    countdown_run <= '1';
    view_select <= VIEW_COUNTDOWN;
    step;
    expect_display(x"000001");
    assert countdown_done = '0' and alarm_active = '0' severity failure;

    select_tehran <= '0';
    view_select <= VIEW_CLOCK;
    step;
    expect_display(x"203002");
    step;
    expect_display(x"203003");
    assert countdown_done = '1' report "Countdown stalled behind the clock view" severity failure;

    view_select <= VIEW_COUNTDOWN;
    step;
    expect_display(x"000000");
    assert countdown_done = '1' severity failure;

    reset <= '1';
    view_select <= VIEW_STOPWATCH;
    step;
    expect_display(x"000000");
    assert countdown_done = '0' and alarm_active = '0' severity failure;
    view_select <= VIEW_CLOCK;
    select_tehran <= '1';
    wait for 1 ns;
    expect_display(x"033000");

    report "PASS: end-to-end clock, display, background timers, Tehran alarm and reset";
    finish;
  end process;
end architecture;
