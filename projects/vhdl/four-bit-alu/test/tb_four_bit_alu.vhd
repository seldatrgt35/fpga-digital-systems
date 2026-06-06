library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

entity tb_four_bit_alu is
end entity tb_four_bit_alu;

architecture test of tb_four_bit_alu is
    signal operation : std_logic_vector(2 downto 0) := "000";
    signal operand_a : std_logic_vector(3 downto 0) := "0000";
    signal operand_b : std_logic_vector(3 downto 0) := "0000";
    signal result    : std_logic_vector(3 downto 0);
    signal carry_out : std_logic;
    signal overflow  : std_logic;
begin
    dut : entity work.four_bit_alu
        port map (
            operation => operation,
            operand_a => operand_a,
            operand_b => operand_b,
            result    => result,
            carry_out => carry_out,
            overflow  => overflow
        );

    stimulus : process
        procedure check_case(
            constant test_operation : in std_logic_vector(2 downto 0);
            constant test_a         : in std_logic_vector(3 downto 0);
            constant test_b         : in std_logic_vector(3 downto 0);
            constant expected_result: in std_logic_vector(3 downto 0);
            constant expected_carry : in std_logic;
            constant expected_ovf   : in std_logic;
            constant case_name      : in string
        ) is
        begin
            operation <= test_operation;
            operand_a <= test_a;
            operand_b <= test_b;
            wait for 1 ns;

            assert result = expected_result
                report case_name & ": unexpected result"
                severity error;
            assert carry_out = expected_carry
                report case_name & ": unexpected carry output"
                severity error;
            assert overflow = expected_ovf
                report case_name & ": unexpected overflow flag"
                severity error;
        end procedure;
    begin
        check_case("000", "0101", "0011", "0010", '0', '0', "subtract");
        check_case("001", "0101", "0011", "1000", '0', '1', "add overflow");
        check_case("001", "1111", "0001", "0000", '1', '0', "add carry");
        check_case("010", "0101", "0000", "0110", '0', '0', "increment");
        check_case("011", "0000", "0000", "1111", '1', '0', "decrement");
        check_case("100", "1100", "1010", "1000", '0', '0', "logical and");
        check_case("101", "1100", "0011", "1111", '0', '0', "logical or");
        check_case("110", "1010", "0000", "1101", '0', '0', "shift right");
        check_case("111", "1010", "0000", "0100", '1', '0', "shift left");

        report "four-bit-alu passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
