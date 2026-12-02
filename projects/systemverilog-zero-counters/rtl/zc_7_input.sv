`timescale 1ns/1ps

module zc_7_input_structural (
    input logic a, b, c, d, e, f, g,
    output wire [2:0] y
);
    wire [1:0] ib; // 3-input group 1
    wire [1:0] jb; // 3-input group 2
    wire kb; // 1-input group
    wire [1:0] lb; // Output of first addition stage

    // Inverted wires for addition stages
    wire not_ib0, not_jb0, not_kb;
    wire not_ib1, not_jb1, not_lb1;

    // Stage 1: 3-3-1 grouping
    zc_3_input_transistor zc_abc (.a(a), .b(b), .c(c), .y1(ib[1]), .y0(ib[0]));
    zc_3_input_transistor zc_def (.a(d), .b(e), .c(f), .y1(jb[1]), .y0(jb[0]));
    not (kb, g);

    // Stage 2: Inverters for the adders
    not (not_ib0, ib[0]);
    not (not_jb0, jb[0]);
    not (not_kb, kb);

    not (not_ib1, ib[1]);
    not (not_jb1, jb[1]);
    not (not_lb1, lb[1]);

    // Stage 2: Adders (using zc_3_input_transistor with inverted inputs)
    // LSB Adder: ib[0] + jb[0] + kb
    zc_3_input_transistor adder_lsb (.a(not_ib0), .b(not_jb0), .c(not_kb),
    .y1(lb[1]), .y0(lb[0]));

    // MSB Adder: ib[1] + jb[1] + lb[1] (carry from LSB adder)
    zc_3_input_transistor adder_msb (.a(not_ib1), .b(not_jb1), .c(not_lb1),
    .y1(y[2]), .y0(y[1]));

    // Final y[0] assignment from LSB adder
    assign y[0] = lb[0];
endmodule

module zc_7_input_assign (
    input logic [6:0] in,
    output logic [2:0] out
);
    wire [1:0] ib; // 3-input group 1
    wire [1:0] jb; // 3-input group 2
    wire kb; // 1-input group
    wire [1:0] lb; // Output of first addition stage

    // Inverted wires for addition stages
    wire not_ib0, not_jb0, not_kb;
    wire not_ib1, not_jb1, not_lb1;

    // Stage 1: Count zeros in two groups of 3
    zc_3_input_expr zc1 (.a(in[0]), .b(in[1]), .c(in[2]), .y1(ib[1]), .y0(ib[0]));
    zc_3_input_expr zc2 (.a(in[3]), .b(in[4]), .c(in[5]), .y1(jb[1]), .y0(jb[0]));
    assign #(7, 5) kb = ~in[6];

    // Inverters to prepare inputs for adder logic
    assign #(7, 5) not_ib0 = ~ib[0];
    assign #(7, 5) not_jb0 = ~jb[0];
    assign #(7, 5) not_kb = ~kb;

    assign #(7, 5) not_ib1 = ~ib[1];
    assign #(7, 5) not_jb1 = ~jb[1];
    assign #(7, 5) not_lb1 = ~lb[1];

    // Stage 2: Add LSBs and the 7th input.
    // We use zc_3_input_expr as a full adder by inverting its inputs.
    // Output y1 is the carry, y0 is the sum bit.
    zc_3_input_expr zc_adder_lsb (
        .a(not_ib0),
        .b(not_jb0),
        .c(not_kb),
        .y1(lb[1]),
        .y0(lb[0])
    );

    // Stage 3: Add MSBs and the carry from the previous stage.
    zc_3_input_expr zc_adder_msb (
        .a(not_ib1),
        .b(not_jb1),
        .c(not_lb1),
        .y1(out[2]),
        .y0(out[1])
    );

    // Final out[0] assignment from LSB adder
    assign out[0] = lb[0];
endmodule
