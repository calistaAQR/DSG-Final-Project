-- 1. LIBRARY
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- 2. ENTITY
entity sector_timer is
    generic (
        CLOCK_HZ : positive := 100000000
    );
    port (
        clk         : in std_logic;
        reset       : in std_logic;
        start       : in std_logic;
        checkpoint  : in std_logic;
        sector_time : out integer range 0 to 2147483647;
        sector_done : out std_logic
    );
end sector_timer;

-- 3. ARCHITECTURE
architecture Behavioral of sector_timer is

    -- 4. SIGNAL DECLARATION
    signal timer_count : integer range 0 to CLOCK_HZ-1 := 0;
    signal current_time : integer := 0;
    signal running : std_logic := '0';

begin

    -- 5. MAIN PROCESS
    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                timer_count <= 0;
                current_time <= 0;
                running <= '0';
                sector_done <= '0';

            else
                sector_done <= '0';

                -- 6. START TIMER
                if start = '1' then
                    running <= '1';
                    timer_count <= 0;
                    current_time <= 0;

                -- 7. CHECKPOINT DETECTION
                elsif checkpoint = '1' and running = '1' then
                    running <= '0';
                    sector_done <= '1';

                -- 8. TIMER COUNTING
                elsif running = '1' then

                    if timer_count = CLOCK_HZ - 1 then
                        timer_count <= 0;
                        current_time <= current_time + 1;
                    else
                        timer_count <= timer_count + 1;
                    end if;

                end if;
            end if;
        end if;
    end process;

    -- 9. OUTPUT
    sector_time <= current_time;

end Behavioral;
