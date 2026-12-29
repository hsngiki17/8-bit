// Eight 8-bit registers: the only memory the program can use.
module registers(
  input        clk, reset,
  input        write,               // 1 = save data into register rd on the next clock
  input  [2:0] rd, rs, rt,          // 3 bits can name 8 registers, r0 to r7
  input  [7:0] data,
  output [7:0] a, b                 // the values in rs and rt
);
  reg [7:0] r [0:7];
  integer i;

  // Writing waits for the clock.
  always @(posedge clk)
    if (reset)
      for (i = 0; i < 8; i = i + 1) r[i] <= 8'd0;
    else if (write)
      r[rd] <= data;

  // Reading does not.
  assign a = r[rs];
  assign b = r[rt];
endmodule
