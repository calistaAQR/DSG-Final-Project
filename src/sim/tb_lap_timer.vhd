library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_lap_timer is
end entity tb_lap_timer;

architecture simulation of tb_lap_timer is
    constant CLOCK_PERIOD : time := 10 ns;

    signal clk         : std_logic := '0';
    signal reset       : std_logic := '1';
    signal racing      : std_logic := '0';
    signal tick_ms     : std_logic := '0';
    signal lap_pulse   : std_logic := '0';
    signal lap_count   : unsigned(15 downto 0);
    signal last_lap_ms : unsigned(31 downto 0);
    signal finished    : boolean := false;
begin
    dut : entity work.lap_timer
        port map (
            clk         => clk,
            reset       => reset,
            racing      => racing,
            tick_ms     => tick_ms,
            lap_pulse   => lap_pulse,
            lap_count   => lap_count,
            last_lap_ms => last_lap_ms
        );

    clock_gen : process
    begin
        while not finished loop
            clk <= '0';
            wait for CLOCK_PERIOD / 2;
            clk <= '1';
            wait for CLOCK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stimulus : process
        procedure send_ticks(count : positive) is
        begin
            for i in 1 to count loop
                wait until falling_edge(clk);
                tick_ms <= '1';
                wait until falling_edge(clk);
                tick_ms <= '0';
            end loop;
        end procedure;

        procedure complete_lap is
        begin
            wait until falling_edge(clk);
            lap_pulse <= '1';
            wait until falling_edge(clk);
            lap_pulse <= '0';
        end procedure;
    begin
        wait for 2 * CLOCK_PERIOD;
        wait until falling_edge(clk);
        reset  <= '0';
        racing <= '1';

        send_ticks(10);
        complete_lap;
        assert lap_count = 1 and last_lap_ms = 10
            report "FAIL: Lap 1 should be 10 ms."
            severity failure;

        send_ticks(7);
        complete_lap;
        assert lap_count = 2 and last_lap_ms = 7
            report "FAIL: Lap 2 should be 7 ms."
            severity failure;

        report "PASS: Two laps recorded correctly (10 ms and 7 ms)."
            severity note;
        finished <= true;
        wait;
    end process;
end architecture simulation;
