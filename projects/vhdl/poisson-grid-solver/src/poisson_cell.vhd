library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.poisson_pkg.all;

entity poisson_cell is
    port (
        left_value  : in  cell_value;
        right_value : in  cell_value;
        upper_value : in  cell_value;
        lower_value : in  cell_value;
        result      : out cell_value
    );
end entity poisson_cell;

architecture rtl of poisson_cell is
begin
    -- A cell performs one Jacobi update from its four neighbors.
    result <= average_neighbors(
        left_value,
        right_value,
        upper_value,
        lower_value
    );
end architecture rtl;
