module signed_subtractor_3bit(
    input wire signed [2:0] A,
    input wire signed [2:0] B,
    output wire signed [3:0] Diff
); 
    wire signed [3:0] A_ext ;
    wire signed [3:0] B_ext ;
    wire signed [3:0] B_twos_comp ;

    assign A_ext = {A[2],A};
    assign B_ext = {B[2],B};

    assign B_twos_comp = ~B_ext + 4'b0001 ; 

    assign Diff = A_ext + B_twos_comp ; 

endmodule 