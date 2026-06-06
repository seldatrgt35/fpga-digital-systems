library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

entity tb_average_pulse_unit is
end entity tb_average_pulse_unit;

architecture test of tb_average_pulse_unit is
    signal left_input  : std_logic_vector(3 downto 0) := (others => '0');
    signal right_input : std_logic_vector(3 downto 0) := (others => '0');
    signal upper_input : std_logic_vector(3 downto 0) := (others => '0');
    signal lower_input : std_logic_vector(3 downto 0) := (others => '0');
    signal average_out : std_logic_vector(3 downto 0);
    signal pulse_out   : std_logic;
begin
    dut : entity work.average_pulse_unit
        port map (
            left_input  => left_input,
            right_input => right_input,
            upper_input => upper_input,
            lower_input => lower_input,
            average_out => average_out,
            pulse_out   => pulse_out
        );

    stimulus : process
        procedure set_inputs(
            constant left_value  : in std_logic_vector(3 downto 0);
            constant right_value : in std_logic_vector(3 downto 0);
            constant upper_value : in std_logic_vector(3 downto 0);
            constant lower_value : in std_logic_vector(3 downto 0);
            constant expected    : in std_logic_vector(3 downto 0);
            constant case_name   : in string
        ) is
        begin
            left_input  <= left_value;
            right_input <= right_value;
            upper_input <= upper_value;
            lower_input <= lower_value;
            wait for 11 ns;

            assert average_out = expected
                report case_name & ": unexpected average"
                severity error;
        end procedure;
    begin
        wait for 1 ns;
        assert pulse_out = '1'
            report "Pulse should be high during the first 50 ns"
            severity error;

        set_inputs("0100", "1000", "0010", "0110", "0101", "average equals 5");
        set_inputs("1111", "1111", "1111", "1111", "1111", "average equals 15");
        set_inputs("0011", "0101", "0111", "0000", "0011", "truncated average");

        wait for 17 ns;
        assert pulse_out = '0'
            report "Pulse should be low between 50 ns and 150 ns"
            severity error;

        wait for 100 ns;
        assert pulse_out = '1'
            report "Pulse should restart after 150 ns"
            severity error;

        report "average-pulse-unit passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
