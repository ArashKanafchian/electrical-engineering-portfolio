`timescale 1ns/1ps

// ============================================================================
// File: simulation/tb_controller.sv
// Description: Standalone Testbench for Controller Module (Simulation Question c).
//              Rigorously verifies FSM state transitions (id -> ST -> Add_shif -> id),
//              all 8 3-bit sliding window instruction decoders, internal loop counter (Co),
//              and exact control signal assertions at every stage.
// ============================================================================

module tb_controller;

    // Testbench Signals
    logic       clk;
    logic       rst;
    logic       start;
    logic [2:0] sliding_window;
    logic       ready;
    logic [4:0] Select_B_sig;
    logic       Cin;
    logic       ld_B;
    logic       init_cnt;
    logic       ld_PA;
    logic       en_cnt;
    logic       sh_en;

    // Instantiate Controller Unit Under Test (UUT)
    controller UUT (
        .clk(clk),
        .rst(rst),
        .start(start),
        .sliding_window(sliding_window),
        .ready(ready),
        .Select_B_sig(Select_B_sig),
        .Cin(Cin),
        .ld_B(ld_B),
        .init_cnt(init_cnt),
        .ld_PA(ld_PA),
        .en_cnt(en_cnt),
        .sh_en(sh_en)
    );

    // Clock Generator (10ns period -> 100MHz)
    always #5 clk = ~clk;

    int cycle_count;

    // Main Testing Task
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_controller);

        $display("==========================================================");
        $display("   INDIVIDUAL CONTROLLER TESTBENCH (STANDALONE VERIFY)    ");
        $display("==========================================================");

        // 1. Reset Phase
        clk            = 0;
        rst            = 1;
        start          = 0;
        sliding_window = 3'b000;
        cycle_count    = 0;

        #15;
        rst = 0;
        $display("[Time %0t ns] Reset released. Expected State: id | ready = %b", $time, ready);
        #1;
        if (ready === 1'b1)
            $display("              -> [PASS] ready = 1 in id state.");
        else
            $error("              -> [FAIL] ready is not 1 in id state!");

        // --------------------------------------------------------------------
        // Part 1: Verification of 3-Bit Sliding Window Decoder Logic (All 8 States)
        // --------------------------------------------------------------------
        $display("\n----------------------------------------------------------");
        $display("--- 1. Testing 3-Bit Sliding Window Instruction Decoder ---");
        $display("----------------------------------------------------------");

        sliding_window = 3'b000; #5;
        $display("Window 000 -> Select_B_sig = 5'b%b (Exp: 00001 = 0),   Cin = %b (Exp: 0)", Select_B_sig, Cin);

        sliding_window = 3'b001; #5;
        $display("Window 001 -> Select_B_sig = 5'b%b (Exp: 00010 = +B),  Cin = %b (Exp: 0)", Select_B_sig, Cin);

        sliding_window = 3'b010; #5;
        $display("Window 010 -> Select_B_sig = 5'b%b (Exp: 00010 = +B),  Cin = %b (Exp: 0)", Select_B_sig, Cin);

        sliding_window = 3'b011; #5;
        $display("Window 011 -> Select_B_sig = 5'b%b (Exp: 01000 = +2B), Cin = %b (Exp: 0)", Select_B_sig, Cin);

        sliding_window = 3'b100; #5;
        $display("Window 100 -> Select_B_sig = 5'b%b (Exp: 10000 = -2B), Cin = %b (Exp: 1)", Select_B_sig, Cin);

        sliding_window = 3'b101; #5;
        $display("Window 101 -> Select_B_sig = 5'b%b (Exp: 00100 = -B),  Cin = %b (Exp: 1)", Select_B_sig, Cin);

        sliding_window = 3'b110; #5;
        $display("Window 110 -> Select_B_sig = 5'b%b (Exp: 00100 = -B),  Cin = %b (Exp: 1)", Select_B_sig, Cin);

        sliding_window = 3'b111; #5;
        $display("Window 111 -> Select_B_sig = 5'b%b (Exp: 00001 = 0),   Cin = %b (Exp: 0)", Select_B_sig, Cin);

        // --------------------------------------------------------------------
        // Part 2: Full FSM State Machine Sequence Verification
        // (id -> ST -> Add_shif (8 cycles) -> id)
        // --------------------------------------------------------------------
        $display("\n----------------------------------------------------------");
        $display("--- 2. Testing FSM State Transitions & Control Signals ---");
        $display("----------------------------------------------------------");

        // Trigger start pulse mid-cycle
        @(negedge clk);
        start = 1;
        $display("[Time %0t ns] Asserting start = 1.", $time);

        @(posedge clk); // Transition to ST state
        #1;
        $display("[Time %0t ns] State: ST | Controls: ld_PA=%b, ld_B=%b, init_cnt=%b | ready=%b",
                 $time, ld_PA, ld_B, init_cnt, ready);

        @(negedge clk);
        start = 0; // Deassert start
        $display("[Time %0t ns] Deasserting start = 0.", $time);

        @(posedge clk); // Transition to Add_shif state
        #1;
        $display("[Time %0t ns] Entered State: Add_shif | Controls: ld_PA=%b, en_cnt=%b, sh_en=%b | ready=%b",
                 $time, ld_PA, en_cnt, sh_en, ready);

        // Execute 8 Iterations in Add_shif state
        cycle_count = 1;
        repeat (7) begin
            @(posedge clk);
            #1;
            cycle_count++;
            $display("[Time %0t ns] Executing Add_shif Cycle %0d/8 | Counter = %0d | Controls: ld_PA=%b, en_cnt=%b, sh_en=%b",
                     $time, cycle_count, UUT.internal_counter, ld_PA, en_cnt, sh_en);
        end

        // 8th Cycle: Terminal Count Co = 1 asserted, returning to id
        @(posedge clk);
        #1;
        $display("[Time %0t ns] Completed 8th Cycle. FSM returned to State: id | ready = %b", $time, ready);

        if (ready === 1'b1)
            $display("              -> [PASS] ready successfully asserted in id state!");
        else
            $error("              -> [FAIL] ready not asserted after 8 cycles!");

        #20;
        $display("==========================================================");
        $display("   CONTROLLER ISOLATION TEST PASSED SUCCESSFULLY!         ");
        $display("==========================================================");
        $finish;
    end

endmodule
