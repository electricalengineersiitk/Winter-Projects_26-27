module top_module(input a, b, c, d, output out, out_n);
    wire first_pair = a & b;
    wire second_pair = c & d;

    assign out = first_pair | second_pair;
    assign out_n = ~out;
endmodule
