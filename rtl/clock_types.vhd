package clock_types is
  constant SECONDS_PER_DAY : positive := 24 * 60 * 60;
  constant MAX_TIMER_SECONDS : natural := 100 * 60 * 60 - 1;

  subtype hour_t is natural range 0 to 23;
  subtype minute_t is natural range 0 to 59;
  subtype second_t is natural range 0 to 59;
  subtype day_seconds_t is natural range 0 to SECONDS_PER_DAY - 1;
  subtype timer_seconds_t is natural range 0 to MAX_TIMER_SECONDS;

  type time_fields_t is record
    hours   : natural range 0 to 99;
    minutes : minute_t;
    seconds : second_t;
  end record;

  function split_time(total : timer_seconds_t) return time_fields_t;
end package;

package body clock_types is
  function split_time(total : timer_seconds_t) return time_fields_t is
  begin
    return (hours => total / 3600, minutes => (total / 60) mod 60, seconds => total mod 60);
  end function;
end package body;
