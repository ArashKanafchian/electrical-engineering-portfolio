`timescale 1ns/1ps

module alu_behavioral (
    input signed [15:0] inM,
    input signed [15:0] inN,
    input inC,
    input [2:0] opc,
    output reg signed [15:0] outF
);
    always @(*) begin
        case (opc)
            3'b000: outF = inM + inN + (inC ? 16'sd1 : 16'sd0);
            3'b001: outF = inM + (inN / 16'sd3);
            3'b010: outF = inM + 16'sd1;
            3'b011: outF = inM * 16'sd3;
            3'b100: outF = inM & inN;
            3'b101: outF = inM | inN;
            3'b110: outF = ~inM;
            3'b111: outF = inM;
            default: outF = 16'sd0;
        endcase
    end
endmodule
