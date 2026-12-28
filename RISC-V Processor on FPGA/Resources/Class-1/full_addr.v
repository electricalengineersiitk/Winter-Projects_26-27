module full_addr_1b(
    input a,
    input b,
    input cin,
    output out,
    output cout
);
    assign out  = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));
endmodule

// assign temp = bus[3:0];
//  []----[] 
//  a,b, carry [] cout, out
//

module full_addr_4b(sum4, carry, a4, b4);

    input [3:0] a4, b4;
    output [3:0] sum4;
    output carry;
    wire [2:0] internal_c;

    full_addr_1b A0 (a4[0], b4[0], 1'b0, sum4[0], internal_c[0]);
    full_addr_1b A1 (a4[1], b4[1], internal_c[0], sum4[1], internal_c[1]);
    full_addr_1b A2 (a4[2], b4[2], internal_c[1], sum4[2], internal_c[2]);
    full_addr_1b A3 (a4[3], b4[3], internal_c[2], sum4[3], carry);

endmodule