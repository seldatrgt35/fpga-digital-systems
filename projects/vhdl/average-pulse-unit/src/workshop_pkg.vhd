library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package workshop_pkg is
    -- This timing procedure is intended for simulation and is not synthesizable.
    procedure generate_pulse(
        signal pulse_out : out std_logic
    );

    function average4(
        left_value  : std_logic_vector(3 downto 0);
        right_value : std_logic_vector(3 downto 0);
        upper_value : std_logic_vector(3 downto 0);
        lower_value : std_logic_vector(3 downto 0)
    ) return std_logic_vector;
end package workshop_pkg;

package body workshop_pkg is
    procedure generate_pulse(
        signal pulse_out : out std_logic
    ) is
    begin
        pulse_out <= '1';
        wait for 50 ns;

        pulse_out <= '0';
        wait for 100 ns;
    end procedure generate_pulse;

    function average4(
        left_value  : std_logic_vector(3 downto 0);
        right_value : std_logic_vector(3 downto 0);
        upper_value : std_logic_vector(3 downto 0);
        lower_value : std_logic_vector(3 downto 0)
    ) return std_logic_vector is
        variable sum_result     : unsigned(5 downto 0);
        variable average_result : unsigned(5 downto 0);
    begin
        sum_result :=
            resize(unsigned(left_value), sum_result'length) +
            resize(unsigned(right_value), sum_result'length) +
            resize(unsigned(upper_value), sum_result'length) +
            resize(unsigned(lower_value), sum_result'length);

        -- Integer division intentionally discards any fractional remainder.
        average_result := sum_result / 4;
        return std_logic_vector(average_result(3 downto 0));
    end function average4;
end package body workshop_pkg;
