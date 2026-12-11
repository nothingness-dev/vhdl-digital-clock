library ieee;
use ieee.std_logic_1164.all;
use std.env.all;
use work.clock_types.all;

entity tb_daily_alarm is
end entity;

architecture test of tb_daily_alarm is
  signal clk          : std_logic := '0';
  signal reset        : std_logic := '1';
  signal tehran_time  : time_fields_t := (23, 59, 59);
  signal alarm_enable : std_logic := '1';
  signal alarm_ack    : std_logic := '0';
  signal alarm_active : std_logic;
begin
  clk <= not clk after 5 ns;

  dut : entity work.daily_alarm
    port map (clk => clk, reset => reset, tehran_time => tehran_time,
              alarm_hour => 0, alarm_minute => 0, alarm_enable => alarm_enable,
              alarm_ack => alarm_ack, alarm_active => alarm_active);

  stimulus : process
    procedure expect_alarm(expected : std_logic) is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
      assert alarm_active = expected report "Unexpected alarm state" severity failure;
    end procedure;
  begin
    expect_alarm('0');
    reset <= '0';
    expect_alarm('0');

    tehran_time <= (0, 0, 0);
    expect_alarm('1');
    tehran_time <= (0, 1, 0);
    expect_alarm('1');
    alarm_ack <= '1';
    expect_alarm('0');
    alarm_ack <= '0';

    tehran_time <= (23, 59, 59);
    expect_alarm('0');
    tehran_time <= (0, 0, 0);
    expect_alarm('1');
    alarm_ack <= '1';
    expect_alarm('0');
    alarm_ack <= '0';
    tehran_time <= (0, 0, 1);
    expect_alarm('0');

    tehran_time <= (23, 59, 59);
    expect_alarm('0');
    alarm_enable <= '0';
    tehran_time <= (0, 0, 0);
    expect_alarm('0');
    alarm_enable <= '1';
    expect_alarm('0');

    tehran_time <= (23, 59, 59);
    expect_alarm('0');
    tehran_time <= (0, 0, 0);
    expect_alarm('1');
    alarm_enable <= '0';
    expect_alarm('0');

    alarm_enable <= '1';
    reset <= '1';
    expect_alarm('0');

    report "PASS: Tehran midnight, daily rearm, latch, acknowledgment and enable";
    finish;
  end process;
end architecture;
