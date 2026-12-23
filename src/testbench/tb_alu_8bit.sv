module tb_alu_8bit;
    reg [7:0] A, B;
    reg [2:0] Opcode;
    wire [7:0] Result;
    wire Zero, Cout, Negative, Overflow;

    alu_8bit dut (
        .A(A), .B(B), .Opcode(Opcode),
        .Result(Result), .Zero(Zero), .Cout(Cout),
        .Negative(Negative), .Overflow(Overflow)
    );

    initial begin
        $monitor("A=%d B=%d Opcode=%b | Result=%d | Zero=%b Cout=%b Negative=%b Overflow=%b",
                  A, B, Opcode, Result, Zero, Cout, Negative, Overflow);

        // Case thường: cộng, trừ, AND, OR, XOR, NOT
        A=100; B=50;
        Opcode=3'b000; #10;   // A+B
        Opcode=3'b001; #10;   // A-B
        Opcode=3'b010; #10;   // AND
        Opcode=3'b011; #10;   // OR
        Opcode=3'b100; #10;   // XOR
        Opcode=3'b101; #10;   // NOT A

        // Shift
        A=5; B=0;
        Opcode=3'b110; #10;   // Shift Left: 5<<1=10
        Opcode=3'b111; #10;   // Shift Right: 5>>1=2

        // Zero flag: A - A = 0
        A=100; B=100;
        Opcode=3'b001; #10;

        // Tràn unsigned (Carry): 255 + 1
        A=255; B=1;
        Opcode=3'b000; #10;   // Cout phải =1, Overflow phải =0 (-1+1=0, đúng dấu)

        // Tràn signed (Overflow): 127 + 1
        A=127; B=1;
        Opcode=3'b000; #10;   // Overflow phải =1, Cout phải =0

        // Borrow khi trừ
        A=10; B=20;
        Opcode=3'b001; #10;

        $finish;
    end
endmodule
