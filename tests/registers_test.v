module registers_test;
  reg clk = 0, reset = 1, write = 0;
  reg [2:0] rd = 0, rs = 0, rt = 0;
  reg [7:0] data = 0;
  wire [7:0] a, b;
  integer failed = 0;

  registers dut(clk, reset, write, rd, rs, rt, data, a, b);
  always #5 clk = ~clk;

  task expect_values(input [7:0] a_expected, b_expected);
    begin
      #1;
      if (a !== a_expected || b !== b_expected) begin
        failed = failed + 1;
        $display("FAIL at %0t: a=%0d b=%0d, expected %0d and %0d", $time, a, b, a_expected, b_expected);
      end
    end
  endtask

  initial begin
    rs = 3; rt = 7;
    @(negedge clk); expect_values(0, 0);                          // reset clears them

    reset = 0; write = 1; rd = 3; data = 42;
    expect_values(0, 0);                                          // nothing saved before the clock
    @(negedge clk); expect_values(42, 0);                         // saved, and r7 untouched

    rd = 7; data = 9;
    @(negedge clk); expect_values(42, 9);                         // two registers at once

    write = 0; rd = 3; data = 100;
    @(negedge clk); expect_values(42, 9);                         // write off: nothing changes

    reset = 1;
    @(negedge clk); expect_values(0, 0);                          // reset clears them again

    if (failed == 0) $display("Registers: all 6 checks passed");
    $finish;
  end
endmodule
