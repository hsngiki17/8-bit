// 8-bit processor that finishes one instruction per clock.
//
// Instruction (32 bits):  opcode | rd or offset | rs | rt or number
module cpu(
  input             clk, reset,
  input      [31:0] instruction,
  output reg [7:0]  pc,             // program counter: which instruction to run
  output            restart         // 1 when the watchdog restarts the processor
);
  wire write, immediate, negate, jump, branch, kick, zero;
  wire [1:0] op;
  wire [7:0] a, b, result;
  wire [7:0] offset = instruction[23:16];
  wire [7:0] number = instruction[7:0];

  control   control_unit(instruction[31:24], write, immediate, negate, jump, branch, kick, op);
  registers register_file(clk, reset | restart, write, instruction[18:16], instruction[10:8], instruction[2:0], result, a, b);
  alu       alu_unit(a, immediate ? number : b, op, negate, result, zero);
  watchdog  watchdog_unit(clk, reset, kick, restart);

  // beq subtracts the two registers. If the answer is 0, they are equal.
  wire move = jump | (branch & zero);

  always @(posedge clk)
    if (reset | restart) pc <= 8'd0;
    else if (move)       pc <= pc + 8'd1 + offset;
    else                 pc <= pc + 8'd1;
endmodule
