library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

entity tb_half_adder is
end entity tb_half_adder;

architecture test of tb_half_adder is
    signal x      : std_logic := '0';
    signal y      : std_logic := '0';
    signal enable : std_logic := '0';
    signal carry  : std_logic;
    signal result : std_logic;
begin
    dut : entity work.half_adder
        port map (
            x      => x,
            y      => y,
            enable => enable,
            carry  => carry,
            result => result
        );

    stimulus : process
        procedure check_case(
            constant test_x        : in std_logic;
            constant test_y        : in std_logic;
            constant test_enable   : in std_logic;
            constant expected_sum  : in std_logic;
            constant expected_carry: in std_logic
        ) is
        begin
            x      <= test_x;
            y      <= test_y;
            enable <= test_enable;
            wait for 1 ns;

            assert result = expected_sum
                report "Unexpected half-adder result"
                severity error;
            assert carry = expected_carry
                report "Unexpected half-adder carry"
                severity error;
        end procedure;
    begin
        -- Disabled mode must force both outputs low for every input pair.
        check_case('0', '0', '0', '0', '0');
        check_case('0', '1', '0', '0', '0');
        check_case('1', '0', '0', '0', '0');
        check_case('1', '1', '0', '0', '0');

        -- Enabled mode must implement the standard half-adder truth table.
        check_case('0', '0', '1', '0', '0');
        check_case('0', '1', '1', '1', '0');
        check_case('1', '0', '1', '1', '0');
        check_case('1', '1', '1', '0', '1');

        report "configurable-half-adder passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
