module mealy_fsm (
    input  wire       clk,
    input  wire       reset,
    input  wire       input_x,
    output wire [1:0] state_out,
    output reg        output_z
);
    localparam [1:0] STATE_0 = 2'b00;
    localparam [1:0] STATE_1 = 2'b01;
    localparam [1:0] STATE_2 = 2'b10;

    reg [1:0] current_state;
    reg [1:0] next_state;

    // Store the current state with an active-high asynchronous reset.
    always @(posedge clk or posedge reset) begin
        if (reset)
            current_state <= STATE_0;
        else
            current_state <= next_state;
    end

    // Compute the next state and Mealy output.
    always @(*) begin
        next_state = current_state;
        output_z = 1'b0;

        case (current_state)
            STATE_0: begin
                if (input_x == 1'b0)
                    next_state = STATE_1;
                else
                    next_state = STATE_2;
            end

            STATE_1: begin
                if (input_x == 1'b0) begin
                    next_state = STATE_1;
                end else begin
                    next_state = STATE_2;
                    output_z = 1'b1;
                end
            end

            STATE_2: begin
                if (input_x == 1'b0) begin
                    next_state = STATE_1;
                    output_z = 1'b1;
                end else begin
                    next_state = STATE_2;
                end
            end

            default: begin
                next_state = STATE_0;
                output_z = 1'b0;
            end
        endcase
    end

    assign state_out = current_state;
endmodule
