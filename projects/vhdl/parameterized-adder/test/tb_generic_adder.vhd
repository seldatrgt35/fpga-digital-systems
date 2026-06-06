library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

entity tb_generic_adder is
end entity tb_generic_adder;

architecture test of tb_generic_adder is
    constant width : positive := 16;

    signal operand_x : std_logic_vector(width - 1 downto 0) := (others => '0');
    signal operand_y : std_logic_vector(width - 1 downto 0) := (others => '0');
    signal carry_in  : std_logic := '0';
    signal sum       : std_logic_vector(width - 1 downto 0);
    signal carry_out : std_logic;
begin
    dut : entity work.generic_adder
        generic map (
            width => width
        )
        port map (
            operand_x => operand_x,
            operand_y => operand_y,
            carry_in  => carry_in,
            sum       => sum,
            carry_out => carry_out
        );

    stimulus : process
        procedure check_case(
            constant test_x        : in std_logic_vector(width - 1 downto 0);
            constant test_y        : in std_logic_vector(width - 1 downto 0);
            constant test_carry    : in std_logic;
            constant expected_sum  : in std_logic_vector(width - 1 downto 0);
            constant expected_carry: in std_logic;
            constant case_name     : in string
        ) is
        begin
            operand_x <= test_x;
            operand_y <= test_y;
            carry_in  <= test_carry;
            wait for 1 ns;

            assert sum = expected_sum
                report case_name & ": unexpected sum"
                severity error;
            assert carry_out = expected_carry
                report case_name & ": unexpected carry"
                severity error;
        end procedure;
    begin
        check_case(x"0000", x"0000", '0', x"0000", '0', "zero");
        check_case(x"000A", x"000A", '1', x"0015", '0', "10 + 10 + carry");
        check_case(x"FFF0", x"000F", '0', x"FFFF", '0', "maximum without carry");
        check_case(x"FFFF", x"0000", '1', x"0000", '1', "carry overflow");

        report "parameterized-adder passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
