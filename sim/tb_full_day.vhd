library ieee;
use ieee.std_logic_1164.all;
use std.env.all;
use work.display_types.all;

entity tb_full_day is
end entity;

architecture test of tb_full_day is
  signal clk           : std_logic := '0';
  signal reset         : std_logic := '1';
  signal select_tehran : std_logic := '0';
  signal alarm_ack     : std_logic := '0';
  signal alarm_active  : std_logic;
  signal digits        : display_t;

  type digit_table_t is array (0 to 9) of segments_t;
  constant DIGIT_PATTERN : digit_table_t := (
    "1111110", "0110000", "1101101", "1111001", "0110011",
    "1011011", "1011111", "1110000", "1111111", "1111011"
  );
  constant DAY_LENGTH : positive := 86400;
  constant FIRST_RING : positive := 61;
  constant NEXT_RING  : positive := FIRST_RING + DAY_LENGTH;

  function expected_digits(seconds_since_midnight : natural) return display_t is
    variable hours   : natural := seconds_since_midnight / 3600;
    variable minutes : natural := (seconds_since_midnight / 60) mod 60;
    variable seconds : natural := seconds_since_midnight mod 60;
  begin
    return (DIGIT_PATTERN(hours / 10), DIGIT_PATTERN(hours mod 10),
            DIGIT_PATTERN(minutes / 10), DIGIT_PATTERN(minutes mod 10),
            DIGIT_PATTERN(seconds / 10), DIGIT_PATTERN(seconds mod 10));
  end function;
begin
  clk <= not clk after 5 ns;

  dut : entity work.digital_clock
    generic map (CLOCK_HZ => 1)
    port map (
      clk => clk, reset => reset, set_utc => '0', utc_preset => 0,
      select_tehran => select_tehran, format_12h => '0', view_select => VIEW_CLOCK,
      countdown_load => '0', countdown_preset => 0, countdown_run => '0',
      stopwatch_clear => '0', stopwatch_run => '0',
      alarm_hour => 3, alarm_minute => 31, alarm_enable => '1', alarm_ack => alarm_ack,
      digits => digits, am_pm_valid => open, pm => open,
      countdown_done => open, alarm_active => alarm_active
    );

  stimulus : process
    procedure step is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;
  begin
    step;
    assert digits = expected_digits(0) and alarm_active = '0'
      report "Unexpected outputs after reset" severity failure;
    reset <= '0';

    -- Check both cities through their natural rollovers and both alarm events.
    -- The alarm observes the new 03:31 minute one edge after the clock enters it.
    for elapsed in 1 to NEXT_RING + 1 loop
      step;
      if elapsed = FIRST_RING or elapsed = NEXT_RING then
        assert alarm_active = '1'
          report "Missed Tehran 03:31 alarm at elapsed second " & integer'image(elapsed)
          severity failure;
        alarm_ack <= '1';
      else
        assert alarm_active = '0'
          report "Alarm active outside its expected edge at second " & integer'image(elapsed)
          severity failure;
        alarm_ack <= '0';
      end if;

      select_tehran <= '0';
      wait for 1 ns;
      assert digits = expected_digits(elapsed mod DAY_LENGTH)
        report "Incorrect Greenwich digits at second " & integer'image(elapsed)
        severity failure;

      select_tehran <= '1';
      wait for 1 ns;
      assert digits = expected_digits((elapsed + 12600) mod DAY_LENGTH)
        report "Incorrect Tehran digits at second " & integer'image(elapsed)
        severity failure;
    end loop;

    report "PASS: both city displays through a full simulated day and two natural Tehran alarm events";
    finish;
  end process;
end architecture;
