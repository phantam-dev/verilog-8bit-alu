module tb_alu_4bit;
    reg [3:0] A, B;
    reg [2:0] Opcode;
    wire [3:0] Result;
    wire Zero, Cout;

    alu_4bit dut (A, B, Opcode, Result, Zero, Cout);

    initial begin
        $monitor("A=%b B=%b Opcode=%b | Result=%b (Zero=%b, Cout=%b)", A, B, Opcode, Result, Zero, Cout);

        // Case thường
        A=5; B=3;
        Opcode=3'b000; #10;   // A+B
        Opcode=3'b001; #10;   // A-B

        //Zero flag: A - A = 0
        A=5; B=5;
        Opcode=3'b001; #10;   // 5-5=0 -> Zero phải =1

        //Zero flag cho AND: không có bit chung
        A=4'b1010; B=4'b0101;
        Opcode=3'b010; #10;   // AND -> 0000 -> Zero phải =1

        //Tràn (overflow) khi cộng
        A=4'b1111; B=4'b0001;   // 15 + 1
        Opcode=3'b000; #10;     // Result=0000, Cout phải =1 (tràn)

        //Trừ số nhỏ hơn số bị trừ (mượn/borrow)
        A=4'b0010; B=4'b0101;   // 2 - 5
        Opcode=3'b001; #10;     // Cout=0 nghĩa là có borrow (kết quả âm dạng bù 2)

        $finish;
    end
endmodule
