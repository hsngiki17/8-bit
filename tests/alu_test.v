module alu_test;
  reg [7:0] a, b;
  reg [1:0] op;
  reg negate;
  wire [7:0] result;
  wire zero;
  integer failed = 0;

  alu dut(a, b, op, negate, result, zero);

  task check(input [7:0] a_in, b_in, input [1:0] op_in, input negate_in, input [7:0] expected);
    begin
      a = a_in; b = b_in; op = op_in; negate = negate_in;
      #1;
      if (result !== expected || zero !== (expected == 0)) begin
        failed = failed + 1;
        $display("FAIL: a=%0d b=%0d op=%0d negate=%0d gave %0d, expected %0d", a, b, op, negate, result, expected);
      end
    end
  endtask

  initial begin
    check(9,   5,   0, 0, 5);         // pass b
    check(9,   5,   1, 0, 14);        // 9 + 5
    check(9,   5,   1, 1, 4);         // 9 - 5
    check(5,   5,   1, 1, 0);         // equal numbers: zero flag goes on
    check(5,   9,   1, 1, 252);       // 5 - 9 = -4, stored as 252
    check(200, 100, 1, 0, 44);        // 300 does not fit in 8 bits: 300 - 256
    check(12,  10,  2, 0, 8);         // 1100 and 1010 = 1000
    check(12,  10,  3, 0, 14);        // 1100 or  1010 = 1110
    if (failed == 0) $display("ALU: all 8 checks passed");
    $finish;
  end
endmodule
