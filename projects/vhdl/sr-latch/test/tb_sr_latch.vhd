library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

entity tb_sr_latch is
end entity tb_sr_latch;

architecture test of tb_sr_latch is
    signal set_input   : std_logic := '0';
    signal reset_input : std_logic := '0';
    signal q            : std_logic;
    signal q_n          : std_logic;
begin
    dut : entity work.sr_latch
        port map (
            set_input   => set_input,
            reset_input => reset_input,
            q           => q,
            q_n         => q_n
        );

    stimulus : process
        procedure drive_and_check(
            constant test_set      : in std_logic;
            constant test_reset    : in std_logic;
            constant expected_q    : in std_logic;
            constant expected_q_n  : in std_logic;
            constant case_name     : in string
        ) is
        begin
            set_input   <= test_set;
            reset_input <= test_reset;
            wait for 1 ns;

            assert q = expected_q
                report case_name & ": unexpected Q"
                severity error;
            assert q_n = expected_q_n
                report case_name & ": unexpected Q_n"
                severity error;
        end procedure;
    begin
        drive_and_check('0', '0', '0', '1', "initial hold");
        drive_and_check('1', '0', '1', '0', "set");
        drive_and_check('0', '0', '1', '0', "hold one");
        drive_and_check('0', '1', '0', '1', "reset");
        drive_and_check('0', '0', '0', '1', "hold zero");
        drive_and_check('1', '1', 'X', 'X', "invalid state");
        drive_and_check('0', '1', '0', '1', "recover with reset");

        report "sr-latch passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
