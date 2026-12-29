// ALU: does the maths. No clock, so the answer follows the inputs at once.
module alu(
  input  [7:0] a, b,
  input  [1:0] op,          // 0 = pass b, 1 = add, 2 = and, 3 = or
  input        negate,      // 1 = use minus b, so adding becomes subtracting
  output reg [7:0] result,
  output       zero         // 1 when the result is 0
);
  // Two's complement: flip every bit and add 1 to get minus b.
  wire [7:0] second = negate ? ~b + 8'd1 : b;

  always @(*)
    case (op)
      2'd0: result = second;
      2'd1: result = a + second;
      2'd2: result = a & second;
      2'd3: result = a | second;
    endcase

  assign zero = (result == 8'd0);
endmodule
