module cpu_test;
  reg clk = 0, reset = 1;
  reg [31:0] memory [0:12];
  wire [7:0] pc;
  wire restart;
  integer failed = 0;

  cpu dut(clk, reset, memory[pc], pc, restart);
  always #5 clk = ~clk;

  task check(input [2:0] register, input [7:0] expected);
    if (dut.register_file.r[register] !== expected) begin
      failed = failed + 1;
      $display("FAIL: r%0d is %0d, expected %0d", register, dut.register_file.r[register], expected);
    end
  endtask

  initial begin
    $readmemh("programs/multiply.hex", memory);
    @(negedge clk) reset = 0;
    repeat (60) @(negedge clk);

    check(2, 0);       // nothing left to add
    check(3, 42);      // 6 x 7
    check(5, 42);      // mov
    check(6, 2);       // 101010 and 000110 = 000010
    check(7, 46);      // 101010 or  000110 = 101110
    if (pc < 11) begin failed = failed + 1; $display("FAIL: pc is %0d, expected 11 or 12", pc); end

    if (failed == 0) $display("Processor: 6 x 7 = %0d, all 6 checks passed", dut.register_file.r[3]);
    $finish;
  end
endmodule
