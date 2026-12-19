module cla_16_bit (
    input  [15:0] A, B,
    input         C_in,
    
    output [15:0] S,
    output        C_out,
    output        overflow
);

    wire [3:0] Pg, Gg, c3_block;
    wire [4:0] C;


    assign C[0]  = C_in;
    assign C[1]  = Gg[0] | (Pg[0] & C[0]);
    assign C[2]  = Gg[1] | (Pg[1] & Gg[0]) | (Pg[1] & Pg[0] & C[0]);
    assign C[3]  = Gg[2] | (Pg[2] & Gg[1]) | (Pg[2] & Pg[1] & Gg[0]) | (Pg[2] & Pg[1] & Pg[0] & C[0]);
    assign C[4]  = Gg[3] | (Pg[3] & Gg[2]) | (Pg[3] & Pg[2] & Gg[1]) | (Pg[3] & Pg[2] & Pg[1] & Gg[0]) | (Pg[3] & Pg[2] & Pg[1] & Pg[0] & C[0]);

    assign C_out      = C[4];
    assign overflow = C[4] ^ c3_block[3];

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : CLA_block
            cla_4_bit cla (
                .a      (A[4*i + 3 : 4*i]),
                .b      (B[4*i + 3 : 4*i]),
                .Cin    (C[i]),
                .s      (S[4*i + 3 : 4*i]),
                .Pg     (Pg[i]),
                .Gg     (Gg[i]),
                .c3_out (c3_block[i])
            );
        end
    endgenerate
endmodule



















