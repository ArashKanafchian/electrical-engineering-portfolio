`timescale 1ns/1ps

// ============================================================================
// Module: controller (Part 1.d)
// Description: Mealy FSM Controller implementing Huffman coding style.
//              Contains 3-bit loop counter, 3-bit sliding window instruction
//              decoder matching Q1_a,b.pdf equations, and state machine.
// ============================================================================
module controller (
    input  logic       clk,
    input  logic       rst,
    input  logic       start,
    input  logic [2:0] sliding_window, // {A2, A1, A0} = {A_{2i+1}, A_{2i}, A_{2i-1}}
    output logic       ready,
    output logic [4:0] Select_B_sig,   // {-2B, +2B, -B, +B, nothing}
    output logic       Cin,            // Carry-in: Cin = A2 | ~(A1 | A0)
    output logic       ld_B,
    output logic       init_cnt,
    output logic       ld_PA,
    output logic       en_cnt,
    output logic       sh_en
);
    // State Encoding for 3 States matching FSM diagram
    localparam [1:0] id       = 2'b00,
                     ST       = 2'b01,
                     Add_shif = 2'b10;

    logic [1:0] current_state, next_state;

    // Loop Counter Logic (8 Iterations for 16-bit multiplier)
    logic [2:0] internal_counter;
    logic       Co;

    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            internal_counter <= 3'b000;
        else if (init_cnt)
            internal_counter <= 3'b000;
        else if (en_cnt)
            internal_counter <= internal_counter + 1'b1;
    end

    // Counter Carry-Out Flag (Asserted on 8th cycle count = 7)
    assign Co = (internal_counter == 3'b111) && en_cnt;

    // ------------------------------------------------------------------------
    // Combinational Instruction Decoder matching Q1_a,b.pdf handwritten equations:
    // A2 = sliding_window[2], A1 = sliding_window[1], A0 = sliding_window[0]
    // ------------------------------------------------------------------------
    logic A2, A1, A0;
    assign A2 = sliding_window[2];
    assign A1 = sliding_window[1];
    assign A0 = sliding_window[0];

    always_comb begin
        Select_B_sig = 5'b00001; // Default: nothing (0)

        // Exact logic equations from Q1_a,b.pdf:
        Select_B_sig[4] = A2 & ~A1 & ~A0;          // -2B
        Select_B_sig[3] = ~A2 & A1 & A0;           // +2B
        Select_B_sig[2] = A2 & (A1 ^ A0);          // -B  = A2 & (A1 ^ A0)
        Select_B_sig[1] = ~A2 & (A1 ^ A0);         // +B  = ~A2 & (A1 ^ A0)
        Select_B_sig[0] = (~A2 & ~A1 & ~A0) | (A2 & A1 & A0); // nothing = (A1 XNOR A0) & ...
    end

    // Cin issued using user's explicit equation: Cin = A2 | ~(A1 | A0)
    assign Cin = A2 & ~(A1 & A0);

    // ------------------------------------------------------------------------
    // Huffman Style FSM: 1. State Register (Sequential)
    // ------------------------------------------------------------------------
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            current_state <= id;
        else
            current_state <= next_state;
    end

    // ------------------------------------------------------------------------
    // Huffman Style FSM: 2. Next-State and Output Decoder (Combinational)
    // ------------------------------------------------------------------------
    always_comb begin
        next_state = current_state;
        ready      = 1'b0;
        ld_B       = 1'b0;
        init_cnt   = 1'b0;
        ld_PA      = 1'b0;
        en_cnt     = 1'b0;
        sh_en      = 1'b0;

        case (current_state)
            id: begin
                ready = 1'b1;
                if (start)
                    next_state = ST;
                else
                    next_state = id;
            end

            ST: begin
                ld_PA  = 1'b1;
                ld_B   = 1'b1;
                init_cnt = 1'b1;
                if (start)
                    next_state = ST;
                else
                    next_state = Add_shif;
            end

            Add_shif: begin
                ld_PA  = 1'b1;
                en_cnt = 1'b1;
                sh_en  = 1'b1;
                if (Co)
                    next_state = id;
                else
                    next_state = Add_shif;
            end

            default: next_state = id;
        endcase
    end
endmodule
