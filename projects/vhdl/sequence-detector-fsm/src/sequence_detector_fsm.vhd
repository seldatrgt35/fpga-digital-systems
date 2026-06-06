library ieee;
use ieee.std_logic_1164.all;

entity sequence_detector_fsm is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        input_a   : in  std_logic;
        input_b   : in  std_logic;
        output_z  : out std_logic;
        state_out : out std_logic_vector(1 downto 0)
    );
end entity sequence_detector_fsm;

architecture rtl of sequence_detector_fsm is
    type state_type is (state_0, state_1, state_2);

    signal current_state : state_type;
    signal next_state    : state_type;
begin
    state_register : process (clk, reset)
    begin
        if reset = '1' then
            current_state <= state_0;
        elsif rising_edge(clk) then
            current_state <= next_state;
        end if;
    end process;

    -- Detect the input sequence 11 -> 10 -> 00. The output is asserted
    -- combinationally while state_2 receives the final 00 input.
    next_state_logic : process (all)
    begin
        next_state <= state_0;
        output_z   <= '0';

        case current_state is
            when state_0 =>
                if input_a = '1' and input_b = '1' then
                    next_state <= state_1;
                end if;

            when state_1 =>
                if input_a = '1' and input_b = '0' then
                    next_state <= state_2;
                elsif input_a = '1' and input_b = '1' then
                    next_state <= state_1;
                end if;

            when state_2 =>
                if input_a = '0' and input_b = '0' then
                    output_z   <= '1';
                    next_state <= state_0;
                elsif input_a = '1' and input_b = '1' then
                    next_state <= state_1;
                end if;
        end case;
    end process;

    with current_state select
        state_out <= "00" when state_0,
                     "01" when state_1,
                     "10" when state_2;
end architecture rtl;
