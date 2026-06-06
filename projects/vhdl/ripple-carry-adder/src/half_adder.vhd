library ieee;
use ieee.std_logic_1164.all;

entity half_adder is
    port (
        input_a : in  std_logic;
        input_b : in  std_logic;
        sum     : out std_logic;
        carry   : out std_logic
    );
end entity half_adder;

architecture rtl of half_adder is
begin
    sum   <= input_a xor input_b;
    carry <= input_a and input_b;
end architecture rtl;
