library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

entity tb_delta_cycle_pipeline is
end entity tb_delta_cycle_pipeline;

architecture test of tb_delta_cycle_pipeline is
    signal input_a  : std_logic := '0';
    signal input_b  : std_logic := '0';
    signal output_y : std_logic;
    signal output_z : std_logic;
begin
    dut : entity work.delta_cycle_pipeline
        port map (
            input_a  => input_a,
            input_b  => input_b,
            output_y => output_y,
            output_z => output_z
        );

    stimulus : process
    begin
        -- Allow initialization events to settle.
        wait for 1 ns;
        assert output_y = '0' and output_z = '0'
            report "Unexpected initialized outputs"
            severity error;

        input_b <= '1';

        -- First delta cycle applies input_b, but output_z still has old data.
        wait for 0 ns;
        assert output_z = '0'
            report "output_z changed before the internal signal"
            severity error;

        -- Second delta cycle updates internal_x and schedules output_z.
        wait for 0 ns;
        assert output_z = '0'
            report "output_z changed in the same delta as internal_x"
            severity error;

        -- Third delta cycle commits the new output_z value.
        wait for 0 ns;
        assert output_z = '1'
            report "output_z did not settle after two propagation deltas"
            severity error;

        input_a <= '1';
        wait for 0 ns;
        assert output_y = '0'
            report "output_y changed before its scheduled delta"
            severity error;
        wait for 0 ns;
        assert output_y = '1'
            report "output_y did not update after one propagation delta"
            severity error;

        report "delta-cycle-pipeline passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
