-- 1. LIBRARY
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- 2. ENTITY
entity sector_timer_tb is
end sector_timer_tb;

-- 3. ARCHITECTURE
architecture Behavioral of sector_timer_tb is

    -- 4. CONSTANT
    constant CLOCK_HZ : positive := 4;

    -- 5. SIGNAL
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal start : std_logic := '0';
    signal checkpoint : std_logic := '0';

    signal sector_time : integer range 0 to 2147483647;
    signal sector_done : std_logic;

begin

    -- 6. CLOCK
    clk <= not clk after 5 ns;

    -- 7. DEVICE UNDER TEST
    uut: entity work.sector_timer
        generic map (
            CLOCK_HZ => CLOCK_HZ
        )
        port map (
            clk => clk,
            reset => reset,
            start => start,
            checkpoint => checkpoint,
            sector_time => sector_time,
            sector_done => sector_done
        );

    -- 8. TEST PROCESS
    stimulus: process
    begin

        -- 9. RESET
        wait for 20 ns;
        wait until falling_edge(clk);
        reset <= '0';

        -- 10. START SECTOR
        start <= '1';
        wait until falling_edge(clk);
        start <= '0';

        -- 11. TIMER TEST
        for i in 1 to 8 loop
            wait until falling_edge(clk);
        end loop;

        -- 12. CHECKPOINT TEST
        checkpoint <= '1';
        wait until falling_edge(clk);
        checkpoint <= '0';

        wait for 1 ns;

        assert sector_done = '1'
            report "Checkpoint ERROR" severity error;

        assert sector_time = 2
            report "Sector time ERROR" severity error;

        -- 13. TEST RESULT
        report "SECTOR TIMER TEST PASSED!" severity note;

        wait;

    end process;

end Behavioral;
