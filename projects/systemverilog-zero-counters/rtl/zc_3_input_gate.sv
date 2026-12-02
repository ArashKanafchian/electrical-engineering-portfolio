`timescale 1ns/1ps

module zc_3_input_gate (
    input a, b, c,
    output y1, y0
);

    // --- y1 path ---
    wire na, nb, nc, w1, w2, w3;
    nand #(4, 5) U1 (w1, b, c);
    nor #(2, 2) U2 (na, a, a);
    nand #(5, 6) U3 (w2, w1, na);
    nor #(2, 2) U4a (nb, b, b);
    nor #(2, 2) U4b (nc, c, c);
    nand #(4, 8) U4c (w3, nb, nc);
    nand #(4, 7) U5 (y1, w2, w3);

    // --- y0 path using n[4:0] ---
    wire [4:0] n;
    wire n0_inv, n1_inv, or_ab, or_ab_inv;
    // Logic for (a & b & c)
    nand #(3, 3) N0 (n[0], a, b);
    nand #(2, 2) N0_INV (n0_inv, n[0], n[0]);
    nand #(3, 3) N1 (n[1], n0_inv, c);
    nand #(2, 2) N1_INV (n1_inv, n[1], n[1]);
    // n[2] = ~((a & b & c) | y1)
    nor #(5, 4) N2 (n[2], n1_inv, y1);
    // n[3] = ~(a | b | c)
    nor #(3, 3) OR_AB (or_ab, a, b);
    nor #(2, 2) OR_AB_INV (or_ab_inv, or_ab, or_ab);
    nor #(3, 3) N3 (n[3], or_ab_inv, c);
    // n[4] and final y0
    nor #(4, 3) N4 (n[4], n[2], n[3]);
    nand #(4, 2) N5 (y0, n[4], n[4]);
endmodule
