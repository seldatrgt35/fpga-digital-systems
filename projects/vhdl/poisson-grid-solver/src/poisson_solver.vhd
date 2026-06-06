library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.poisson_pkg.all;

entity poisson_solver is
    port (
        clk   : in  std_logic;
        reset : in  std_logic;
        c1    : out cell_value;
        c2    : out cell_value;
        c3    : out cell_value;
        c4    : out cell_value;
        c5    : out cell_value;
        c6    : out cell_value;
        c7    : out cell_value;
        c8    : out cell_value;
        c9    : out cell_value;
        c10   : out cell_value;
        c11   : out cell_value;
        c12   : out cell_value
    );
end entity poisson_solver;

architecture structural of poisson_solver is
    constant boundary_left_right : cell_value := to_unsigned(16, cell_value'length);
    constant boundary_top_bottom : cell_value := to_unsigned(0, cell_value'length);

    signal current_1, current_2, current_3, current_4   : cell_value := (others => '0');
    signal current_5, current_6, current_7, current_8   : cell_value := (others => '0');
    signal current_9, current_10, current_11, current_12: cell_value := (others => '0');

    signal next_1, next_2, next_3, next_4   : cell_value;
    signal next_5, next_6, next_7, next_8   : cell_value;
    signal next_9, next_10, next_11, next_12: cell_value;
begin
    -- Row 1
    cell_1 : entity work.poisson_cell
        port map (boundary_left_right, current_2, boundary_top_bottom, current_5, next_1);
    cell_2 : entity work.poisson_cell
        port map (current_1, current_3, boundary_top_bottom, current_6, next_2);
    cell_3 : entity work.poisson_cell
        port map (current_2, current_4, boundary_top_bottom, current_7, next_3);
    cell_4 : entity work.poisson_cell
        port map (current_3, boundary_left_right, boundary_top_bottom, current_8, next_4);

    -- Row 2
    cell_5 : entity work.poisson_cell
        port map (boundary_left_right, current_6, current_1, current_9, next_5);
    cell_6 : entity work.poisson_cell
        port map (current_5, current_7, current_2, current_10, next_6);
    cell_7 : entity work.poisson_cell
        port map (current_6, current_8, current_3, current_11, next_7);
    cell_8 : entity work.poisson_cell
        port map (current_7, boundary_left_right, current_4, current_12, next_8);

    -- Row 3
    cell_9 : entity work.poisson_cell
        port map (boundary_left_right, current_10, current_5, boundary_top_bottom, next_9);
    cell_10 : entity work.poisson_cell
        port map (current_9, current_11, current_6, boundary_top_bottom, next_10);
    cell_11 : entity work.poisson_cell
        port map (current_10, current_12, current_7, boundary_top_bottom, next_11);
    cell_12 : entity work.poisson_cell
        port map (current_11, boundary_left_right, current_8, boundary_top_bottom, next_12);

    -- All cells update together, implementing a synchronous Jacobi iteration.
    registers : process (clk, reset)
    begin
        if reset = '1' then
            current_1  <= (others => '0');
            current_2  <= (others => '0');
            current_3  <= (others => '0');
            current_4  <= (others => '0');
            current_5  <= (others => '0');
            current_6  <= (others => '0');
            current_7  <= (others => '0');
            current_8  <= (others => '0');
            current_9  <= (others => '0');
            current_10 <= (others => '0');
            current_11 <= (others => '0');
            current_12 <= (others => '0');
        elsif rising_edge(clk) then
            current_1  <= next_1;
            current_2  <= next_2;
            current_3  <= next_3;
            current_4  <= next_4;
            current_5  <= next_5;
            current_6  <= next_6;
            current_7  <= next_7;
            current_8  <= next_8;
            current_9  <= next_9;
            current_10 <= next_10;
            current_11 <= next_11;
            current_12 <= next_12;
        end if;
    end process;

    c1  <= current_1;
    c2  <= current_2;
    c3  <= current_3;
    c4  <= current_4;
    c5  <= current_5;
    c6  <= current_6;
    c7  <= current_7;
    c8  <= current_8;
    c9  <= current_9;
    c10 <= current_10;
    c11 <= current_11;
    c12 <= current_12;
end architecture structural;
