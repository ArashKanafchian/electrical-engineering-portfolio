`timescale 1ns/1ps

module tb_booth;
    logic clk = 1'b0;
    logic rst = 1'b0;
    logic start = 1'b0;
    logic [15:0] ABus = '0;
    logic [15:0] BBus = '0;
    wire ready;
    wire [31:0] outBus;
    integer tested = 0;
    integer seed = 2026;

    top_module dut (.*);
    always #5 clk = ~clk;

    task automatic check_product(input logic signed [15:0] a, b);
        logic signed [31:0] expected;
        expected = a * b;

        @(negedge clk);
        if (ready !== 1'b1) $fatal(1, "Multiplier did not start idle");
        ABus = a;
        BBus = b;
        start = 1'b1;

        @(posedge clk);
        #1;
        if (ready !== 1'b0) $fatal(1, "Multiplier did not accept start");
        @(negedge clk);
        start = 1'b0;
        @(posedge clk); // Capture operands when start is released.
        #1;
        if (ready !== 1'b0) $fatal(1, "Multiplier did not capture inputs");
        repeat (7) begin
            @(posedge clk);
            #1;
            if (ready !== 1'b0) $fatal(1, "Multiplier finished early");
        end
        @(posedge clk);
        #1;
        if (ready !== 1'b1) $fatal(1, "Multiplier did not finish in eight iterations");
        if (outBus !== expected)
            $fatal(1, "%0d * %0d: expected %0d, got %0d", a, b, expected, $signed(outBus));
        tested = tested + 1;
    endtask

    initial begin
        #1;
        rst = 1'b1;
        @(negedge clk);
        rst = 1'b0;

        check_product(16'sd42, 16'sd15);
        check_product(16'sd125, -16'sd80);
        check_product(-16'sd300, 16'sd50);
        check_product(-16'sd12, -16'sd15);
        check_product(16'sd0, -16'sd999);
        check_product(16'sd32767, 16'sh8000);
        check_product(-16'sd1, -16'sd1);
        check_product(16'sd2, 16'sh8000);
        check_product(16'sh8000, 16'sh8000);
        check_product(16'sh8000, 16'sd32767);
        if (!$test$plusargs("quick")) begin
            for (integer bits = 0; bits < 65536; bits = bits + 1)
                check_product(bits[15:0], 16'sh8000);
        end
        repeat (4096) check_product(16'($random(seed)), 16'($random(seed)));

        $display("PASS: %0d signed products and eight-iteration handshakes", tested);
        $finish;
    end
endmodule
