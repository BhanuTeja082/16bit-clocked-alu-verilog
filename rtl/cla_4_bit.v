module cla_4_bit (
    input  [3:0] a, b,
    input        Cin,
    output [3:0] s,
    output       Pg, Gg,
    output       c3_out
);
    wire [3:0] G = a & b;
    wire [3:0] P = a ^ b;
    wire [3:0] C;

    assign C[0] = Cin;
    assign C[1] = G[0] | (P[0] & C[0]);
    assign C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & C[0]);
    assign C[3] = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) | (P[2] & P[1] & P[0] & C[0]);

    assign Pg     = &P;
    assign Gg     = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0]);
    assign c3_out = C[3];
    assign s      = P ^ C;
endmodule
























