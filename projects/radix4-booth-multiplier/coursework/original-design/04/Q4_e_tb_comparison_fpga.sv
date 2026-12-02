`timescale 1ns/1ps

// ============================================================================
// File: 05_tb_comparison_fpga.sv
// Description: Dual-Instantiation Side-by-Side Comparison Testbench.
//              Instantiates BOTH:
//              1. Ideal RTL top_module (Zero-delay reference model)
//              2. Post-Fit FPGA top_block (Physical Cyclone IV E Netlist + SDF Delays)
//              Verifies functional equivalence and displays delay contrasts.
// ============================================================================

module tb_comparison_fpga;

    // Common Control & Stimulus Signals
    logic        clk;
    logic        rst;
    logic        start;
    logic [15:0] ABus;
    logic [15:0] BBus;

    // Instance 1 Output Signals (Ideal RTL Reference Model)
    logic        ready_rtl;
    logic [31:0] outBus_rtl;

    // Instance 2 Output Signals (Post-Fit Cyclone IV E FPGA Netlist with SDF Delays)
    logic        ready_fpga;
    logic [31:0] outBus_fpga;

    // Real-Time Comparison Signals (Visible in ModelSim Waveform Window)
    wire propagation_skew_flag = (outBus_rtl !== outBus_fpga);
    wire signed [31:0] settling_difference = $signed(outBus_fpga) - $signed(outBus_rtl);

    // Controlled Clock Generator (Halts automatically when simulation_running = 0)
    bit simulation_running = 1;

    always #5 begin
        if (simulation_running)
            clk = ~clk;
    end

    // ------------------------------------------------------------------------
    // 1. Instantiate Ideal RTL Top-Level Reference Unit (Zero Delay)
    // ------------------------------------------------------------------------
    top_module UUT_RTL (
        .clk(clk),
        .rst(rst),
        .start(start),
        .ABus(ABus),
        .BBus(BBus),
        .ready(ready_rtl),
        .outBus(outBus_rtl)
    );

    // ------------------------------------------------------------------------
    // 2. Instantiate Post-Fit Cyclone IV E FPGA Netlist Unit (With SDF Delays)
    // ------------------------------------------------------------------------
    top_block UUT_FPGA (
        .clk(clk),
        .rst(rst),
        .start(start),
        .ABus(ABus),
        .BBus(BBus),
        .ready(ready_fpga),
        .outBus(outBus_fpga)
    );

    // Annotate Cyclone IV E Physical SDF Timing Delays onto FPGA Netlist Unit
    initial begin
        $sdf_annotate("Q4_c_top_module_v.sdo", UUT_FPGA);
    end

    // Verification Counters
    int pass_count = 0;
    int fail_count = 0;

    // Automated Task for Dual Side-by-Side Verification
    task run_comparison_test(
        input signed [15:0] operand_A,
        input signed [15:0] operand_B,
        input string        test_name
    );
        logic signed [31:0] expected_product;
        expected_product = $signed(operand_A) * $signed(operand_B);

        // Wait until both RTL and FPGA models are in ready idle state
        wait(ready_rtl == 1'b1 && ready_fpga == 1'b1);

        // Drive inputs on falling clock edge
        @(negedge clk);
        ABus  = operand_A;
        BBus  = operand_B;
        start = 1;

        // Hold start HIGH for 1 clock period
        @(negedge clk);
        start = 0;

        // Wait for 8-cycle computation completion on both models
        wait(ready_rtl == 1'b0);
        wait(ready_rtl == 1'b1 && ready_fpga == 1'b1);
        #2; // Small delta buffer to observe delay settling on waveform

        // Compare Outputs
        if ($signed(outBus_rtl) === expected_product && $signed(outBus_fpga) === expected_product) begin
            $display("[FPGA MATCH PASS] %-25s | A = %6d | B = %6d | Expected = %11d | RTL = %11d | FPGA = %11d",
                     test_name, operand_A, operand_B, expected_product, $signed(outBus_rtl), $signed(outBus_fpga));
            pass_count++;
        end else begin
            $display("[FPGA MISMATCH FAIL] %-25s | A = %6d | B = %6d | Expected = %11d | RTL = %11d | FPGA = %11d",
                     test_name, operand_A, operand_B, expected_product, $signed(outBus_rtl), $signed(outBus_fpga));
            fail_count++;
        end
    endtask

    // Main Test Sequence
    initial begin
        $display("==========================================================================================================");
        $display("     FPGA POST-FIT TIMING VS IDEAL RTL SIDE-BY-SIDE COMPARISON TESTBENCH                                  ");
        $display("==========================================================================================================");

        clk   = 0;
        rst   = 1;
        start = 0;
        ABus  = 16'h0000;
        BBus  = 16'h0000;

        #15;
        rst = 0;
        $display("[System] Reset released. Testing Ideal RTL vs Cyclone IV E FPGA Netlist...\n");

        // Execute All 7 Verification Test Cases Across All Sign Quadrants & Limits
        run_comparison_test(16'sd42,    16'sd15,    "1. Pos x Pos (42 x 15)");
        run_comparison_test(16'sd125,  -16'sd80,    "2. Pos x Neg (125 x -80)");
        run_comparison_test(-16'sd300,  16'sd50,    "3. Neg x Pos (-300 x 50)");
        run_comparison_test(-16'sd12,  -16'sd15,    "4. Neg x Neg (-12 x -15)");
        run_comparison_test(16'sd0,    -16'sd999,   "5. Zero Test (0 x -999)");
        run_comparison_test(16'sd32767,-16'sd32768, "6. Max Limits (32767 x -32768)");
        run_comparison_test(-16'sd1,   -16'sd1,     "7. Edge Case (-1 x -1)");

        $display("\n==========================================================================================================");
        $display("   FINAL DUAL-MODEL COMPARISON TEST RESULTS");
        $display("   Total Tests Run: %0d  |  Passed: %0d  |  Failed: %0d", (pass_count + fail_count), pass_count, fail_count);
        $display("==========================================================================================================");

        if (fail_count == 0)
            $display(">>> SUCCESS: FPGA CYCLONE IV E NETLIST IS 100%% EQUIVALENT TO IDEAL RTL MODEL! <<<");
        else
            $display(">>> WARNING: MISMATCH DETECTED BETWEEN RTL AND FPGA TIMING SIMULATION! <<<");

        #20;
        simulation_running = 0; // Kills clock generator automatically
        #1;
        $stop;
    end

endmodule
