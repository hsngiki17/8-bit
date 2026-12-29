module watchdog_test;
  reg clk = 0, reset = 1;
  reg [31:0] healthy [0:3];
  reg [31:0] frozen  [0:6];
  wire [7:0] healthy_pc, frozen_pc;
  wire healthy_restart, frozen_restart;
  integer healthy_restarts = 0, frozen_restarts = 0, clocks = 0, failed = 0;

  // Two processors side by side, each running its own program.
  cpu good(clk, reset, healthy[healthy_pc], healthy_pc, healthy_restart);
  cpu bad (clk, reset, frozen[frozen_pc],   frozen_pc,  frozen_restart);
  always #5 clk = ~clk;

  always @(negedge clk) if (!reset) begin
    clocks = clocks + 1;
    if (healthy_restart) healthy_restarts = healthy_restarts + 1;
    if (frozen_restart) begin
      frozen_restarts = frozen_restarts + 1;
      $display("clock %0d: frozen at line %0d after %0d readings, restarting", clocks, frozen_pc, bad.register_file.r[2]);
      if (frozen_pc !== 6 || bad.register_file.r[2] !== 5) failed = failed + 1;
    end
  end

  initial begin
    $dumpfile("watchdog.vcd");
    $dumpvars(0, watchdog_test);
    $readmemh("programs/healthy.hex", healthy);
    $readmemh("programs/frozen.hex", frozen);
    @(negedge clk) #1 reset = 0;
    repeat (200) @(negedge clk);
    #1;
    $display("healthy program: %0d restarts, %0d readings sent", healthy_restarts, good.register_file.r[2]);
    $display("frozen program:  %0d restarts", frozen_restarts);
    if (failed == 0 && healthy_restarts == 0 && good.register_file.r[2] == 66 && frozen_restarts == 5)
      $display("Watchdog: all checks passed");
    else
      $display("FAIL");
    $finish;
  end
endmodule
