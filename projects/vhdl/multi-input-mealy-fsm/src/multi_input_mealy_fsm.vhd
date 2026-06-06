library ieee;
use ieee.std_logic_1164.all;

entity multi_input_mealy_fsm is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        input_x   : in  std_logic_vector(1 downto 0);
        output_z  : out std_logic;
        state_out : out std_logic_vector(1 downto 0)
    );
end entity multi_input_mealy_fsm;

architecture rtl of multi_input_mealy_fsm is
    type state_type is (state_0, state_1, state_2);

    signal current_state : state_type;
    signal next_state    : state_type;
begin
    -- The active-high asynchronous reset returns the FSM to state 0.
    state_register : process (clk, reset)
    begin
        if reset = '1' then
            current_state <= state_0;
        elsif rising_edge(clk) then
            current_state <= next_state;
        end if;
    end process;

    -- Mealy output logic depends on both the current state and input.
    next_state_logic : process (all)
    begin
        next_state <= current_state;
        output_z   <= '0';

        case current_state is
            when state_0 =>
                case input_x is
                    when "00" | "01" =>
                        next_state <= state_0;
                    when "10" =>
                        next_state <= state_1;
                    when "11" =>
                        next_state <= state_2;
                    when others =>
                        next_state <= state_0;
                end case;

            when state_1 =>
                case input_x is
                    when "00" | "01" =>
                        next_state <= state_0;
                    when "10" =>
                        next_state <= state_1;
                    when "11" =>
                        next_state <= state_2;
                        output_z   <= '1';
                    when others =>
                        next_state <= state_0;
                end case;

            when state_2 =>
                case input_x is
                    when "00" =>
                        next_state <= state_0;
                        output_z   <= '1';
                    when "01" =>
                        next_state <= state_0;
                    when "10" =>
                        next_state <= state_1;
                    when "11" =>
                        next_state <= state_2;
                    when others =>
                        next_state <= state_0;
                end case;
        end case;
    end process;

    -- Expose a stable binary encoding for waveform inspection.
    with current_state select
        state_out <= "00" when state_0,
                     "01" when state_1,
                     "10" when state_2;
end architecture rtl;
