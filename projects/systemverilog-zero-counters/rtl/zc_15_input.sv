`timescale 1ns/1ps

module zc_15_input_structural (
    input logic a, b, c, d, e, f, g, h, i, j, k, l, m, n, o,
    output wire [3:0] y
);
    wire [2:0] c1_y; // 7-input group 1
    wire [2:0] c2_y; // 7-input group 2
    wire carry0, carry1; // Carries between adder stages

    // Inverted wires for addition stages
    wire n_c1_y0, n_c2_y0;
    wire n_c1_y1, n_c2_y1, n_carry0;
    wire n_c1_y2, n_c2_y2, n_carry1;

    // Stage 1: Two 7-input groups
    zc_7_input_structural zc_group1 (
        .a(a), .b(b), .c(c), .d(d), .e(e), .f(f), .g(g),
        .y(c1_y)
    );
    zc_7_input_structural zc_group2 (
        .a(h), .b(i), .c(j), .d(k), .e(l), .f(m), .g(n),
        .y(c2_y)
    );

    // Stage 2: Inverters for the adders
    not (n_c1_y0, c1_y[0]);
    not (n_c2_y0, c2_y[0]);
    // The 15th input 'o' needs to be inverted to count zero.
    // However, the ZC adder expects inverted inputs.
    // So ~ (~o) = o. We can just use 'o' directly!

    not (n_c1_y1, c1_y[1]);
    not (n_c2_y1, c2_y[1]);
    not (n_carry0, carry0);

    not (n_c1_y2, c1_y[2]);
    not (n_c2_y2, c2_y[2]);
    not (n_carry1, carry1);

    // Stage 3: Adders (using zc_3_input_transistor with inverted inputs)
    // LSB Adder (Bit 0): c1_y[0] + c2_y[0] + ~o
    zc_3_input_transistor adder_bit0 (
        .a(n_c1_y0), .b(n_c2_y0), .c(o),
        .y1(carry0), .y0(y[0])
    );

    // Middle Adder (Bit 1): c1_y[1] + c2_y[1] + carry0
    zc_3_input_transistor adder_bit1 (
        .a(n_c1_y1), .b(n_c2_y1), .c(n_carry0),
        .y1(carry1), .y0(y[1])
    );

    // MSB Adder (Bit 2): c1_y[2] + c2_y[2] + carry1
    zc_3_input_transistor adder_bit2 (
        .a(n_c1_y2), .b(n_c2_y2), .c(n_carry1),
        .y1(y[3]), .y0(y[2])
    );
endmodule
