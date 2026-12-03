-- 1. LIBRARY
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- 2. ENTITY
entity lap_memory is
    generic (
        MAX_LAPS : positive := 10;
        DATA_WIDTH : positive := 32
    );
    port (
        clk       : in std_logic;
        reset     : in std_logic;
        write_en  : in std_logic;
        read_en   : in std_logic;
        address   : in integer range 0 to MAX_LAPS-1;
        data_in   : in integer range 0 to 2147483647;
        data_out  : out integer range 0 to 2147483647;
        valid_out : out std_logic
    );
end lap_memory;

-- 3. ARCHITECTURE
architecture Behavioral of lap_memory is

    -- 4. MEMORY DECLARATION
    type memory_type is array (0 to MAX_LAPS-1) of
        integer range 0 to 2147483647;

    signal memory : memory_type := (others => 0);

begin

    -- 5. MEMORY PROCESS
    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                valid_out <= '0';
                data_out <= 0;

            else

                -- 6. WRITE OPERATION
                if write_en = '1' then
                    memory(address) <= data_in;
                end if;

                -- 7. READ OPERATION
                if read_en = '1' then
                    data_out <= memory(address);
                    valid_out <= '1';
                else
                    valid_out <= '0';
                end if;

            end if;
        end if;
    end process;

end Behavioral;

