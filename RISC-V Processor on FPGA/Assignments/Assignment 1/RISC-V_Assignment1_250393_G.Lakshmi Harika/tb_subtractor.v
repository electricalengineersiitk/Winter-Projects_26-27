
module tb_subtractor;

    reg signed [2:0] A, B;
    wire signed [3:0] diff;

    // Connect the subtractor module
    subtractor uut (
        .A(A),
        .B(B),
        .diff(diff)
    );

    integer i, j;

    initial begin

        // Generate waveform file
        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_subtractor);

        // Test all possible input combinations
        for (i = -4; i <= 3; i = i + 1) begin
            for (j = -4; j <= 3; j = j + 1) begin
                A = i;
                B = j;
                #10;
                $display("A = %d, B = %d, Difference = %d",
                         A, B, diff);
            end
        end

        $finish;
    end

endmodule
