`timescale 1ns/1ps

module tb_alu;
    logic signed [15:0] inM, inN;
    logic inC;
    logic [2:0] opc;
    wire signed [15:0] behavioral_result, structural_result;
    integer seed = 2026;
    integer tested = 0;

    alu_behavioral behavioral (.inM(inM), .inN(inN), .inC(inC), .opc(opc), .outF(behavioral_result));
    alu_structural structural (.inM(inM), .inN(inN), .inC(inC), .opc(opc), .outF(structural_result));

    // Integer division truncates toward zero. Arithmetic right shift rounds down.
    function automatic integer floor_div(input integer numerator, denominator);
        integer truncated;
        truncated = numerator / denominator;
        if (numerator < 0 && numerator % denominator != 0)
            truncated = truncated - 1;
        return truncated;
    endfunction

    task automatic check_case(
        input logic [2:0] op,
        input logic signed [15:0] m, n,
        input logic carry
    );
        logic signed [15:0] exact, approximate;
        integer numerator;
        inM = m;
        inN = n;
        inC = carry;
        opc = op;
        numerator = int'(n);

        case (op)
            3'd0: exact = 16'(int'(m) + numerator + int'(carry));
            3'd1: exact = 16'(int'(m) + numerator / 3);
            3'd2: exact = 16'(int'(m) + 1);
            3'd3: exact = 16'(int'(m) * 3);
            3'd4: exact = m & n;
            3'd5: exact = m | n;
            3'd6: exact = ~m;
            3'd7: exact = m;
            default: $fatal(1, "Invalid opcode in test");
        endcase
        approximate = exact;
        if (op == 3'd1)
            approximate = 16'(int'(m) + floor_div(numerator, 4) + floor_div(numerator, 16)
                             + floor_div(numerator, 64) + floor_div(numerator, 256));

        #10;
        if (behavioral_result !== exact || structural_result !== approximate)
            $fatal(1, "op %0d, M %0d, N %0d, carry %0d: behavioral %0d !=? %0d, structural %0d !=? %0d",
                   op, m, n, carry, behavioral_result, exact, structural_result, approximate);
        tested = tested + 1;
    endtask

    initial begin
        for (integer op = 0; op < 8; op = op + 1) begin
            check_case(op[2:0], 16'sh8000, 16'sh8000, 1'b0);
            check_case(op[2:0], 16'sh7fff, 16'sh7fff, 1'b1);
            check_case(op[2:0], 16'sd0, -16'sd1, 1'b0);
            repeat (256)
                check_case(op[2:0], 16'($random(seed)), 16'($random(seed)), 1'($random(seed)));
        end
        if (!$test$plusargs("quick")) begin
            for (integer bits = 0; bits < 65536; bits = bits + 1)
                check_case(3'd1, 16'sd0, bits[15:0], 1'b0);
        end
        $display("PASS: %0d vectors on both 16-bit ALUs", tested);
        $finish;
    end
endmodule
