library ieee;
use ieee.std_logic_1164.all;

entity sr_latch is
    port (
        set_input   : in  std_logic;
        reset_input : in  std_logic;
        q            : out std_logic;
        q_n          : out std_logic
    );
end entity sr_latch;

architecture rtl of sr_latch is
    signal stored_value : std_logic := '0';
begin
    -- Omitting an assignment in the hold condition intentionally infers a
    -- level-sensitive storage element.
    latch_logic : process (all)
    begin
        if set_input = '1' and reset_input = '0' then
            stored_value <= '1';
        elsif set_input = '0' and reset_input = '1' then
            stored_value <= '0';
        elsif set_input = '1' and reset_input = '1' then
            -- A physical SR latch has an undefined result in this condition.
            stored_value <= 'X';
        end if;
    end process;

    q   <= stored_value;
    q_n <= not stored_value;
end architecture rtl;
