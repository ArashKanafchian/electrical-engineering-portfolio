`timescale 1ns/1ps

// ============================================================================
// File: tb_comparison_asic.sv
// Description: Dual-Instantiation Comparison Testbench (RTL vs 45nm Netlist).
//              Instantiates Ideal RTL Top Module AND Gate-Level Netlist side-by-side.
//              Provides a direct visual contrast on the waveform between:
//              1. Ideal Zero-Delay RTL Signals
//              2. Real Gate-Level Propagation Delays & Settling Glitches
// ============================================================================

module tb_comparison_asic;

    // Shared Input Testbench Signals
    logic        clk;
    logic        rst;
    logic        start;
    logic [15:0] ABus;
    logic [15:0] BBus;

    // Simulation Execution Control Flag (Stops clock automatically at test end)
    bit simulation_running = 1;

    // Ideal RTL Module Outputs
    logic        ready_ideal_RTL;
    logic [31:0] outBus_ideal_RTL;

    // Real 45nm Gate Netlist Outputs
    logic        ready_45nm_GATE;
    logic [31:0] outBus_45nm_GATE;

    // Delay & Skew Contrast Indicators for Waveform View
    logic        propagation_skew_flag;
    logic [31:0] settling_difference;

    // 1. Instantiate Ideal Zero-Delay RTL Multiplier
    top_module UUT_IDEAL_RTL (
        .clk(clk),
        .rst(rst),
        .start(start),
        .ABus(ABus),
        .BBus(BBus),
        .ready(ready_ideal_RTL),
        .outBus(outBus_ideal_RTL)
    );

    // 2. Instantiate Real 45nm Gate-Level Netlist Multiplier
    top_module_gate UUT_45NM_GATE (
        .clk(clk),
        .rst(rst),
        .start(start),
        .ABus(ABus),
        .BBus(BBus),
        .ready(ready_45nm_GATE),
        .outBus(outBus_45nm_GATE)
    );

    // Controlled Clock Generator (Stops immediately when simulation_running = 0)
    always #5 begin
        if (simulation_running)
            clk = ~clk;
    end

    // Continuous Real-Time Propagation Delay & Skew Contrast Monitoring
    assign propagation_skew_flag = (outBus_ideal_RTL !== outBus_45nm_GATE) || (ready_ideal_RTL !== ready_45nm_GATE);
    assign settling_difference   = outBus_ideal_RTL ^ outBus_45nm_GATE;

    // Test Variables
    int match_count = 0;
    int error_count = 0;

    // Automated Task for Dual Multiplication & Propagation Delay Comparison
    task run_dual_comparison(
        input signed [15:0] operand_A,
        input signed [15:0] operand_B,
        input string        test_name
    );
        logic signed [31:0] expected_product;
        expected_product = $signed(operand_A) * $signed(operand_B);

        // Wait for both modules to reach ready state
        wait(ready_ideal_RTL && ready_45nm_GATE);

        // Drive inputs on falling clock edge
        @(negedge clk);
        ABus  = operand_A;
        BBus  = operand_B;
        start = 1;

        @(negedge clk);
        start = 0;

        // Wait for calculation to complete on both modules
        wait(!ready_ideal_RTL);
        wait(ready_ideal_RTL && ready_45nm_GATE);
        #2; // Allow gate settling margin

        if (outBus_ideal_RTL === expected_product && outBus_45nm_GATE === expected_product) begin
            $display("[DUAL MATCH PASS] %-25s | Ideal RTL = %11d | 45nm Netlist = %11d | Equivalence Verified!",
                     test_name, $signed(outBus_ideal_RTL), $signed(outBus_45nm_GATE));
            match_count++;
        end else begin
            $display("[DUAL MISMATCH FAIL] %-25s | Ideal RTL = %11d | 45nm Netlist = %11d",
                     test_name, $signed(outBus_ideal_RTL), $signed(outBus_45nm_GATE));
            error_count++;
        end
    endtask

    // Initial Test Sequence
    initial begin
        $dumpfile("dump_comparison.vcd");
        $dumpvars(0, tb_comparison_asic);

        $display("==========================================================================================");
        $display("   IDEAL RTL vs 45nm GATE-LEVEL NETLIST PROPAGATION DELAY COMPARISON TESTBENCH           ");
        $display("==========================================================================================");

        clk   = 0;
        rst   = 1;
        start = 0;
        ABus  = 16'h0000;
        BBus  = 16'h0000;

        #15;
        rst = 0;
        $display("[Comparison] Reset released. Running side-by-side comparison suite...\n");

        run_dual_comparison(16'sd42,    16'sd15,    "1. Pos x Pos (42 x 15)");
        run_dual_comparison(16'sd125,  -16'sd80,    "2. Pos x Neg (125 x -80)");
        run_dual_comparison(-16'sd300,  16'sd50,    "3. Neg x Pos (-300 x 50)");
        run_dual_comparison(-16'sd12,  -16'sd15,    "4. Neg x Neg (-12 x -15)");
        run_dual_comparison(16'sd0,    -16'sd999,   "5. Zero Test (0 x -999)");
        run_dual_comparison(16'sd32767,-16'sd32768, "6. Max Limits (32767 x -32768)");
        run_dual_comparison(-16'sd1,   -16'sd1,     "7. Edge Case (-1 x -1)");

        $display("\n==========================================================================================");
        $display("   COMPARISON SUMMARY");
        $display("   Total Tests: %0d  |  Dual Matches: %0d  |  Mismatches: %0d",
                 (match_count + error_count), match_count, error_count);
        $display("==========================================================================================");

        if (error_count == 0)
            $display(">>> PERFECT FUNCTIONAL EQUIVALENCE BETWEEN IDEAL RTL & 45nm NETLIST! <<<");
        else
            $display(">>> MISMATCH DETECTED BETWEEN RTL AND GATE NETLIST! <<<");

        #30;
        $display("[System] Verification complete. Auto-terminating simulation clock.");
        simulation_running = 0; // Kills clock generator loop permanently
        #1;
        $stop;
    end

endmodule
