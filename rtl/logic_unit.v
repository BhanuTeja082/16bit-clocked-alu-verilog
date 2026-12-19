module logic_unit (
    input [15:0] a,b,
    input [1:0] op_sel,
    input en,
    output reg [15:0] y
);

    wire [15:0] a_gated = en ? a : 16'h0000;
    wire [15:0] b_gated = en ? b : 16'h0000;

    always @(*) begin
        case (op_sel)

        2'b00 : y = a_gated & b_gated;
        2'b01 : y = a_gated | b_gated;
        2'b10 : y = a_gated ^ b_gated;
        2'b11 : y = ~a_gated;          
        default: y = 16'h0000;
        endcase
    end

endmodule





















