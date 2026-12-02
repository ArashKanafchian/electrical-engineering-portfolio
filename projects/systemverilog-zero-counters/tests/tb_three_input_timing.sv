`timescale 1ns/1ps

module tb_three_input_timing;
    logic [2:0] inputs;
    wire [1:0] result [3];
    time last_event [3];
    time longest [3];

    zc_3_input_transistor transistor_model (
        .a(inputs[0]), .b(inputs[1]), .c(inputs[2]), .y1(result[0][1]), .y0(result[0][0])
    );
    zc_3_input_gate gate_model (
        .a(inputs[0]), .b(inputs[1]), .c(inputs[2]), .y1(result[1][1]), .y0(result[1][0])
    );
    zc_3_input_expr expression_model (
        .a(inputs[0]), .b(inputs[1]), .c(inputs[2]), .y1(result[2][1]), .y0(result[2][0])
    );

    for (genvar model = 0; model < 3; model = model + 1) begin : monitor
        always @(result[model]) last_event[model] = $time;
    end

    initial begin
        time launch;
        time elapsed;
        logic [1:0] expected;
        $dumpfile("build/timing.vcd");
        $dumpvars(0, tb_three_input_timing);
        for (integer model = 0; model < 3; model = model + 1)
            longest[model] = 0;

        for (integer word = 0; word < 8; word = word + 1) begin
            for (integer bit_index = 0; bit_index < 3; bit_index = bit_index + 1) begin
                inputs = word[2:0];
                #100;
                launch = $time;
                inputs[bit_index] = ~inputs[bit_index];
                expected = 2'd3 - 2'($countones(inputs));
                #100;
                for (integer model = 0; model < 3; model = model + 1) begin
                    if (result[model] !== expected)
                        $fatal(1, "model %0d, input %b, expected %0d, got %0d",
                               model, inputs, expected, result[model]);
                    if (last_event[model] < launch)
                        $fatal(1, "model %0d did not respond to input %b", model, inputs);
                    elapsed = last_event[model] - launch;
                    if (elapsed > longest[model]) longest[model] = elapsed;
                end
            end
        end
        $display("Longest settling time over 24 single-bit transitions (ns)");
        $display("Transistor: %0d  Gate: %0d  Expression: %0d", longest[0], longest[1], longest[2]);
        $finish;
    end
endmodule
