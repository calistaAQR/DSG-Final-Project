library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity lap_timer is
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        racing      : in  std_logic;
        tick_ms     : in  std_logic;
        lap_pulse   : in  std_logic;
        lap_count   : out unsigned(15 downto 0);
        last_lap_ms : out unsigned(31 downto 0)
    );
end entity lap_timer;

architecture rtl of lap_timer is
    signal elapsed_ms    : unsigned(31 downto 0) := (others => '0');
    signal lap_count_reg : unsigned(15 downto 0) := (others => '0');
    signal last_lap_reg  : unsigned(31 downto 0) := (others => '0');
begin
    lap_count   <= lap_count_reg;
    last_lap_ms <= last_lap_reg;

    process (clk)
        variable current_ms : unsigned(31 downto 0);
    begin
        if rising_edge(clk) then
            if reset = '1' then
                elapsed_ms    <= (others => '0');
                lap_count_reg <= (others => '0');
                last_lap_reg  <= (others => '0');
            elsif racing = '0' then
                elapsed_ms <= (others => '0');
            else
                current_ms := elapsed_ms;

                if tick_ms = '1' then
                    current_ms := current_ms + 1;
                end if;

                if lap_pulse = '1' then
                    last_lap_reg  <= current_ms;
                    lap_count_reg <= lap_count_reg + 1;
                    elapsed_ms    <= (others => '0');
                else
                    elapsed_ms <= current_ms;
                end if;
            end if;
        end if;
    end process;
end architecture rtl;
