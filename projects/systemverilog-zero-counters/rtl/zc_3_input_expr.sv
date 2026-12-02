`timescale 1ns/1ps

module zc_3_input_expr (
    input a, b, c,
    output y1, y0
);

    // y1 derived from: ~(i1 & i2)
    assign #(15, 21) y1 = ~(~(~(b & c) & ~a) & ~(~b & ~c));
    // y0 derived from combining n[2] and n[3]
    assign #(26, 22) y0 = ~((a & b & c) | y1) | ~(a | b | c);
endmodule
