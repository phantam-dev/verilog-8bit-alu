module tb_alu_8bit;
    reg  [7:0] A, B;
    reg  [2:0] Opcode;
    wire [7:0] Result;
    wire       Zero, Cout, Negative, Overflow;

    integer err_cnt;

    alu_8bit dut (
        .A(A), .B(B), .Opcode(Opcode),
        .Result(Result), .Zero(Zero), .Cout(Cout),
        .Negative(Negative), .Overflow(Overflow)
    );

    // Task tự tính kết quả & cờ kỳ vọng rồi so sánh với DUT
    task check_case;
        input [7:0] in_a;
        input [7:0] in_b;
        input [2:0] in_op;

        reg [8:0] full_addsub;
        reg [7:0] b_inv;
        reg [7:0] exp_result;
        reg       exp_z, exp_c, exp_n, exp_v;
    begin
        A = in_a;
        B = in_b;
        Opcode = in_op;
        #10; // Chờ mạch tổ hợp ổn định

        b_inv = in_b ^ {8{in_op[0]}};
        full_addsub = {1'b0, in_a} + {1'b0, b_inv} + {{8{1'b0}}, in_op[0]};

        exp_c = 1'b0;
        exp_v = 1'b0;

        case (in_op)
            3'b000, 3'b001: begin // ADD / SUB
                exp_result = full_addsub[7:0];
                exp_c      = full_addsub[8];
                exp_v      = (in_a[7] == b_inv[7]) && (exp_result[7] != in_a[7]);
            end
            3'b010: begin // AND
                exp_result = in_a & in_b;
            end
            3'b011: begin // OR
                exp_result = in_a | in_b;
            end
            3'b100: begin // XOR
                exp_result = in_a ^ in_b;
            end
            3'b101: begin // NOT A
                exp_result = ~in_a;
            end
            3'b110: begin // SHL 1
                exp_result = in_a << 1;
            end
            3'b111: begin // SHR 1
                exp_result = in_a >> 1;
            end
            default: begin
                exp_result = 8'b0;
            end
        endcase

        exp_z = (exp_result == 8'b0);
        exp_n = exp_result[7];

        if ((Result   !== exp_result) ||
            (Zero     !== exp_z)      ||
            (Cout     !== exp_c)      ||
            (Negative !== exp_n)      ||
            (Overflow !== exp_v)) begin
            err_cnt = err_cnt + 1;
            $display("[FAIL] A=%0d(0x%02h) B=%0d(0x%02h) Op=%b | GOT: Res=0x%02h Z=%b C=%b N=%b V=%b | EXP: Res=0x%02h Z=%b C=%b N=%b V=%b",
                     in_a, in_a, in_b, in_b, in_op,
                     Result, Zero, Cout, Negative, Overflow,
                     exp_result, exp_z, exp_c, exp_n, exp_v);
        end else begin
            $display("[PASS] A=%0d(0x%02h) B=%0d(0x%02h) Op=%b | Res=0x%02h (%0d) | Z=%b C=%b N=%b V=%b",
                     in_a, in_a, in_b, in_b, in_op,
                     Result, Result, Zero, Cout, Negative, Overflow);
        end
    end
    endtask

    initial begin
        err_cnt = 0;

        // Case thường: cộng, trừ, AND, OR, XOR, NOT
        check_case(8'd100, 8'd50,  3'b000); // 100 + 50 = 150 (N=1, V=0, C=0)
        check_case(8'd100, 8'd50,  3'b001); // 100 - 50 = 50  (N=0, V=0, C=1)
        check_case(8'hAA,  8'h55,  3'b010); // AND = 0x00 -> Z=1, C=0, V=0, N=0
        check_case(8'h80,  8'h01,  3'b011); // OR  = 0x81 -> N=1, C=0, V=0, Z=0
        check_case(8'hFF,  8'h0F,  3'b100); // XOR = 0xF0 -> N=1, C=0, V=0, Z=0
        check_case(8'hFF,  8'h00,  3'b101); // NOT 0xFF = 0x00 -> Z=1, C=0, V=0, N=0
        check_case(8'h7F,  8'h00,  3'b101); // NOT 0x7F = 0x80 -> N=1, C=0, V=0, Z=0

        // Shift
        check_case(8'd5,   8'd0,   3'b110); // SHL: 5 << 1 = 10
        check_case(8'h80,  8'd0,   3'b110); // SHL: 0x80 << 1 = 0x00 -> Z=1, C=0, V=0
        check_case(8'd5,   8'd0,   3'b111); // SHR: 5 >> 1 = 2

        // Zero flag: A - A = 0
        check_case(8'd100, 8'd100, 3'b001); // 100 - 100 = 0 -> Z=1, C=1, V=0

        // Tràn unsigned (Carry): 255 + 1
        check_case(8'd255, 8'd1,   3'b000); // C=1, V=0, Z=1

        // Tràn signed (Overflow): 127 + 1
        check_case(8'd127, 8'd1,   3'b000); // V=1, C=0, N=1

        // Borrow khi trừ: 10 - 20
        check_case(8'd10,  8'd20,  3'b001); // 10 - 20 = -10 (0xF6), C=0, N=1, V=0

        if (err_cnt == 0)
            $display("=== ALL SELF-CHECKING TESTS PASSED ===");
        else
            $display("=== TEST FAILED WITH %0d ERRORS ===", err_cnt);

        $finish;
    end
endmodule
