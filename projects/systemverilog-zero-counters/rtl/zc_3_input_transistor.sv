`timescale 1ns/1ps

module zc_y1 (
    input logic a,
    input logic b,
    input logic c,
    output wire y1
);
    wire [3:0] i;
    supply1 vdd;
    supply0 gnd;

    // First block
    pmos #(5, 6, 7) y1_pun_1 (i[1], vdd, a);
    pmos #(5, 6, 7) y1_pun_2 (i[0], vdd, b);
    pmos #(5, 6, 7) y1_pun_3 (i[1], i[0], c);

    // Second block (in series with the first)
    pmos #(5, 6, 7) y1_pun_4 (y1, i[1], b);
    pmos #(5, 6, 7) y1_pun_5 (y1, i[1], c);

    // Right block
    nmos #(3, 4, 5) y1_pdn_1 (i[2], gnd, a);
    nmos #(3, 4, 5) y1_pdn_2 (y1, i[2], b);
    nmos #(3, 4, 5) y1_pdn_3 (y1, i[2], c);

    // Left block (parallel to the right one)
    nmos #(3, 4, 5) y1_pdn_4 (i[3], gnd, b);
    nmos #(3, 4, 5) y1_pdn_5 (y1, i[3], c);
endmodule

module zc_y0 (
    input logic a,
    input logic b,
    input logic c,
    input logic y1,
    output wire y0
);
    supply1 vdd;
    supply0 gnd;
    wire [6:0] j;

    // PUN (pull_up_network)

    // Right pull-up path
    pmos #(5, 6, 7) y0_pun_1 (j[3], vdd, a);
    pmos #(5, 6, 7) y0_pun_2 (j[3], vdd, b);
    pmos #(5, 6, 7) y0_pun_3 (j[3], vdd, c);

    // Right path bottom device
    pmos #(5, 6, 7) y0_pun_4 (y0, j[3], y1);

    // Left pull-up path
    pmos #(5, 6, 7) y0_pun_5 (j[5], vdd, c);
    pmos #(5, 6, 7) y0_pun_6 (j[6], j[5], a);
    pmos #(5, 6, 7) y0_pun_7 (y0, j[6], b);

    // PDN (pull_down_network)

    // Bottom part (closer to gnd)
    nmos #(3, 4, 5) y0_pdn_1 (j[0], gnd, c);
    nmos #(3, 4, 5) y0_pdn_2 (j[0], gnd, b);
    nmos #(3, 4, 5) y0_pdn_3 (j[0], gnd, a);

    // Top part (closer to y0)

    // Left path
    nmos #(3, 4, 5) y0_pdn_4 (y0, j[0], y1);

    // Right path
    nmos #(3, 4, 5) y0_pdn_5 (j[1], j[0], b);
    nmos #(3, 4, 5) y0_pdn_6 (j[2], j[1], c);
    nmos #(3, 4, 5) y0_pdn_7 (y0, j[2], a);
endmodule

module zc_3_input_transistor (
    input a, b, c,
    output y1, y0
);

    // Most significant output
    zc_y1 T_Y1_BLOCK (
        .a(a), .b(b), .c(c),
        .y1(y1)
    );

    // Least significant output
    zc_y0 T_Y0_BLOCK (
        .a(a), .b(b), .c(c), .y1(y1),
        .y0(y0)
    );
endmodule
