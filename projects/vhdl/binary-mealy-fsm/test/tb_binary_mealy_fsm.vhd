library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

entity tb_binary_mealy_fsm is
end entity tb_binary_mealy_fsm;

architecture test of tb_binary_mealy_fsm is
    signal clk       : std_logic := '0';
    signal reset     : std_logic := '1';
    signal input_x   : std_logic := '0';
    signal state_out : std_logic_vector(1 downto 0);
    signal output_z  : std_logic;
begin
    dut : entity work.binary_mealy_fsm
        port map (
            clk       => clk,
            reset     => reset,
            input_x   => input_x,
            state_out => state_out,
            output_z  => output_z
        );

    clk <= not clk after 5 ns;

    stimulus : process
        procedure apply_transition(
            constant test_input    : in std_logic;
            constant expected_z    : in std_logic;
            constant expected_state: in std_logic_vector(1 downto 0);
            constant case_name     : in string
        ) is
        begin
            wait until falling_edge(clk);
            input_x <= test_input;
            wait for 1 ns;

            assert output_z = expected_z
                report case_name & ": unexpected Mealy output"
                severity error;

            wait until rising_edge(clk);
            wait for 1 ns;

            assert state_out = expected_state
                report case_name & ": unexpected next state"
                severity error;
        end procedure;
    begin
        wait for 12 ns;
        reset <= '0';
        wait for 1 ns;

        assert state_out = "10"
            report "Reset did not select state 2"
            severity error;

        apply_transition('0', '0', "00", "state 2 to state 0");
        apply_transition('1', '1', "01", "state 0 to state 1");
        apply_transition('0', '1', "00", "state 1 to state 0");
        apply_transition('0', '0', "00", "state 0 self transition");

        reset <= '1';
        wait for 1 ns;
        assert state_out = "10"
            report "Asynchronous reset did not restore state 2"
            severity error;
        reset <= '0';

        apply_transition('1', '0', "01", "state 2 to state 1");
        apply_transition('1', '0', "01", "state 1 self transition");

        report "binary-mealy-fsm passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
