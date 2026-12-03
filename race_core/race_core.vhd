library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity race_core is
    generic (
        CLOCK_HZ : positive := 100000000;
        MAX_LAPS : positive := 10
    );
    port (
        clk           : in  std_logic;
        reset         : in  std_logic;
        start         : in  std_logic;
        finish_line   : in  std_logic;

        lap_count     : out integer range 0 to MAX_LAPS;
        lap_time      : out integer;
        fastest_lap   : out integer;
        fastest_valid : out std_logic;
        race_done     : out std_logic
    );
end race_core;

architecture Behavioral of race_core is

    type state_type is (IDLE, RACING, FINISH);
    signal state : state_type := IDLE;

    signal timer_count : integer range 0 to CLOCK_HZ - 1 := 0;
    signal current_lap_time : integer := 0;
    signal last_lap_time : integer := 0;
    signal fastest_time : integer := 0;

    signal lap_counter : integer range 0 to MAX_LAPS := 0;

    signal finish_line_prev : std_logic := '0';
    signal finish_line_rise : std_logic;

begin

    finish_line_rise <= finish_line and not finish_line_prev;

    process(clk, reset)
        variable completed_lap_time : integer;
    begin
        if reset = '1' then
            state <= IDLE;
            timer_count <= 0;
            current_lap_time <= 0;
            last_lap_time <= 0;
            fastest_time <= 0;
            lap_counter <= 0;
            finish_line_prev <= '0';

        elsif rising_edge(clk) then

            finish_line_prev <= finish_line;

            case state is

                when IDLE =>
                    timer_count <= 0;
                    current_lap_time <= 0;
                    last_lap_time <= 0;
                    fastest_time <= 0;
                    lap_counter <= 0;

                    if start = '1' then
                        state <= RACING;
                    end if;

                when RACING =>

                    if timer_count = CLOCK_HZ - 1 then
                        timer_count <= 0;
                        current_lap_time <= current_lap_time + 1;
                    else
                        timer_count <= timer_count + 1;
                    end if;

                    if finish_line_rise = '1' then

                        completed_lap_time := current_lap_time;

                        last_lap_time <= completed_lap_time;
                        lap_counter <= lap_counter + 1;

                        if fastest_time = 0 or
                           completed_lap_time < fastest_time then
                            fastest_time <= completed_lap_time;
                        end if;

                        current_lap_time <= 0;
                        timer_count <= 0;

                        if lap_counter + 1 >= MAX_LAPS then
                            state <= FINISH;
                        end if;

                    end if;

                when FINISH =>
                    state <= FINISH;

            end case;
        end if;
    end process;

    lap_count <= lap_counter;
    lap_time <= last_lap_time;
    fastest_lap <= fastest_time;

    fastest_valid <= '1' when fastest_time > 0 else '0';
    race_done <= '1' when state = FINISH else '0';

end Behavioral;

