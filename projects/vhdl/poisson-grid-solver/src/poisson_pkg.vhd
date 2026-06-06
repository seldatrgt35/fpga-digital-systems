library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package poisson_pkg is
    -- Five bits represent the integer range used by every grid cell.
    subtype cell_value is unsigned(4 downto 0);

    function average_neighbors(
        left_value  : cell_value;
        right_value : cell_value;
        upper_value : cell_value;
        lower_value : cell_value
    ) return cell_value;
end package poisson_pkg;

package body poisson_pkg is
    function average_neighbors(
        left_value  : cell_value;
        right_value : cell_value;
        upper_value : cell_value;
        lower_value : cell_value
    ) return cell_value is
        variable sum : unsigned(6 downto 0);
    begin
        -- Seven bits are sufficient for the maximum sum: 4 * 31 = 124.
        sum :=
            resize(left_value, sum'length) +
            resize(right_value, sum'length) +
            resize(upper_value, sum'length) +
            resize(lower_value, sum'length);

        return resize(sum / 4, cell_value'length);
    end function average_neighbors;
end package body poisson_pkg;
