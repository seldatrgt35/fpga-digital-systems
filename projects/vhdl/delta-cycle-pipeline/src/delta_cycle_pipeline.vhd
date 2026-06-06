library ieee;
use ieee.std_logic_1164.all;

entity delta_cycle_pipeline is
    port (
        input_a  : in  std_logic;
        input_b  : in  std_logic;
        output_y : out std_logic;
        output_z : out std_logic
    );
end entity delta_cycle_pipeline;

architecture rtl of delta_cycle_pipeline is
    signal internal_x : std_logic;
begin
    -- Signal assignments take effect after the process suspends. Because
    -- internal_x is also in the sensitivity list, input_b reaches output_z
    -- through two delta cycles at the same simulation time.
    delta_process : process (input_a, input_b, internal_x)
    begin
        output_y   <= input_a;
        internal_x <= input_b;
        output_z   <= internal_x;
    end process;
end architecture rtl;
