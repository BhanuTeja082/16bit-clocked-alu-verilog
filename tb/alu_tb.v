`timescale 1ns / 1ps

module alu_tb;

    reg         clk;
    reg         rst_n;
    reg  [15:0] A, B;
    reg  [3:0]  op_code;
    wire [15:0] result;
    wire [4:0]  flag;

    integer pass_count = 0;
    integer fail_count = 0;

    localparam OP_ADD  = 4'b0000;
    localparam OP_SUB  = 4'b0001;
    localparam OP_INC  = 4'b0010;
    localparam OP_DEC  = 4'b0011;
    localparam OP_AND  = 4'b0100;
    localparam OP_OR   = 4'b0101;
    localparam OP_XOR  = 4'b0110;
    localparam OP_NOT  = 4'b0111;
    localparam OP_SLL  = 4'b1000;
    localparam OP_SRL  = 4'b1001;
    localparam OP_SRA  = 4'b1010;
    localparam OP_ROL  = 4'b1011;
    localparam OP_ROR  = 4'b1100;
    localparam OP_SLT  = 4'b1101;
    localparam OP_SLTU = 4'b1110;
    localparam OP_PASS = 4'b1111;

    alu_top dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .A       (A),
        .B       (B),
        .op_code (op_code),
        .result  (result),
        .flag    (flag)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_alu;
        input [127:0] test_name;
        input [3:0]   t_op;
        input [15:0]  t_a;
        input [15:0]  t_b;
        input [15:0]  exp_res;
        input [4:0]   exp_flag;
        begin
            @(negedge clk);
            op_code = t_op;
            A       = t_a;
            B       = t_b;
            @(posedge clk);
            #1;
            if (result === exp_res && flag === exp_flag) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] %0s | op=%b A=0x%h B=0x%h | Got: res=0x%h flag=%b | Exp: res=0x%h flag=%b",
                         test_name, t_op, t_a, t_b, result, flag, exp_res, exp_flag);
            end
        end
    endtask

    initial begin
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, alu_tb);

        rst_n   = 1'b0;
        A       = 16'hFFFF;
        B       = 16'hFFFF;
        op_code = OP_ADD;
        #12;
        if (result === 16'h0000 && flag === 5'b00000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Reset Check | Got: res=0x%h flag=%b", result, flag);
        end
        rst_n = 1'b1;

        check_alu("ADD normal",       OP_ADD, 16'h0015, 16'h002A, 16'h003F, 5'b10000);
        check_alu("ADD zero",         OP_ADD, 16'h0000, 16'h0000, 16'h0000, 5'b10001);
        check_alu("ADD signed ovf",   OP_ADD, 16'h7FFF, 16'h0001, 16'h8000, 5'b01010);
        check_alu("ADD carry+ovf",    OP_ADD, 16'h8000, 16'h8000, 16'h0000, 5'b11101);
        check_alu("ADD unsigned C",   OP_ADD, 16'hFFFF, 16'h0001, 16'h0000, 5'b10101);

        check_alu("SUB normal",       OP_SUB, 16'h0050, 16'h0020, 16'h0030, 5'b10100);
        check_alu("SUB equal (zero)", OP_SUB, 16'h1234, 16'h1234, 16'h0000, 5'b10101);
        check_alu("SUB borrow",       OP_SUB, 16'h0000, 16'h0001, 16'hFFFF, 5'b10010);
        check_alu("SUB signed ovf",   OP_SUB, 16'h8000, 16'h0001, 16'h7FFF, 5'b01100);

        check_alu("INC normal",       OP_INC, 16'h0002, 16'hAAAA, 16'h0003, 5'b10000);
        check_alu("INC signed ovf",   OP_INC, 16'h7FFF, 16'h0000, 16'h8000, 5'b01010);
        check_alu("INC wrap zero",    OP_INC, 16'hFFFF, 16'h0000, 16'h0000, 5'b10101);

        check_alu("DEC normal",       OP_DEC, 16'h0004, 16'h5555, 16'h0003, 5'b10100);
        check_alu("DEC to zero",      OP_DEC, 16'h0001, 16'h0000, 16'h0000, 5'b10101);
        check_alu("DEC borrow",       OP_DEC, 16'h0000, 16'h0000, 16'hFFFF, 5'b10010);
        check_alu("DEC signed ovf",   OP_DEC, 16'h8000, 16'h0000, 16'h7FFF, 5'b01100);

        check_alu("AND normal",       OP_AND, 16'hFF0F, 16'h0FF0, 16'h0F00, 5'b10000);
        check_alu("AND zero",         OP_AND, 16'hAAAA, 16'h5555, 16'h0000, 5'b10001);
        check_alu("OR normal",        OP_OR,  16'hA0A0, 16'h0505, 16'hA5A5, 5'b10010);
        check_alu("XOR same (zero)",  OP_XOR, 16'hDEAD, 16'hDEAD, 16'h0000, 5'b10001);
        check_alu("XOR diff",         OP_XOR, 16'hFFFF, 16'h0001, 16'hFFFE, 5'b00010);
        check_alu("NOT normal",       OP_NOT, 16'h0F0F, 16'h1234, 16'hF0F0, 5'b10010);
        check_alu("NOT all ones",     OP_NOT, 16'hFFFF, 16'h0000, 16'h0000, 5'b10001);

        check_alu("SLL shamt=0",      OP_SLL, 16'h8001, 16'h0000, 16'h8001, 5'b10010);
        check_alu("SLL shamt=4",      OP_SLL, 16'h1234, 16'h0004, 16'h2340, 5'b10000);
        check_alu("SLL shamt=15",     OP_SLL, 16'h0001, 16'h000F, 16'h8000, 5'b00010);

        check_alu("SRL shamt=4",      OP_SRL, 16'h8000, 16'h0004, 16'h0800, 5'b00000);
        check_alu("SRL shamt=15",     OP_SRL, 16'h8000, 16'h000F, 16'h0001, 5'b00000);

        check_alu("SRA neg shamt=4",  OP_SRA, 16'h8000, 16'h0004, 16'hF800, 5'b00010);
        check_alu("SRA neg shamt=15", OP_SRA, 16'h8000, 16'h000F, 16'hFFFF, 5'b10010);
        check_alu("SRA pos shamt=4",  OP_SRA, 16'h4000, 16'h0004, 16'h0400, 5'b00000);

        check_alu("ROL shamt=4",      OP_ROL, 16'h1234, 16'h0004, 16'h2341, 5'b00000);
        check_alu("ROL shamt=15",     OP_ROL, 16'h0001, 16'h000F, 16'h8000, 5'b00010);

        check_alu("ROR shamt=4",      OP_ROR, 16'h1234, 16'h0004, 16'h4123, 5'b00000);
        check_alu("ROR shamt=1",      OP_ROR, 16'h0001, 16'h0001, 16'h8000, 5'b00010);

        check_alu("SLT -5 < +3",      OP_SLT, 16'hFFFB, 16'h0003, 16'h0001, 5'b00000);
        check_alu("SLT +3 < -5",      OP_SLT, 16'h0003, 16'hFFFB, 16'h0000, 5'b10001);
        check_alu("SLT ovf edge",     OP_SLT, 16'h8000, 16'h7FFF, 16'h0001, 5'b00000);

        check_alu("SLTU 3 < 0xFFFB",  OP_SLTU, 16'h0003, 16'hFFFB, 16'h0001, 5'b00000);
        check_alu("SLTU 0xFFFB < 3",  OP_SLTU, 16'hFFFB, 16'h0003, 16'h0000, 5'b10001);
        check_alu("SLTU equal",       OP_SLTU, 16'h1234, 16'h1234, 16'h0000, 5'b10001);

        check_alu("Seed flags first", OP_ADD,  16'h7FFF, 16'h0001, 16'h8000, 5'b01010);
        check_alu("PASS holds flags", OP_PASS, 16'h1234, 16'hFFFF, 16'h1234, 5'b01010);

        $display("---------------------------------------------------");
        $display("Simulation Complete: %0d PASSED, %0d FAILED", pass_count, fail_count);
        $display("---------------------------------------------------");
        if (fail_count == 0)
            $display("ALL TESTS PASSED SUCCESSFULLY!");
        else
            $display("SOME TESTS FAILED - CHECK LOGS ABOVE.");

        #20 $finish;
    end

endmodule
