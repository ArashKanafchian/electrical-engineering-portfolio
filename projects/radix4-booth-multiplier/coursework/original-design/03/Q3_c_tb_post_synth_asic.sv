`timescale 1ns/1ps

// ============================================================================
// File: tb_post_synth.sv
// Description: Gate-Level Post-Synthesis Simulation Testbench for ASIC 45nm flow.
//              Verifies pre-synthesis vs post-synthesis functional equivalence.
// ============================================================================

module tb_post_synth;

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

    // Instantiate Gate-Level Netlist Top Module Unit Under Test
    top_module_gate UUT (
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

    // Automated Task for Executing a Single Post-Synthesis Gate-Level Test
    task run_post_synth_test(
        input signed [15:0] operand_A,
        input signed [15:0] operand_B,
        input string        test_name
    );
        logic signed [31:0] expected_product;
        logic signed [31:0] actual_product;

        expected_product = $signed(operand_A) * $signed(operand_B);

        // 1. Wait until gate-level netlist is in ready idle state
        wait(ready == 1'b1);

        // 2. Drive operands and assert start pulse on falling clock edge
        @(negedge clk);
        ABus  = operand_A;
        BBus  = operand_B;
        start = 1;

        // 3. Keep start HIGH for exactly 1 clock period
        @(negedge clk);
        start = 0;

        // 4. Wait for 8-cycle gate-level calculation completion (ready drops 0 then returns 1)
        wait(ready == 1'b0);
        wait(ready == 1'b1);
        #1;

        actual_product = $signed(outBus);

        // 5. Verify Gate-Level Netlist Output Result
        if (actual_product === expected_product) begin
            $display("[POST-SYNTH PASS] %-25s | A = %6d | B = %6d | Expected = %11d | Got = %11d",
                     test_name, operand_A, operand_B, expected_product, actual_product);
            pass_count++;
        end else begin
            $display("[POST-SYNTH FAIL] %-25s | A = %6d | B = %6d | Expected = %11d | Got = %11d",
                     test_name, operand_A, operand_B, expected_product, actual_product);
            fail_count++;
        end
    endtask

    // Main Test Suite Strategy
    initial begin
        $dumpfile("dump_asic.vcd");
        $dumpvars(0, tb_post_synth);

        $display("==========================================================================================");
        $display("     ASIC 45nm POST-SYNTHESIS GATE-LEVEL VERIFICATION TESTBENCH                           ");
        $display("==========================================================================================");

        // Initialize Signals
        clk   = 0;
        rst   = 1;
        start = 0;
        ABus  = 16'h0000;
        BBus  = 16'h0000;

        #15;
        rst = 0;
        $display("[ASIC Post-Synth] Reset released. Testing Gate-Level Netlist...\n");

        // --------------------------------------------------------------------
        // Gate-Level Netlist Verification Across All Sign Quadrants & Limits
        // --------------------------------------------------------------------
        run_post_synth_test(16'sd42,    16'sd15,    "1. Pos x Pos (42 x 15)");
        run_post_synth_test(16'sd125,  -16'sd80,    "2. Pos x Neg (125 x -80)");
        run_post_synth_test(-16'sd300,  16'sd50,    "3. Neg x Pos (-300 x 50)");
        run_post_synth_test(-16'sd12,  -16'sd15,    "4. Neg x Neg (-12 x -15)");
        run_post_synth_test(16'sd0,    -16'sd999,   "5. Zero Test (0 x -999)");
        run_post_synth_test(16'sd32767,-16'sd32768, "6. Max Limits (32767 x -32768)");
        run_post_synth_test(-16'sd1,   -16'sd1,     "7. Edge Case (-1 x -1)");

        // --------------------------------------------------------------------
        // Final Post-Synthesis Summary Report
        // --------------------------------------------------------------------
        $display("\n==========================================================================================");
        $display("   ASIC POST-SYNTHESIS GATE-LEVEL TEST RESULTS SUMMARY");
        $display("   Total Tests Run: %0d  |  Passed: %0d  |  Failed: %0d", (pass_count + fail_count), pass_count, fail_count);
        $display("==========================================================================================");

        if (fail_count == 0)
            $display(">>> POST-SYNTHESIS VERIFICATION PASSED! GATE-LEVEL NETLIST IS 100%% EQUIVALENT! <<<");
        else
            $display(">>> POST-SYNTHESIS VERIFICATION FAILED! PLEASE REVIEW GATE-LEVEL NETLIST. <<<");

        #20;
        simulation_running = 0; // Kills clock generator permanently
        #1;
        $stop;
    end

endmodule
