library ieee;
use ieee.std_logic_1164.all;

entity full_adder is
    port (
        input_a  : in  std_logic;
        input_b  : in  std_logic;
        carry_in : in  std_logic;
        sum      : out std_logic;
        carry_out: out std_logic
    );
end entity full_adder;

architecture structural of full_adder is
    signal first_sum   : std_logic;
    signal first_carry : std_logic;
    signal second_carry: std_logic;
begin
    lower_half : entity work.half_adder
        port map (
            input_a => input_a,
            input_b => input_b,
            sum     => first_sum,
            carry   => first_carry
        );

    upper_half : entity work.half_adder
        port map (
            input_a => first_sum,
            input_b => carry_in,
            sum     => sum,
            carry   => second_carry
        );

    carry_out <= first_carry or second_carry;
end architecture structural;
