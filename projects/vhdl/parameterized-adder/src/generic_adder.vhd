library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity generic_adder is
    generic (
        width : positive := 16
    );
    port (
        operand_x : in  std_logic_vector(width - 1 downto 0);
        operand_y : in  std_logic_vector(width - 1 downto 0);
        carry_in  : in  std_logic;
        sum       : out std_logic_vector(width - 1 downto 0);
        carry_out : out std_logic
    );
end entity generic_adder;

architecture rtl of generic_adder is
begin
    addition : process (all)
        variable extended_sum : unsigned(width downto 0);
    begin
        extended_sum :=
            resize(unsigned(operand_x), extended_sum'length) +
            resize(unsigned(operand_y), extended_sum'length);

        if carry_in = '1' then
            extended_sum := extended_sum + 1;
        end if;

        sum       <= std_logic_vector(extended_sum(width - 1 downto 0));
        carry_out <= extended_sum(width);
    end process;
end architecture rtl;
