----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity race_core_tb is
end race_core_tb;

architecture Behavioral of race_core_tb is

    constant CLOCK_HZ : positive := 4;
    constant MAX_LAPS : positive := 3;

    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal start : std_logic := '0';
    signal finish_line : std_logic := '0';

    signal lap_count : integer range 0 to MAX_LAPS;
    signal lap_time : integer range 0 to 2147483647;
    signal fastest_lap : integer range 0 to 2147483647;
    signal fastest_valid : std_logic;
    signal race_done : std_logic;

begin

    -- CLOCK GENERATION
    clk <= not clk after 5 ns;

    -- DEVICE UNDER TEST
    uut: entity work.race_core
        generic map (
            CLOCK_HZ => CLOCK_HZ,
            MAX_LAPS => MAX_LAPS
        )
        port map (
            clk => clk,
            reset => reset,
            start => start,
            finish_line => finish_line,
            lap_count => lap_count,
            lap_time => lap_time,
            fastest_lap => fastest_lap,
            fastest_valid => fastest_valid,
            race_done => race_done
        );

    -- TEST PROCESS
    stimulus: process
    begin

        -- RESET
        wait for 20 ns;
        wait until falling_edge(clk);
        reset <= '0';

        -- START RACE
        start <= '1';
        wait until falling_edge(clk);
        start <= '0';

        -- LAP 1: 2 SECONDS
        for i in 1 to 8 loop
            wait until falling_edge(clk);
        end loop;

        finish_line <= '1';
        wait until falling_edge(clk);
        finish_line <= '0';

        wait for 1 ns;
        assert lap_count = 1
            report "Lap 1 counter ERROR" severity error;

        assert fastest_lap = 2
            report "Lap 1 fastest ERROR" severity error;

        -- LAP 2: 3 SECONDS
        for i in 1 to 12 loop
            wait until falling_edge(clk);
        end loop;

        finish_line <= '1';
        wait until falling_edge(clk);
        finish_line <= '0';

        wait for 1 ns;
        assert lap_count = 2
            report "Lap 2 counter ERROR" severity error;

        assert fastest_lap = 2
            report "Lap 2 fastest ERROR" severity error;

        -- LAP 3: 1 SECOND
        for i in 1 to 4 loop
            wait until falling_edge(clk);
        end loop;

        finish_line <= '1';
        wait until falling_edge(clk);
        finish_line <= '0';

        wait for 1 ns;
        assert lap_count = 3
            report "Lap 3 counter ERROR" severity error;

        assert fastest_lap = 1
            report "Lap 3 fastest ERROR" severity error;

        assert race_done = '1'
            report "Race completion ERROR" severity error;

        report "ALL TESTS PASSED!" severity note;

        wait;

    end process;

end Behavioral;
