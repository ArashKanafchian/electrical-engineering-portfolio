`timescale 1ns/1ps

// ============================================================================
// Module: top_module (sequential_radix4_booth_multiplier)
// Description: Top-Level Module instantiating Datapath and Controller.
//              Matching Questions 1.e and 1.f from assignment requirements.
// ============================================================================
module top_module (
    input  logic        clk,
    input  logic        rst,
    input  logic        start,
    input  logic [15:0] ABus,
    input  logic [15:0] BBus,
    output logic        ready,
    output logic [31:0] outBus
);
    // Internal Wires Connecting Datapath and Controller
    logic [2:0] sliding_window_wire;
    logic [4:0] Select_B_sig_wire;
    logic       Cin_wire;
    logic       ld_B_wire;
    logic       ld_PA_wire;
    logic       sh_en_wire;
    logic       init_cnt_wire;
    logic       en_cnt_wire;

    // Instantiation of Datapath
    datapath DATAPATH_INST (
        .clk(clk),
        .rst(rst),
        .ld_B(ld_B_wire),
        .ld_PA(ld_PA_wire),
        .sh_en(sh_en_wire),
        .Cin(Cin_wire),
        .Select_B_sig(Select_B_sig_wire),
        .ABus(ABus),
        .BBus(BBus),
        .sliding_window(sliding_window_wire),
        .outBus(outBus)
    );

    // Instantiation of Controller
    controller CONTROLLER_INST (
        .clk(clk),
        .rst(rst),
        .start(start),
        .sliding_window(sliding_window_wire),
        .ready(ready),
        .Select_B_sig(Select_B_sig_wire),
        .Cin(Cin_wire),
        .ld_B(ld_B_wire),
        .init_cnt(init_cnt_wire),
        .ld_PA(ld_PA_wire),
        .en_cnt(en_cnt_wire),
        .sh_en(sh_en_wire)
    );
endmodule
