library ieee;
use ieee.std_logic_1164.all;

entity four_bit_adder is
    port (
        operand_a : in  std_logic_vector(3 downto 0);
        operand_b : in  std_logic_vector(3 downto 0);
        carry_in  : in  std_logic;
        sum       : out std_logic_vector(3 downto 0);
        carry_out : out std_logic
    );
end entity four_bit_adder;

architecture structural of four_bit_adder is
    signal carry_1 : std_logic;
    signal carry_2 : std_logic;
    signal carry_3 : std_logic;
begin
    -- Four full adders form a ripple-carry chain from LSB to MSB.
    bit_0 : entity work.full_adder
        port map (operand_a(0), operand_b(0), carry_in, sum(0), carry_1);

    bit_1 : entity work.full_adder
        port map (operand_a(1), operand_b(1), carry_1, sum(1), carry_2);

    bit_2 : entity work.full_adder
        port map (operand_a(2), operand_b(2), carry_2, sum(2), carry_3);

    bit_3 : entity work.full_adder
        port map (operand_a(3), operand_b(3), carry_3, sum(3), carry_out);
end architecture structural;
