library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

entity tb_four_bit_adder is
end entity tb_four_bit_adder;

architecture test of tb_four_bit_adder is
    signal operand_a : std_logic_vector(3 downto 0) := (others => '0');
    signal operand_b : std_logic_vector(3 downto 0) := (others => '0');
    signal carry_in  : std_logic := '0';
    signal sum       : std_logic_vector(3 downto 0);
    signal carry_out : std_logic;
begin
    dut : entity work.four_bit_adder
        port map (
            operand_a => operand_a,
            operand_b => operand_b,
            carry_in  => carry_in,
            sum       => sum,
            carry_out => carry_out
        );

    stimulus : process
        procedure check_case(
            constant test_a        : in std_logic_vector(3 downto 0);
            constant test_b        : in std_logic_vector(3 downto 0);
            constant test_carry    : in std_logic;
            constant expected_sum  : in std_logic_vector(3 downto 0);
            constant expected_carry: in std_logic;
            constant case_name     : in string
        ) is
        begin
            operand_a <= test_a;
            operand_b <= test_b;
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
        check_case("0101", "0011", '0', "1000", '0', "5 + 3");
        check_case("1010", "1010", '0', "0100", '1', "10 + 10");
        check_case("0111", "0001", '1', "1001", '0', "7 + 1 + carry");
        check_case("1111", "0000", '1', "0000", '1', "15 + carry");

        report "ripple-carry-adder passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
