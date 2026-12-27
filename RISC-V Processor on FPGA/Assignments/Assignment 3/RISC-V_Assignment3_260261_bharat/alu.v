module alu (input [31:0] a,b, input [3:0] alu_ctrl, output reg [31:0] result, output zero);

always @(*)
            begin
                  case(alu_ctrl)
                  
                  4'b0000:
                  begin
                  result = a+b;
                  end

                  4'b0001:
                  begin
                  result = a+(~b)+1;
                  end

                  4'b0010:
                  begin
                  result = a&b;
                  end

                  4'b0011:
                  begin
                  result = a|b;
                  end
                  
                  4'b0100:
                  begin
                  result = a^b;
                  end

                  4'b0101:
                  begin
                  result = a<<b[4:0];
                  end

                  4'b0110:
                  begin
                  result = a>>b[4:0];
                  end
                  
                  4'b0111:
                  begin
                  result = $signed(a)>>>b[4:0];
                  end

                  4'b1000:
                  begin
                  if( $signed(a)<$signed(b) )
                  result = 32'd1;
                  else result = 32'd0;
                  end

                  4'b1001:
                  begin
                  if( a<b )
                  result = 32'd1;
                  else result = 32'd0;
                  end

                  default:
                  begin
                  result = 32'd0;
                  end

                  endcase
            end

assign zero = (result == 32'd0);

endmodule