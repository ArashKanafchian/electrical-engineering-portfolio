`timescale 1ns/1ps

module tb_zero_counters;
    logic [2:0] inputs3;
    logic [6:0] inputs7;
    logic [14:0] inputs15;
    wire [1:0] transistor3, gate3, expression3;
    wire [2:0] transistor7, expression7;
    wire [3:0] transistor15;

    zc_3_input_transistor zc3_transistor (
        .a(inputs3[0]), .b(inputs3[1]), .c(inputs3[2]), .y1(transistor3[1]), .y0(transistor3[0])
    );
    zc_3_input_gate zc3_gate (
        .a(inputs3[0]), .b(inputs3[1]), .c(inputs3[2]), .y1(gate3[1]), .y0(gate3[0])
    );
    zc_3_input_expr zc3_expr (
        .a(inputs3[0]), .b(inputs3[1]), .c(inputs3[2]), .y1(expression3[1]), .y0(expression3[0])
    );
    zc_7_input_structural zc7_transistor (
        .a(inputs7[0]), .b(inputs7[1]), .c(inputs7[2]), .d(inputs7[3]),
        .e(inputs7[4]), .f(inputs7[5]), .g(inputs7[6]), .y(transistor7)
    );
    zc_7_input_assign zc7_expr (.in(inputs7), .out(expression7));
    zc_15_input_structural zc15_transistor (
        .a(inputs15[0]), .b(inputs15[1]), .c(inputs15[2]), .d(inputs15[3]),
        .e(inputs15[4]), .f(inputs15[5]), .g(inputs15[6]), .h(inputs15[7]),
        .i(inputs15[8]), .j(inputs15[9]), .k(inputs15[10]), .l(inputs15[11]),
        .m(inputs15[12]), .n(inputs15[13]), .o(inputs15[14]), .y(transistor15)
    );

    initial begin
        for (integer word = 0; word < 8; word = word + 1) begin
            inputs3 = word[2:0];
            #500;
            if (transistor3 !== 2'($countones(~inputs3)) || gate3 !== transistor3 || expression3 !== transistor3)
                $fatal(1, "3-input counter for %b: transistor %0d, gate %0d, expression %0d",
                       inputs3, transistor3, gate3, expression3);
        end
        for (integer word = 0; word < 128; word = word + 1) begin
            inputs7 = word[6:0];
            #500;
            if (transistor7 !== 3'($countones(~inputs7)) || expression7 !== transistor7)
                $fatal(1, "7-input counter for %b: transistor %0d, expression %0d",
                       inputs7, transistor7, expression7);
        end
        for (integer word = 0; word < 32768; word = word + 1) begin
            inputs15 = word[14:0];
            #500;
            if (transistor15 !== 4'($countones(~inputs15)))
                $fatal(1, "15-input counter for %b: transistor %0d", inputs15, transistor15);
        end
        $display("PASS: all 8, 128, and 32768 input words for the 3-, 7-, and 15-input counters");
        $finish;
    end
endmodule
