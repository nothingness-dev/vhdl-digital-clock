library ieee;
use ieee.std_logic_1164.all;
use std.env.all;
use work.clock_types.all;

entity tb_timekeeper is
end entity;

architecture test of tb_timekeeper is
  signal clk          : std_logic := '0';
  signal reset        : std_logic := '1';
  signal tick_1s      : std_logic;
  signal set_utc      : std_logic := '0';
  signal utc_preset   : day_seconds_t := 0;
  signal utc_time     : time_fields_t;
  signal tehran_time  : time_fields_t;
  signal tehran_seconds_probe : day_seconds_t;
begin
  clk <= not clk after 5 ns;
  tehran_seconds_probe <= tehran_time.hours * 3600 + tehran_time.minutes * 60 + tehran_time.seconds;

  divider : entity work.second_tick
    generic map (CLOCK_HZ => 2)
    port map (clk => clk, reset => reset, tick_1s => tick_1s);

  dut : entity work.timekeeper
    port map (clk => clk, reset => reset, tick_1s => tick_1s,
              set_utc => set_utc, utc_preset => utc_preset,
              utc_time => utc_time, tehran_time => tehran_time);

  stimulus : process
    procedure step is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;

    procedure load_utc(total : day_seconds_t) is
    begin
      utc_preset <= total;
      set_utc <= '1';
      step;
      set_utc <= '0';
    end procedure;

    procedure expect_times(utc_expected, tehran_expected : time_fields_t) is
    begin
      assert utc_time = utc_expected report "Unexpected Greenwich time" severity failure;
      assert tehran_time = tehran_expected report "Unexpected Tehran time" severity failure;
    end procedure;
  begin
    step;
    expect_times((0, 0, 0), (3, 30, 0));

    reset <= '0';
    step;
    expect_times((0, 0, 0), (3, 30, 0));
    step;
    expect_times((0, 0, 1), (3, 30, 1));

    load_utc(59);
    expect_times((0, 0, 59), (3, 30, 59));
    step;
    expect_times((0, 1, 0), (3, 31, 0));

    load_utc(20 * 3600 + 29 * 60 + 59);
    expect_times((20, 29, 59), (23, 59, 59));
    step;
    expect_times((20, 30, 0), (0, 0, 0));

    load_utc(day_seconds_t'high);
    expect_times((23, 59, 59), (3, 29, 59));
    step;
    expect_times((0, 0, 0), (3, 30, 0));

    load_utc(3600);
    reset <= '1';
    set_utc <= '1';
    step;
    expect_times((0, 0, 0), (3, 30, 0));

    report "PASS: clock enable, minute carry, both midnights and reset priority";
    finish;
  end process;
end architecture;
