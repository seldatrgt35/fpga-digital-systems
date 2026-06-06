library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

entity tb_multi_input_mealy_fsm is
end entity tb_multi_input_mealy_fsm;

architecture test of tb_multi_input_mealy_fsm is
    signal clk       : std_logic := '0';
    signal reset     : std_logic := '1';
    signal input_x   : std_logic_vector(1 downto 0) := "00";
    signal output_z  : std_logic;
    signal state_out : std_logic_vector(1 downto 0);
begin
    dut : entity work.multi_input_mealy_fsm
        port map (
            clk       => clk,
            reset     => reset,
            input_x   => input_x,
            output_z  => output_z,
            state_out => state_out
        );

    clk <= not clk after 5 ns;

    stimulus : process
        procedure apply_transition(
            constant test_input    : in std_logic_vector(1 downto 0);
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

        assert state_out = "00"
            report "Reset did not select state 0"
            severity error;

        apply_transition("10", '0', "01", "state 0 to state 1");
        apply_transition("11", '1', "10", "state 1 to state 2");
        apply_transition("00", '1', "00", "state 2 to state 0");
        apply_transition("11", '0', "10", "state 0 to state 2");
        apply_transition("10", '0', "01", "state 2 to state 1");
        apply_transition("01", '0', "00", "state 1 to state 0");
        apply_transition("00", '0', "00", "state 0 self transition");

        report "multi-input-mealy-fsm passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
