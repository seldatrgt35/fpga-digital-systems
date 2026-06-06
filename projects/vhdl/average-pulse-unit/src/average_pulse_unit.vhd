library ieee;
use ieee.std_logic_1164.all;

use work.workshop_pkg.all;

entity average_pulse_unit is
    port (
        left_input   : in  std_logic_vector(3 downto 0);
        right_input  : in  std_logic_vector(3 downto 0);
        upper_input  : in  std_logic_vector(3 downto 0);
        lower_input  : in  std_logic_vector(3 downto 0);
        average_out  : out std_logic_vector(3 downto 0);
        pulse_out    : out std_logic
    );
end entity average_pulse_unit;

architecture simulation of average_pulse_unit is
begin
    -- The pulse generator demonstrates a procedure containing wait statements.
    -- Consequently, this process is a simulation example rather than RTL.
    pulse_generator : process
    begin
        while true loop
            generate_pulse(pulse_out);
        end loop;
    end process;

    -- Model the average calculation with a ten-nanosecond propagation delay.
    average_out <= average4(
        left_input,
        right_input,
        upper_input,
        lower_input
    ) after 10 ns;
end architecture simulation;
