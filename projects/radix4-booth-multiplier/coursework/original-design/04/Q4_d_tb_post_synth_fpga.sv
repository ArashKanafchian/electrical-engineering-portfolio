`timescale 1ns/1ps

module mult_post_synth_tb;

    logic        clk;
    logic        rst_n;
    logic        start;
    logic [15:0] ABus;
    logic [15:0] BBus;
    logic        ready;
    logic [31:0] outBus;

    sequential_radix4_booth_multiplier UUT (
        .clk(clk), .rst_n(rst_n), .start(start), .ABus(ABus), .BBus(BBus), .ready(ready), .outBus(outBus)
    );

    initial begin
        $sdf_annotate("sequential_radix4_booth_multiplier.sdo", UUT);
    end

    always #5 clk = ~clk;

    task test_vector(input logic signed [15:0] val_A, input logic signed [15:0] val_B);
        begin
            ABus = val_A;
            BBus = val_B;
            $display("RUNNING POST-SYNTHESIS TIMING TEST: %d x %d", val_A, val_B);

            @(posedge clk);
            start = 1'b1;
            #(20);
            @(posedge clk);
            start = 1'b0;

            @(posedge clk);
            while (!ready) begin
                @(posedge clk);
            end

            $display("COMPLETED: Product = %d (Expected: %d)", $signed(outBus), val_A * val_B);
            if ($signed(outBus) == (val_A * val_B))
                $display(">>> TIMING STATUS: PASSED <<<");
            else
                $display(">>> TIMING STATUS: FAILED <<<");
        end
    endtask

    initial begin
        clk   = 1'b0;
        rst_n = 1'b0;
        start = 1'b0;
        ABus  = 16'h0;
        BBus  = 16'h0;

        #20 rst_n = 1'b1;
        #20;

        test_vector(16'd7, 16'd6);
        test_vector(-16'd15, 16'd4);

        #50;
        $finish;
    end

endmodule
