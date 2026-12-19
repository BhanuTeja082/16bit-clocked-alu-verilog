module control_unit (
    input [3:0] op_code,
    
    output en_cla, en_bs, en_lu, Cin,
    output is_left, is_arith, is_rotate,
    output [1:0] op_sel, b_mux_sel,
    output reg [2:0] result_sel

);

assign en_cla = (op_code[3:2] == 2'b00) || (op_code == 4'b1110) || (op_code == 4'b1101) ;
assign en_lu = (op_code[3:2] == 2'b01) ;
assign en_bs = (op_code[3:2] == 2'b10) || (op_code == 4'b1100) ;

assign Cin = (op_code == 4'b0001) || (op_code == 4'b0010) || (op_code == 4'b1101) || (op_code == 4'b1110) ;

assign is_left = (op_code == 4'b1000) || (op_code == 4'b1011) ;
assign is_rotate = (op_code == 4'b1011) || (op_code == 4'b1100) ;
assign is_arith = (op_code == 4'b1010) ;

assign op_sel = (op_code[3:2] == 2'b01) ? op_code[1:0] : 2'b00 ;
assign b_mux_sel = (op_code[3:2] == 2'b00) ? op_code[1:0] : ((op_code == 4'b1101) || (op_code == 4'b1110)) ? 2'b01 : 2'b00;

always @(*) begin
    case (op_code)
    4'h0, 4'h1, 4'h2, 4'h3:       result_sel = 3'd0;
    4'h4, 4'h5, 4'h6, 4'h7:       result_sel = 3'd1;
    4'h8, 4'h9, 4'hA, 4'hB, 4'hC: result_sel = 3'd2;
    4'hD:                         result_sel = 3'd3;
    4'hE:                         result_sel = 3'd4;
    4'hF:                         result_sel = 3'd5;
    default:                      result_sel = 3'd0;
    endcase
end

endmodule








