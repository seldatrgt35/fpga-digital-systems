library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library std;
use std.env.all;

use work.poisson_pkg.all;

entity tb_poisson_solver is
end entity tb_poisson_solver;

architecture test of tb_poisson_solver is
    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';

    signal c1, c2, c3, c4   : cell_value;
    signal c5, c6, c7, c8   : cell_value;
    signal c9, c10, c11, c12: cell_value;
begin
    dut : entity work.poisson_solver
        port map (
            clk   => clk,
            reset => reset,
            c1    => c1,
            c2    => c2,
            c3    => c3,
            c4    => c4,
            c5    => c5,
            c6    => c6,
            c7    => c7,
            c8    => c8,
            c9    => c9,
            c10   => c10,
            c11   => c11,
            c12   => c12
        );

    clk <= not clk after 5 ns;

    stimulus : process
        procedure check_value(
            constant actual_value  : in cell_value;
            constant expected_value: in natural;
            constant cell_name     : in string
        ) is
        begin
            assert to_integer(actual_value) = expected_value
                report cell_name & ": unexpected cell value"
                severity error;
        end procedure;
    begin
        wait for 12 ns;
        reset <= '0';

        -- First iteration starts from an all-zero interior grid.
        wait until rising_edge(clk);
        wait for 1 ns;
        check_value(c1, 4, "iteration 1, c1");
        check_value(c2, 0, "iteration 1, c2");
        check_value(c3, 0, "iteration 1, c3");
        check_value(c4, 4, "iteration 1, c4");
        check_value(c5, 4, "iteration 1, c5");
        check_value(c8, 4, "iteration 1, c8");
        check_value(c9, 4, "iteration 1, c9");
        check_value(c12, 4, "iteration 1, c12");

        -- The second iteration verifies neighbor-to-neighbor propagation.
        wait until rising_edge(clk);
        wait for 1 ns;
        check_value(c1, 5, "iteration 2, c1");
        check_value(c2, 1, "iteration 2, c2");
        check_value(c3, 1, "iteration 2, c3");
        check_value(c4, 5, "iteration 2, c4");
        check_value(c5, 6, "iteration 2, c5");
        check_value(c6, 1, "iteration 2, c6");
        check_value(c7, 1, "iteration 2, c7");
        check_value(c8, 6, "iteration 2, c8");
        check_value(c9, 5, "iteration 2, c9");
        check_value(c10, 1, "iteration 2, c10");
        check_value(c11, 1, "iteration 2, c11");
        check_value(c12, 5, "iteration 2, c12");

        report "poisson-grid-solver passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
