library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity four_bit_alu is
    port (
        operation : in  std_logic_vector(2 downto 0);
        operand_a : in  std_logic_vector(3 downto 0);
        operand_b : in  std_logic_vector(3 downto 0);
        result    : out std_logic_vector(3 downto 0);
        carry_out : out std_logic;
        overflow  : out std_logic
    );
end entity four_bit_alu;

architecture rtl of four_bit_alu is
begin
    process (all)
        variable extended_result : unsigned(4 downto 0);
        variable unsigned_a      : unsigned(3 downto 0);
        variable unsigned_b      : unsigned(3 downto 0);
    begin
        unsigned_a      := unsigned(operand_a);
        unsigned_b      := unsigned(operand_b);
        extended_result := (others => '0');

        -- Defaults prevent stale arithmetic flags during logic operations.
        result    <= (others => '0');
        carry_out <= '0';
        overflow  <= '0';

        case operation is
            when "000" =>
                -- Unsigned subtraction. The high bit indicates wraparound.
                extended_result := ('0' & unsigned_a) - ('0' & unsigned_b);
                result          <= std_logic_vector(extended_result(3 downto 0));
                carry_out       <= extended_result(4);

                -- Signed overflow occurs when the operands have different
                -- signs and the result sign differs from operand A.
                overflow <=
                    (operand_a(3) xor operand_b(3)) and
                    (operand_a(3) xor extended_result(3));

            when "001" =>
                extended_result := ('0' & unsigned_a) + ('0' & unsigned_b);
                result          <= std_logic_vector(extended_result(3 downto 0));
                carry_out       <= extended_result(4);

                -- Signed overflow occurs when equal-sign operands produce a
                -- result with the opposite sign.
                overflow <=
                    (operand_a(3) xnor operand_b(3)) and
                    (operand_a(3) xor extended_result(3));

            when "010" =>
                extended_result := ('0' & unsigned_a) + 1;
                result          <= std_logic_vector(extended_result(3 downto 0));
                carry_out       <= extended_result(4);

            when "011" =>
                extended_result := ('0' & unsigned_a) - 1;
                result          <= std_logic_vector(extended_result(3 downto 0));
                carry_out       <= extended_result(4);

            when "100" =>
                result <= operand_a and operand_b;

            when "101" =>
                result <= operand_a or operand_b;

            when "110" =>
                -- Preserve the sign bit during an arithmetic right shift.
                result <= operand_a(3) & operand_a(3 downto 1);

            when "111" =>
                result    <= operand_a(2 downto 0) & '0';
                carry_out <= operand_a(3);

            when others =>
                null;
        end case;
    end process;
end architecture rtl;
