library ieee;
use ieee.std_logic_1164.all;

entity half_adder is
    port (
        x      : in  std_logic;
        y      : in  std_logic;
        enable : in  std_logic;
        carry  : out std_logic;
        result : out std_logic
    );
end entity half_adder;

architecture rtl of half_adder is
begin
    -- Disable both outputs when the circuit is not enabled.
    process (x, y, enable)
    begin
        if enable = '1' then
            result <= x xor y;
            carry  <= x and y;
        else
            result <= '0';
            carry  <= '0';
        end if;
    end process;
end architecture rtl;
