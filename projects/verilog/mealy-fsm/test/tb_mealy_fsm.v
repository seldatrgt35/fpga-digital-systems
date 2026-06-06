`timescale 1ns/1ps

module tb_mealy_fsm;
    reg        clk;
    reg        reset;
    reg        input_x;
    wire [1:0] state_out;
    wire       output_z;

    mealy_fsm dut (
        .clk(clk),
        .reset(reset),
        .input_x(input_x),
        .state_out(state_out),
        .output_z(output_z)
    );

    always #5 clk = ~clk;

    task apply_transition;
        input       test_input;
        input       expected_z;
        input [1:0] expected_state;
        begin
            @(negedge clk);
            input_x = test_input;
            #1;

            if (output_z !== expected_z)
                $fatal(1, "Unexpected Mealy output");

            @(posedge clk);
            #1;

            if (state_out !== expected_state)
                $fatal(1, "Unexpected next state");
        end
    endtask

    initial begin
        $dumpfile(".build/mealy-fsm/waves.vcd");
        $dumpvars(0, tb_mealy_fsm);

        clk = 1'b0;
        reset = 1'b1;
        input_x = 1'b0;

        #2;
        if (state_out !== 2'b00)
            $fatal(1, "Reset did not select state 0");

        @(negedge clk);
        reset = 1'b0;

        apply_transition(1'b0, 1'b0, 2'b01);
        apply_transition(1'b0, 1'b0, 2'b01);
        apply_transition(1'b1, 1'b1, 2'b10);
        apply_transition(1'b1, 1'b0, 2'b10);
        apply_transition(1'b0, 1'b1, 2'b01);

        reset = 1'b1;
        #1;
        if (state_out !== 2'b00)
            $fatal(1, "Asynchronous reset did not restore state 0");

        $display("mealy-fsm passed");
        $finish;
    end
endmodule
