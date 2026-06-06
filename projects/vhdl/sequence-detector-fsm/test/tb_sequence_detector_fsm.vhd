library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

entity tb_sequence_detector_fsm is
end entity tb_sequence_detector_fsm;

architecture test of tb_sequence_detector_fsm is
    signal clk       : std_logic := '0';
    signal reset     : std_logic := '1';
    signal input_a   : std_logic := '0';
    signal input_b   : std_logic := '0';
    signal output_z  : std_logic;
    signal state_out : std_logic_vector(1 downto 0);
begin
    dut : entity work.sequence_detector_fsm
        port map (
            clk       => clk,
            reset     => reset,
            input_a   => input_a,
            input_b   => input_b,
            output_z  => output_z,
            state_out => state_out
        );

    clk <= not clk after 5 ns;

    stimulus : process
        procedure apply_transition(
            constant test_a        : in std_logic;
            constant test_b        : in std_logic;
            constant expected_z    : in std_logic;
            constant expected_state: in std_logic_vector(1 downto 0);
            constant case_name     : in string
        ) is
        begin
            wait until falling_edge(clk);
            input_a <= test_a;
            input_b <= test_b;
            wait for 1 ns;

            assert output_z = expected_z
                report case_name & ": unexpected sequence output"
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

        apply_transition('0', '1', '0', "00", "reject invalid prefix");
        apply_transition('1', '1', '0', "01", "accept first symbol");
        apply_transition('1', '1', '0', "01", "repeat first symbol");
        apply_transition('1', '0', '0', "10", "accept second symbol");
        apply_transition('0', '0', '1', "00", "detect complete sequence");
        apply_transition('1', '1', '0', "01", "start a new sequence");
        apply_transition('0', '0', '0', "00", "reject wrong final symbol");

        report "sequence-detector-fsm passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
