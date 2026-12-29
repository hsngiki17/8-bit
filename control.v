// Control unit: reads the instruction number and switches the right parts on.
module control(
  input  [7:0] opcode,
  output reg       write,       // save the answer in a register
  output reg       immediate,   // use the number inside the instruction, not register rt
  output reg       negate,      // use minus b
  output reg       jump,        // always move to another place in the program
  output reg       branch,      // move only if the two registers are equal
  output reg       kick,        // tell the watchdog the program is still running
  output reg [1:0] op           // what the ALU should do
);
  always @(*) begin
    // Everything is off unless the instruction turns it on.
    write = 0; immediate = 0; negate = 0; jump = 0; branch = 0; kick = 0; op = 0;

    case (opcode)
      8'd0: begin write = 1; immediate = 1;        end   // loadi rd, number
      8'd1: begin write = 1;                       end   // mov   rd, rt
      8'd2: begin write = 1; op = 1;               end   // add   rd, rs, rt
      8'd3: begin write = 1; op = 1; negate = 1;   end   // sub   rd, rs, rt
      8'd4: begin write = 1; op = 2;               end   // and   rd, rs, rt
      8'd5: begin write = 1; op = 3;               end   // or    rd, rs, rt
      8'd6: begin jump = 1;                        end   // j     offset
      8'd7: begin branch = 1; op = 1; negate = 1;  end   // beq   offset, rs, rt
      8'd8: begin kick = 1;                        end   // kick
      default: ;                                         // unknown: do nothing
    endcase
  end
endmodule
