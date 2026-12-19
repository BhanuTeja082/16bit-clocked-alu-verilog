module barrel_shifter_16bit (
    input   [15:0] data_in,
    input   [3:0]  shamt,
    input          is_left,
    input          is_arith,
    input          is_rotate,
    input en,
    
    output  [15:0] data_out
);

    wire [15:0] din_gated = en ? data_in : 16'h0000;

    wire [15:0] rev_in;
    wire [15:0] stage_in;

    bit_reverser rev_input (
        .rev_in  (din_gated),
        .rev_out (rev_in)
    );

    assign stage_in = is_left ? rev_in : din_gated;

    wire sign_bit = is_arith ? stage_in[15] : 1'b0;

    wire        fill_0 = is_rotate ? stage_in[0] : sign_bit;
    wire [15:0] s0     = shamt[0]  ? {fill_0, stage_in[15:1]} : stage_in;
    
    wire [1:0]  fill_1 = is_rotate ? s0[1:0] : {2{sign_bit}};
    wire [15:0] s1     = shamt[1]  ? {fill_1, s0[15:2]} : s0;
    
    wire [3:0]  fill_2 = is_rotate ? s1[3:0] : {4{sign_bit}};
    wire [15:0] s2     = shamt[2]  ? {fill_2, s1[15:4]} : s1;

    wire [7:0]  fill_3 = is_rotate ? s2[7:0] : {8{sign_bit}};
    wire [15:0] s3     = shamt[3]  ? {fill_3, s2[15:8]} : s2;

    wire [15:0] rev_out;

    bit_reverser rev_output (
        .rev_in  (s3),
        .rev_out (rev_out)
    );

    assign data_out  = is_left ? rev_out : s3;

endmodule


module bit_reverser (
    input [15:0] rev_in,
    output [15:0] rev_out
);

    genvar i;
    generate 
        for (i = 0; i < 16; i = i+ 1)  begin
            assign rev_out[i] = rev_in[15 - i];
        end
    endgenerate

endmodule



















