// Watchdog: counts clocks. The program must kick it in time to prove it is still running.
// If the count reaches LIMIT, the program is frozen, so restart the processor.
module watchdog #(parameter LIMIT = 20) (
  input  clk, reset, kick,
  output restart
);
  reg [7:0] count;

  assign restart = (count == LIMIT);

  always @(posedge clk)
    if (reset | kick | restart) count <= 8'd0;
    else                        count <= count + 8'd1;
endmodule
