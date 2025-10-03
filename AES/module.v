module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);
    wire [63:0] States [0:10];
    wire [63:0] roundKeys [0:10];

    assign States[0] = plaintext ^ secretKey;
    assign roundKeys[0] = secretKey;

    generate
        genvar i;
        for(i=0; i<10; i=i+1) begin
            Round round(
                .currentState(States[i]),
                .roundKey(roundKeys[i+1]),
                .nextState(States[i+1])
            );
            
            NextKey nextKey(
                .currentKey(roundKeys[i]),
                .nextKey(roundKeys[i+1])
            );
        end
    endgenerate

    assign ciphertext = States[10];

endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    wire [63:0] subBytesState;
    generate
        genvar i;
        for (i=0; i<16; i=i+1) begin
            SBox sBox (
                .in(currentState[4*i + 3 : 4*i]),
                .out(subBytesState[4*i + 3 : 4*i])
            );
        end
    endgenerate

    wire [63:0] shiftedState;
    ShiftRows shiftRows (
        .currentState(subBytesState),
        .nextState(shiftedState)
    );

    AddRoundKey addRoundKey (
        .currentState(shiftedState),
        .roundKey(roundKey),
        .nextState(nextState)
    );

endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);
    assign out[3]= (in[3] & ~in[2] & ~in[1] & ~in[0]) | (~in[3] & ~in[2] & ~in[1] & in[0]) | (~in[3] & in[2] & in[1]) | (~in[3] & in[2] & ~in[0]) | (in[3] & in[2] &in[0]) | (in[3] & in[1] & in[0]);

    assign out[2] = (in[3] & ~in[2] & in[1]) | (in[3] & in[2] & ~in[1]) | (~in[3] & in[2] & ~in[0]) | (~in[2] & in[1] & in[0]) | (~in[3] & ~in[1] & ~in[0]);

    assign out[1] = (~in[1] & in[0]) | (in[3] & ~in[2] & ~in[0]) | (~in[3] & in[2] & in[1] & ~in[0]) | (~in[2] & ~in[1]);

    assign out[0] = (in[2] & ~in[0]) | (in[3] & in[2] & in[1]) | (in[3] & in[1] & ~in[0]) | (~in[3] & ~in[1] & in[0]);
endmodule

module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);
    assign nextKey[63:4] = currentKey[59:0];
    assign nextKey[3:0]  = currentKey[63:60];
endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);
    assign nextState[15:0] = currentState[15:0];

    assign nextState[27:16] = currentState[31:20];
    assign nextState[31:28] = currentState[19:16];
    // assign nextState[19:16] = currentState[31:29];
    // assign nextState[31:20] = currentState[28:16];

    assign nextState[39:32] = currentState[47:40];
    assign nextState[47:40] = currentState[39:32];

    assign nextState[51:48] = currentState[63:60];
    assign nextState[63:52] = currentState[59:48];
    // assign nextState[59:48] = currentState[63:51];
    // assign nextState[63:60] = currentState[51:48];
endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    assign nextState = currentState ^ roundKey;
endmodule
