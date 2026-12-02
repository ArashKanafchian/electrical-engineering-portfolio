`timescale 1ns/1ps

// ============================================================================
// File: simulation/tb_datapath.sv
// Description: Standalone Testbench for Datapath Module (8-Cycle Verification).
//              Manually feeds control signals (Select_B_sig, Cin, sh_en, ld_PA)
//              based on your controller logic over EXACTLY 8 clock cycles to
//              verify complete Radix-4 Booth multiplication in isolation.
// ============================================================================

module tb_datapath;

    // Testbench Signals
    logic        clk;
    logic        rst;
    logic        ld_B;
    logic        ld_PA;
    logic        sh_en;
    logic        Cin;
    logic [4:0]  Select_B_sig;
    logic [15:0] ABus;
    logic [15:0] BBus;
    logic [2:0]  sliding_window;
    logic [31:0] outBus;

    // Instantiate Datapath Unit Under Test (UUT)
    datapath UUT (
        .clk(clk),
        .rst(rst),
        .ld_B(ld_B),
        .ld_PA(ld_PA),
        .sh_en(sh_en),
        .Cin(Cin),
        .Select_B_sig(Select_B_sig),
        .ABus(ABus),
        .BBus(BBus),
        .sliding_window(sliding_window),
        .outBus(outBus)
    );

    // Clock Generator (10ns period -> 100MHz)
    always #5 clk = ~clk;

    // ------------------------------------------------------------------------
    // Task: Executes a Complete 8-Cycle Multiplication Manually
    // ------------------------------------------------------------------------
    task run_8cycle_manual_multiplication(
        input signed [15:0] operand_A,
        input signed [15:0] operand_B
    );
        logic A2, A1, A0;
        logic signed [31:0] expected_product;
        int cycle_count;

        expected_product = operand_A * operand_B;

        $display("\n==========================================================");
        $display("   STARTING 8-CYCLE MANUAL MULTIPLICATION: %d x %d", operand_A, operand_B);
        $display("==========================================================");

        // Cycle 0: Load Operands into Datapath
        @(negedge clk);
        ABus  = operand_A;
        BBus  = operand_B;
        ld_B  = 1;
        ld_PA = 1;
        sh_en = 0; // Load mode: {P=0, A=ABus, A_-1=0}

        @(posedge clk); // Clock Edge: Latch Operands into Flip-Flops
        #1;
        ld_B  = 0;
        ld_PA = 0;
        $display("[Time %0t ns] Operands Latched. Initial Window = 3'b%b", $time, sliding_window);

        // --------------------------------------------------------------------
        // Execute EXACTLY 8 Clock Cycles of Add & Shift (>>> 2)
        // --------------------------------------------------------------------
        for (cycle_count = 1; cycle_count <= 8; cycle_count++) begin
            // 1. Decode current 3-bit sliding window (Controller Equations)
            A2 = sliding_window[2];
            A1 = sliding_window[1];
            A0 = sliding_window[0];

            Select_B_sig    = 5'b00000;
            Select_B_sig[4] = A2 & ~A1 & ~A0;                            // -2B
            Select_B_sig[3] = ~A2 & A1 & A0;                             // +2B
            Select_B_sig[2] = A2 & (A1 ^ A0);                            // -B
            Select_B_sig[1] = ~A2 & (A1 ^ A0);                           // +B
            Select_B_sig[0] = (~A2 & ~A1 & ~A0) | (A2 & A1 & A0);   // nothing (0)

            Cin = A2 & ~(A1 & A0);

            // Enable Add & Shift mode for Datapath
            sh_en = 1;
            ld_PA = 1;

            @(posedge clk); // Clock Edge: Execute 1 Step of Add & >>> 2 Shift
            #1;
            $display("[Time %0t ns] Cycle %0d/8 | Window=3'b%b | Select_B_sig=5'b%b | Cin=%b | outBus=%d",
                     $time, cycle_count, sliding_window, Select_B_sig, Cin, $signed(outBus));
        end

        // --------------------------------------------------------------------
        // End of 8 Clock Cycles: Complete Result Verification
        // --------------------------------------------------------------------
        ld_PA = 0;
        sh_en = 0;

        $display("----------------------------------------------------------");
        $display("[Time %0t ns] 8-CYCLE MULTIPLICATION COMPLETE!", $time);
        $display("   Operand A        = %d", operand_A);
        $display("   Operand B        = %d", operand_B);
        $display("   Expected Product = %d", expected_product);
        $display("   Actual outBus    = %d", $signed(outBus));
        if ($signed(outBus) === expected_product)
            $display("   STATUS: ===> [PASS] RESULT MATCHES PERFECTLY! <===");
        else
            $error("   STATUS: ===> [FAIL] RESULT MISMATCH! <===");
        $display("==========================================================\n");
    endtask

    // Main Test Sequence
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_datapath);

        // 1. Reset Phase
        clk          = 0;
        rst          = 1;
        ld_B         = 0;
        ld_PA        = 0;
        sh_en        = 0;
        Cin          = 0;
        Select_B_sig = 5'b00001;
        ABus         = 16'h0000;
        BBus         = 16'h0000;

        #15;
        rst = 0;
        $display("[Time %0t ns] Reset released.", $time);

        // Test 1: +7 x -6 = -42 (8 Clock Cycles)
        run_8cycle_manual_multiplication(16'sd7, -16'sd6);

        // Test 2: +150 x +200 = 30000 (8 Clock Cycles)
        run_8cycle_manual_multiplication(16'sd150, 16'sd200);

        #20;
        $finish;
    end

endmodule
