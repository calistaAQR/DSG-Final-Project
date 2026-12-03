-- 1. LIBRARY
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- 2. ENTITY
entity lap_memory_tb is
end lap_memory_tb;

-- 3. ARCHITECTURE
architecture Behavioral of lap_memory_tb is

    -- 4. CONSTANT
    constant MAX_LAPS : positive := 10;

    -- 5. SIGNAL
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal write_en : std_logic := '0';
    signal read_en : std_logic := '0';

    signal address : integer range 0 to MAX_LAPS-1 := 0;
    signal data_in : integer range 0 to 2147483647 := 0;
    signal data_out : integer range 0 to 2147483647;
    signal valid_out : std_logic;

begin

    -- 6. CLOCK
    clk <= not clk after 5 ns;

    -- 7. DEVICE UNDER TEST
    uut: entity work.lap_memory
        generic map (
            MAX_LAPS => MAX_LAPS,
            DATA_WIDTH => 32
        )
        port map (
            clk => clk,
            reset => reset,
            write_en => write_en,
            read_en => read_en,
            address => address,
            data_in => data_in,
            data_out => data_out,
            valid_out => valid_out
        );

    -- 8. TEST PROCESS
    stimulus: process
    begin

        -- 9. RESET
        wait for 20 ns;
        wait until falling_edge(clk);
        reset <= '0';

        -- 10. WRITE LAP 1
        address <= 0;
        data_in <= 120;
        write_en <= '1';
        wait until falling_edge(clk);
        write_en <= '0';

        -- 11. WRITE LAP 2
        address <= 1;
        data_in <= 115;
        write_en <= '1';
        wait until falling_edge(clk);
        write_en <= '0';

        -- 12. READ LAP 1
        address <= 0;
        read_en <= '1';
        wait until falling_edge(clk);
        wait for 1 ns;

        assert data_out = 120
            report "Lap 1 memory ERROR" severity error;

        -- 13. READ LAP 2
        address <= 1;
        wait until falling_edge(clk);
        wait for 1 ns;

        assert data_out = 115
            report "Lap 2 memory ERROR" severity error;

        read_en <= '0';

        -- 14. TEST RESULT
        report "LAP MEMORY TEST PASSED!" severity note;

        wait;

    end process;

end Behavioral;
