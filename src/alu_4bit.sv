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

// 2. Module Adder/Subtractor (4 bit)
module addsub_4bit(
    input [3:0] A,
    input [3:0] B,
    input sub,
    output [3:0] Sum,
    output Cout
);
    wire [3:0] B_inv;
    wire c1, c2, c3;

    assign B_inv = B ^ {4{sub}};

    full_adder fa0 (.a(A[0]), .b(B_inv[0]), .cin(sub), .sum(Sum[0]), .cout(c1));
    full_adder fa1 (.a(A[1]), .b(B_inv[1]), .cin(c1),  .sum(Sum[1]), .cout(c2));
    full_adder fa2 (.a(A[2]), .b(B_inv[2]), .cin(c2),  .sum(Sum[2]), .cout(c3));
    full_adder fa3 (.a(A[3]), .b(B_inv[3]), .cin(c3),  .sum(Sum[3]), .cout(Cout));
endmodule

// 3. Module Logic Unit (4 bit)
module logic_unit(
    input [3:0] A,
    input [3:0] B,
    output [3:0] and_out,
    output [3:0] or_out,
    output [3:0] xor_out,
    output [3:0] not_out
);
    assign and_out = A & B;
    assign or_out  = A | B;
    assign xor_out = A ^ B;
    assign not_out = ~A;
endmodule

// 4. Module ALU 4-bit (Top-level)
module alu_4bit(
    input [3:0] A,
    input [3:0] B,
    input [2:0] Opcode,
    output reg [3:0] Result,
    output Zero,
    output Cout
);
    wire [3:0] sum_out, and_out, or_out, xor_out, not_out;
    wire sub_cout;

    addsub_4bit u_addsub(.A(A), .B(B), .sub(Opcode[0]), .Sum(sum_out), .Cout(sub_cout));
    logic_unit  u_logic(.A(A), .B(B), .and_out(and_out), .or_out(or_out), .xor_out(xor_out), .not_out(not_out));

    always @(*) begin
        case(Opcode)
            3'b000: Result = sum_out;
            3'b001: Result = sum_out;
            3'b010: Result = and_out;
            3'b011: Result = or_out;
            3'b100: Result = xor_out;
            3'b101: Result = not_out;
            default: Result = 4'b0000;
        endcase
    end

    assign Zero = (Result == 4'b0000);
    assign Cout = sub_cout;

endmodule
