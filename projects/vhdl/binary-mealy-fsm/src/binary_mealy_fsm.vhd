library ieee;
use ieee.std_logic_1164.all;

entity binary_mealy_fsm is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        input_x   : in  std_logic;
        state_out : out std_logic_vector(1 downto 0);
        output_z  : out std_logic
    );
end entity binary_mealy_fsm;

architecture rtl of binary_mealy_fsm is
    type state_type is (state_0, state_1, state_2);

    signal current_state : state_type;
    signal next_state    : state_type;
begin
    -- This exercise intentionally uses state_2 as its reset state.
    state_register : process (clk, reset)
    begin
        if reset = '1' then
            current_state <= state_2;
        elsif rising_edge(clk) then
            current_state <= next_state;
        end if;
    end process;

    next_state_logic : process (all)
    begin
        next_state <= current_state;
        output_z   <= '0';

        case current_state is
            when state_2 =>
                if input_x = '0' then
                    next_state <= state_0;
                else
                    next_state <= state_1;
                end if;

            when state_0 =>
                if input_x = '0' then
                    next_state <= state_0;
                else
                    next_state <= state_1;
                    output_z   <= '1';
                end if;

            when state_1 =>
                if input_x = '0' then
                    next_state <= state_0;
                    output_z   <= '1';
                else
                    next_state <= state_1;
                end if;
        end case;
    end process;

    with current_state select
        state_out <= "00" when state_0,
                     "01" when state_1,
                     "10" when state_2;
end architecture rtl;
