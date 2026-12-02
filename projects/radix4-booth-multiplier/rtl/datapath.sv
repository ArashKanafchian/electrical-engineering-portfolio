`timescale 1ns/1ps

// ============================================================================
// Module: B_Processor
// Description: Generates multiplicand options (0, +B, +2B, -B, -2B) and
//              selects the appropriate 18-bit operand based on Select_B_sig.
// ============================================================================
module B_Processor (
    input  logic        clk,
    input  logic        rst,
    input  logic [15:0] BBus,
    input  logic        ld_B,
    input  logic [4:0]  Select_B_sig, // 5-bit one-hot selector from Controller
    output logic [17:0] mux_out
);
    logic [15:0] B_reg;
    logic signed [17:0] B_ext;
    logic signed [17:0] B_2x;

    // B Register
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            B_reg <= 16'h0000;
        else if (ld_B)
            B_reg <= BBus;
    end

    // Sign Extension and 2B Left Shift Wire Harnesses
    assign B_ext = {{2{B_reg[15]}}, B_reg};          // +1B: 18 bits
    assign B_2x  = {B_reg[15], B_reg, 1'b0};        // +2B: 18 bits

    // Select_B_sig Mapping:
    // Select_B_sig[4] -> -2B
    // Select_B_sig[3] -> +2B
    // Select_B_sig[2] -> -B
    // Select_B_sig[1] -> +B
    // Select_B_sig[0] -> nothing (0)

    always_comb begin
        case (Select_B_sig)
            5'b10000: mux_out = ~B_2x;   // -2B (Bitwise inverted, Cin=1 added in Adder)
            5'b01000: mux_out = B_2x;    // +2B
            5'b00100: mux_out = ~B_ext;  // -B  (Bitwise inverted, Cin=1 added in Adder)
            5'b00010: mux_out = B_ext;   // +B
            default:  mux_out = 18'h00000; // nothing (0)
        endcase
    end
endmodule


// ============================================================================
// Module: Core_Adder
// Description: 18-Bit Parallel Full Adder. Sums P_state, mux_out, and Cin.
//              Raw Carry-Out is discarded as required by Two's Complement math.
// ============================================================================
module Core_Adder (
    input  logic [17:0] P_input,
    input  logic [17:0] mux_input,
    input  logic        Cin,
    output logic [17:0] adder_out
);
    assign adder_out = P_input + mux_input + {17'b0, Cin};
endmodule


// ============================================================================
// Module: PA_Shift_Register
// Description: Unified 35-Bit Register Array storing P [34:17], A [16:1], A_-1 [0].
//              Uses entrance MUX controlled by sh_en for load vs >>> 2 shift.
// ============================================================================
module PA_Shift_Register (
    input  logic        clk,
    input  logic        rst,
    input  logic        ld_PA,
    input  logic        sh_en,
    input  logic [15:0] ABus,
    input  logic [17:0] adder_out,
    output logic [34:0] reg_state,
    output logic [2:0]  sliding_window,
    output logic [31:0] outBus
);
    logic [34:0] next_reg_state;

    // Entrance 2-to-1 MUX & Shifter Stage
    // When sh_en == 0: Initial load {P=0, A=ABus, A_-1=0}
    // When sh_en == 1: Shift-while-loading $signed({adder_out, reg_state[16:0]}) >>> 2
    always_comb begin
        if (!sh_en) begin
            next_reg_state = {18'h00000, ABus, 1'b0};
        end else begin
            next_reg_state = $signed({adder_out, reg_state[16:0]}) >>> 2;
        end
    end

    // 35-Bit Register Array Flip-Flops
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            reg_state <= 35'h0;
        else if (ld_PA)
            reg_state <= next_reg_state;
    end

    // Output taps for the Booth window and signed product
    assign sliding_window = reg_state[2:0];    // Taps {A[1], A[0], A_-1}
    assign outBus         = reg_state[32:1];   // Taps 32-bit product from P[15:0] & A[15:0]
endmodule


// ============================================================================
// Module: Datapath
// Description: Structural interconnect for the Booth datapath.
//              Receives Cin control signal directly from Controller.
// ============================================================================
module datapath (
    input  logic        clk,
    input  logic        rst,
    input  logic        ld_B,
    input  logic        ld_PA,
    input  logic        sh_en,
    input  logic        Cin,          // Carry-in signal issued by Controller
    input  logic [4:0]  Select_B_sig, // Selector issued by Controller
    input  logic [15:0] ABus,
    input  logic [15:0] BBus,
    output logic [2:0]  sliding_window,
    output logic [31:0] outBus
);
    logic [17:0] mux_to_adder;
    logic [17:0] adder_to_shifter;
    logic [34:0] full_reg_state;

    // Multiplicand selector, adder, and partial-product register
    B_Processor B_PROC_BLOCK (
        .clk(clk),
        .rst(rst),
        .BBus(BBus),
        .ld_B(ld_B),
        .Select_B_sig(Select_B_sig),
        .mux_out(mux_to_adder)
    );

    Core_Adder ADDER_BLOCK (
        .P_input(full_reg_state[34:17]),
        .mux_input(mux_to_adder),
        .Cin(Cin),
        .adder_out(adder_to_shifter)
    );

    PA_Shift_Register UNIFIED_REG_BLOCK (
        .clk(clk),
        .rst(rst),
        .ld_PA(ld_PA),
        .sh_en(sh_en),
        .ABus(ABus),
        .adder_out(adder_to_shifter),
        .reg_state(full_reg_state),
        .sliding_window(sliding_window),
        .outBus(outBus)
    );
endmodule
