module alu_top (
    input clk, rst_n,
    input [15:0] A, B,
    input [3:0] op_code,

    output reg [15:0] result,
    output reg [4:0] flag
);

wire [3:0] opcode = op_code;
wire is_l, is_a, is_r, en1, en2, en3, Cin;
wire [1:0] opsel, b_mux_sel;
wire [2:0] result_sel;

control_unit alu_control (
    .op_code(opcode),
    .en_cla(en1), .en_bs(en2), .en_lu(en3), .Cin(Cin),
    .is_left(is_l), .is_arith(is_a), .is_rotate(is_r),
    .op_sel(opsel), .b_mux_sel(b_mux_sel), .result_sel(result_sel)
);

wire [15:0] A_cla = en1 ? A : 16'h0000;
wire [15:0] out_cla;
reg [15:0] B_cla;
wire Cout;
wire cla_ovf;

always @(*) begin
    if (!en1) begin
        B_cla = 16'h0000;
    end else begin
        case (b_mux_sel)
            2'b00:   B_cla = B;         
            2'b01:   B_cla = ~B;         
            2'b10:   B_cla = 16'h0000;
            2'b11:   B_cla = 16'hFFFF;
            default: B_cla = 16'h0000;
        endcase
    end
end

cla_16_bit alu_cla (
    .A(A_cla), .B(B_cla), .C_in(Cin),
    .S(out_cla), .C_out(Cout), .overflow(cla_ovf)
);

wire [15:0] d_in = A;
wire [3:0] shamt = B[3:0];
wire [15:0] out_bs;

barrel_shifter_16bit alu_bs (
    .data_in(d_in), .shamt(shamt),
    .is_left(is_l), .is_arith(is_a), .is_rotate(is_r), .en(en2),
    .data_out(out_bs)
);

wire [15:0] out_lu;

logic_unit alu_logic_unit (
    .a(A), .b(B), .op_sel(opsel), .en(en3),
    .y(out_lu)
);

reg [15:0] result_comb;

always @(*) begin
    case (result_sel)
        3'd0:    result_comb = out_cla;
        3'd1:    result_comb = out_lu;
        3'd2:    result_comb = out_bs;
        3'd3:    result_comb = {15'd0, cla_ovf ^ out_cla[15]};
        3'd4:    result_comb = {15'd0, ~Cout};
        3'd5:    result_comb = A;
        default: result_comb = 16'h0000;
    endcase
end

wire update_cv = (op_code[3:2] == 2'b00);
wire [4:0] flags_comb;
wire z_flag = (result_comb == 16'h0000);
wire n_flag = result_comb[15];
wire c_flag = update_cv ? Cout : 1'b0;
wire v_flag = update_cv ? cla_ovf  : 1'b0;
wire p_flag = ~^result_comb;

assign flags_comb = {p_flag, v_flag, c_flag, n_flag, z_flag};

always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            result <= 16'h0000;
            flag   <= 5'b00000;
        end else begin
            result <= result_comb;
            if (op_code != 4'b1111)
                flag <= flags_comb;
        end
    end


endmodule



