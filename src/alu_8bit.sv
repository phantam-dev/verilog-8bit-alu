// 1. Module Full Adder (1 bit)
module full_adder(
    input a,
    input b,
    input cin,
    output sum,
    output cout
);
    assign {cout, sum} = a + b + cin;
endmodule

// 2. Module Adder/Subtractor (8-bit, dùng generate)
module addsub_8bit(
    input [7:0] A,
    input [7:0] B,
    input sub,
    output [7:0] Sum,
    output Cout
);
    wire [7:0] B_inv;
    wire [7:0] carry;

    assign B_inv = B ^ {8{sub}};

    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : fa_gen
            if (i == 0)
                full_adder fa (.a(A[i]), .b(B_inv[i]), .cin(sub), .sum(Sum[i]), .cout(carry[i]));
            else
                full_adder fa (.a(A[i]), .b(B_inv[i]), .cin(carry[i-1]), .sum(Sum[i]), .cout(carry[i]));
        end
    endgenerate

    assign Cout = carry[7];
endmodule

// 3. Module Logic Unit (8-bit)
module logic_unit(
    input [7:0] A,
    input [7:0] B,
    output [7:0] and_out,
    output [7:0] or_out,
    output [7:0] xor_out,
    output [7:0] not_out
);
    assign and_out = A & B;
    assign or_out  = A | B;
    assign xor_out = A ^ B;
    assign not_out = ~A;
endmodule

// 4. Module Shift Unit (8-bit)
module shift_unit(
    input [7:0] A,
    output [7:0] shl_out,
    output [7:0] shr_out
);
    assign shl_out = A << 1;
    assign shr_out = A >> 1;
endmodule

// 5. Module ALU 8-bit (Top-level)
module alu_8bit(
    input [7:0] A,
    input [7:0] B,
    input [2:0] Opcode,
    output reg [7:0] Result,
    output Zero,
    output Cout,
    output Negative,
    output Overflow
);
    wire [7:0] sum_out, and_out, or_out, xor_out, not_out, shl_out, shr_out;
    wire [7:0] B_inv;
    wire sub_cout;
    wire is_addsub;
    wire addsub_overflow;

    addsub_8bit u_addsub(.A(A), .B(B), .sub(Opcode[0]), .Sum(sum_out), .Cout(sub_cout));
    logic_unit  u_logic(.A(A), .B(B), .and_out(and_out), .or_out(or_out), .xor_out(xor_out), .not_out(not_out));
    shift_unit  u_shift(.A(A), .shl_out(shl_out), .shr_out(shr_out));

    assign B_inv = B ^ {8{Opcode[0]}};
    assign is_addsub = (Opcode == 3'b000) || (Opcode == 3'b001);
    assign addsub_overflow = (A[7] == B_inv[7]) && (Result[7] != A[7]);

    always @(*) begin
        case(Opcode)
            3'b000: Result = sum_out;
            3'b001: Result = sum_out;
            3'b010: Result = and_out;
            3'b011: Result = or_out;
            3'b100: Result = xor_out;
            3'b101: Result = not_out;
            3'b110: Result = shl_out;
            3'b111: Result = shr_out;
            default: Result = 8'b0;
        endcase
    end

    assign Zero     = (Result == 8'b0);
    assign Cout     = is_addsub ? sub_cout : 1'b0;
    assign Negative = Result[7];
    assign Overflow = is_addsub ? addsub_overflow : 1'b0;

endmodule
