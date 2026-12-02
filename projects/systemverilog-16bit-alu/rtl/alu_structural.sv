`timescale 1ns/1ps

module alu_structural (
    input signed [15:0] inM,
    input signed [15:0] inN,
    input inC,
    input [2:0] opc,
    output reg signed [15:0] outF
);
    wire signed [15:0] div3_term1 = inN >>> 2;
    wire signed [15:0] div3_term2 = inN >>> 4;
    wire signed [15:0] div3_term3 = inN >>> 6;
    wire signed [15:0] div3_term4 = inN >>> 8;
    wire signed [15:0] div3_sum12;
    wire signed [15:0] div3_sum34;
    wire signed [15:0] inN_div3;
    adder16 div_add12 (
        .A(div3_term1),
        .B(div3_term2),
        .Cin(1'b0),
        .Sum(div3_sum12)
    );
    adder16 div_add34 (
        .A(div3_term3),
        .B(div3_term4),
        .Cin(1'b0),
        .Sum(div3_sum34)
    );
    adder16 div_add_final (
        .A(div3_sum12),
        .B(div3_sum34),
        .Cin(1'b0),
        .Sum(inN_div3)
    );
    wire signed [15:0] inM_shift1 = inM << 1;
    wire select_A = (~opc[2] & opc[1] & opc[0]);
    wire signed [15:0] adder_A;
    wire signed [15:0] muxB1_out;
    wire signed [15:0] adder_B;
    wire muxC1_out;
    wire adder_Cin;
    mux2to1_16 muxA_inst (
        .in0(inM),
        .in1(inM_shift1),
        .sel(select_A),
        .out(adder_A)
    );
    mux4to1_16 muxB1_inst (
        .in0(inN),
        .in1(inN_div3),
        .in2(16'sd0),
        .in3(inM),
        .sel(opc[1:0]),
        .out(muxB1_out)
    );
    mux2to1_16 muxB2_inst (
        .in0(muxB1_out),
        .in1(16'sd0),
        .sel(opc[2]),
        .out(adder_B)
    );
    mux4to1_1 muxC1_inst (
        .in0(inC),
        .in1(1'b0),
        .in2(1'b1),
        .in3(1'b0),
        .sel(opc[1:0]),
        .out(muxC1_out)
    );
    mux2to1_1 muxC2_inst (
        .in0(muxC1_out),
        .in1(1'b0),
        .sel(opc[2]),
        .out(adder_Cin)
    );
    wire signed [15:0] adder_sum;
    adder16 main_adder (
        .A(adder_A),
        .B(adder_B),
        .Cin(adder_Cin),
        .Sum(adder_sum)
    );
    wire signed [15:0] logical_and = inM & inN;
    wire signed [15:0] logical_or = inM | inN;
    wire signed [15:0] logical_not = ~inM;
    wire signed [15:0] muxLogical_out;
    wire signed [15:0] outF_wire;
    mux4to1_16 muxLogical_inst (
        .in0(logical_and),
        .in1(logical_or),
        .in2(logical_not),
        .in3(inM),
        .sel(opc[1:0]),
        .out(muxLogical_out)
    );
    mux2to1_16 muxFinal_inst (
        .in0(adder_sum),
        .in1(muxLogical_out),
        .sel(opc[2]),
        .out(outF_wire)
    );
    always @(*) begin
        outF = outF_wire;
    end
endmodule

module adder16 (
    input signed [15:0] A,
    input signed [15:0] B,
    input Cin,
    output signed [15:0] Sum
);
    assign Sum = A + B + (Cin ? 16'sd1 : 16'sd0);
endmodule

module mux2to1_16 (
    input signed [15:0] in0,
    input signed [15:0] in1,
    input sel,
    output signed [15:0] out
);
    assign out = sel ? in1 : in0;
endmodule

module mux4to1_16 (
    input signed [15:0] in0,
    input signed [15:0] in1,
    input signed [15:0] in2,
    input signed [15:0] in3,
    input [1:0] sel,
    output signed [15:0] out
);
    reg signed [15:0] out_reg;
    always @(*) begin
        case (sel)
            2'b00: out_reg = in0;
            2'b01: out_reg = in1;
            2'b10: out_reg = in2;
            2'b11: out_reg = in3;
            default: out_reg = 16'sd0;
        endcase
    end
    assign out = out_reg;
endmodule

module mux2to1_1 (
    input in0,
    input in1,
    input sel,
    output out
);
    assign out = sel ? in1 : in0;
endmodule

module mux4to1_1 (
    input in0,
    input in1,
    input in2,
    input in3,
    input [1:0] sel,
    output out
);
    reg out_reg;
    always @(*) begin
        case (sel)
            2'b00: out_reg = in0;
            2'b01: out_reg = in1;
            2'b10: out_reg = in2;
            2'b11: out_reg = in3;
            default: out_reg = 1'b0;
        endcase
    end
    assign out = out_reg;
endmodule
