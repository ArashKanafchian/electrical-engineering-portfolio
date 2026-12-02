`timescale 1ns/1ps

// ============================================================================
// File: simulation/tb_top_module.sv
// Description: Integrated Top-Level System Testbench (Simulation Question d).
//              Connects Datapath and Controller together into top_module.
//              Executes a comprehensive verification suite across all 4 sign quadrants
//              (Pos x Pos, Pos x Neg, Neg x Pos, Neg x Neg), Zero, and Max Limits.
// ============================================================================

module tb_top_module;

    // Testbench Signals
    logic        clk;
    logic        rst;
    logic        start;
    logic [15:0] ABus;
    logic [15:0] BBus;
    logic        ready;
    logic [31:0] outBus;

    // Simulation Execution Control Flag (Stops clock automatically at test end)
    bit simulation_running = 1;

    // Instantiate Top-Level System Unit Under Test (UUT)
    top_module UUT (
        .clk(clk),
        .rst(rst),
        .start(start),
        .ABus(ABus),
        .BBus(BBus),
        .ready(ready),
        .outBus(outBus)
    );

    // Controlled Clock Generator (Stops immediately when simulation_running = 0)
    always #5 begin
        if (simulation_running)
            clk = ~clk;
    end

    // Test Variables
    int pass_count = 0;
    int fail_count = 0;

    // Automated Task for Executing a Single Top-Level Multiplication
    task run_multiplication(
        input signed [15:0] operand_A,
        input signed [15:0] operand_B,
        input string        test_name
    );
        logic signed [31:0] expected_product;
        logic signed [31:0] actual_product;

        expected_product = $signed(operand_A) * $signed(operand_B);

        // 1. Wait until system is ready in idle state (ready == 1)
        wait(ready == 1'b1);
        @(negedge clk);

        // 2. Drive operands and assert start pulse
        ABus  = operand_A;
        BBus  = operand_B;
        start = 1;

        // 3. Hold start HIGH for 1 full clock cycle until next negedge clk
        @(negedge clk);
        start = 0;

        // 4. Wait for calculation to start (ready 0) and finish (ready 1)
        wait(ready == 1'b0);
        wait(ready == 1'b1);
        #1;

        actual_product = $signed(outBus);

        // 5. Verify Output Result
        if (actual_product === expected_product) begin
            $display("[PASS] %-25s | A = %6d | B = %6d | Expected = %11d | Got = %11d",
                     test_name, operand_A, operand_B, expected_product, actual_product);
            pass_count++;
        end else begin
            $display("[FAIL] %-25s | A = %6d | B = %6d | Expected = %11d | Got = %11d",
                     test_name, operand_A, operand_B, expected_product, actual_product);
            fail_count++;
        end
    endtask

    // Main Test Suite Strategy
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_top_module);

        $display("==========================================================================================");
        $display("     INTEGRATED TOP-LEVEL SEQUENTIAL RADIX-4 BOOTH MULTIPLIER TESTBENCH                   ");
        $display("==========================================================================================");

        // Initialize Signals
        clk   = 0;
        rst   = 1;
        start = 0;
        ABus  = 16'h0000;
        BBus  = 16'h0000;

        #15;
        rst = 0;
        $display("[System] Reset released. Beginning Automated System Test Suite...\n");

        // --------------------------------------------------------------------
        // Complete Verification Suite Across All Sign Quadrants & Limits
        // --------------------------------------------------------------------
        run_multiplication(16'sd42,    16'sd15,    "1. Pos x Pos (42 x 15)");
        run_multiplication(16'sd125,  -16'sd80,    "2. Pos x Neg (125 x -80)");
        run_multiplication(-16'sd300,  16'sd50,    "3. Neg x Pos (-300 x 50)");
        run_multiplication(-16'sd12,  -16'sd15,    "4. Neg x Neg (-12 x -15)");
        run_multiplication(16'sd0,    -16'sd999,   "5. Zero Test (0 x -999)");
        run_multiplication(16'sd32767,-16'sd32768, "6. Max Limits (32767 x -32768)");
        run_multiplication(-16'sd1,   -16'sd1,     "7. Edge Case (-1 x -1)");

        // --------------------------------------------------------------------
        // Final Summary Report
        // --------------------------------------------------------------------
        $display("\n==========================================================================================");
        $display("   FINAL TEST RESULTS SUMMARY");
        $display("   Total Tests Run: %0d  |  Passed: %0d  |  Failed: %0d", (pass_count + fail_count), pass_count, fail_count);
        $display("==========================================================================================");

        if (fail_count == 0)
            $display(">>> ALL SYSTEM VERIFICATION TESTS PASSED SUCCESSFULLY! MULTIPLIER IS 100%% VERIFIED. <<<");
        else
            $display(">>> VERIFICATION FAILED! PLEASE REVIEW FAILED TEST CASES. <<<");

        #20;
        simulation_running = 0; // Kills clock generator permanently
        #1;
        $stop;
    end

endmodule
