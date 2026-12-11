library ieee;
use ieee.std_logic_1164.all;
use std.env.all;
use work.clock_types.all;

entity tb_interval_timers is
end entity;

architecture test of tb_interval_timers is
  signal clk              : std_logic := '0';
  signal reset            : std_logic := '1';
  signal tick_1s          : std_logic := '1';
  signal countdown_load   : std_logic := '0';
  signal countdown_preset : timer_seconds_t := 0;
  signal countdown_run    : std_logic := '0';
  signal stopwatch_clear  : std_logic := '0';
  signal stopwatch_run    : std_logic := '0';
  signal countdown        : time_fields_t;
  signal stopwatch        : time_fields_t;
  signal countdown_done   : std_logic;
begin
  clk <= not clk after 5 ns;

  dut : entity work.interval_timers
    port map (clk => clk, reset => reset, tick_1s => tick_1s,
              countdown_load => countdown_load, countdown_preset => countdown_preset,
              countdown_run => countdown_run, stopwatch_clear => stopwatch_clear,
              stopwatch_run => stopwatch_run, countdown => countdown,
              stopwatch => stopwatch, countdown_done => countdown_done);

  stimulus : process
    procedure step is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;

    procedure load(total : timer_seconds_t) is
    begin
      countdown_preset <= total;
      countdown_load <= '1';
      step;
      countdown_load <= '0';
    end procedure;

    procedure expect_countdown(expected : time_fields_t; done : std_logic) is
    begin
      assert countdown = expected and countdown_done = done
        report "Unexpected countdown or completion flag" severity failure;
    end procedure;

    procedure expect_stopwatch(expected : time_fields_t) is
    begin
      assert stopwatch = expected report "Unexpected stopwatch value" severity failure;
    end procedure;
  begin
    step;
    expect_countdown((0, 0, 0), '0');
    expect_stopwatch((0, 0, 0));

    reset <= '0';
    load(60);
    step;
    expect_countdown((0, 1, 0), '0');
    countdown_run <= '1';
    stopwatch_run <= '1';
    step;
    expect_countdown((0, 0, 59), '0');
    expect_stopwatch((0, 0, 1));

    tick_1s <= '0';
    step;
    expect_countdown((0, 0, 59), '0');
    expect_stopwatch((0, 0, 1));
    tick_1s <= '1';

    stopwatch_run <= '0';
    load(2);
    expect_countdown((0, 0, 2), '0');
    step;
    expect_countdown((0, 0, 1), '0');
    expect_stopwatch((0, 0, 1));

    countdown_run <= '0';
    stopwatch_run <= '1';
    step;
    expect_countdown((0, 0, 1), '0');
    expect_stopwatch((0, 0, 2));

    countdown_run <= '1';
    stopwatch_clear <= '1';
    step;
    expect_countdown((0, 0, 0), '1');
    expect_stopwatch((0, 0, 0));
    stopwatch_clear <= '0';
    step;
    expect_countdown((0, 0, 0), '1');
    expect_stopwatch((0, 0, 1));

    load(0);
    step;
    expect_countdown((0, 0, 0), '0');
    load(timer_seconds_t'high);
    expect_countdown((99, 59, 59), '0');
    countdown_run <= '0';
    for count in 4 to timer_seconds_t'high loop
      step;
    end loop;
    expect_stopwatch((99, 59, 59));
    step;
    expect_stopwatch((99, 59, 59));

    reset <= '1';
    countdown_load <= '1';
    step;
    expect_countdown((0, 0, 0), '0');
    expect_stopwatch((0, 0, 0));

    report "PASS: timer loading, pausing, resuming, countdown completion and stopwatch saturation";
    finish;
  end process;
end architecture;
