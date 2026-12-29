# 8-bit

An 8-bit processor in Verilog that finishes one instruction every clock, with a **watchdog**: if the program freezes, the processor restarts by itself.

![Waveform of the frozen and healthy programs](waveform.png)

- **Top:** a program with a bug. After 5 readings it gets stuck at line 6 and stops kicking the watchdog. The count climbs to 20, the processor restarts, and it works again until the bug comes back.
- **Bottom:** a healthy program. It keeps kicking, so it is never restarted.

## How it works

| File | What it does |
|---|---|
| `alu.v` | Adds, subtracts, and, or. One adder does both add and subtract, using two's complement |
| `registers.v` | Eight 8-bit registers |
| `control.v` | Reads the instruction and switches the right parts on |
| `watchdog.v` | Counts clocks since the last kick, and restarts the processor at 20 |
| `cpu.v` | Connects the parts and moves through the program |

## Instructions

Each one is 32 bits: `opcode | rd or offset | rs | rt or number`

| Opcode | Instruction | What it does |
|---|---|---|
| 0 | `loadi rd, number` | rd = number |
| 1 | `mov rd, rt` | rd = rt |
| 2 | `add rd, rs, rt` | rd = rs + rt |
| 3 | `sub rd, rs, rt` | rd = rs - rt |
| 4 | `and rd, rs, rt` | rd = rs and rt, bit by bit |
| 5 | `or rd, rs, rt` | rd = rs or rt, bit by bit |
| 6 | `j offset` | jump |
| 7 | `beq offset, rs, rt` | jump if rs = rt |
| 8 | `kick` | tell the watchdog the program is still running |

Jumps count from the next line.

## Results

In a 200-clock simulation:

| Program | Readings | Restarts |
|---|---|---|
| `programs/healthy.hex` | 66 | 0 |
| `programs/frozen.hex` | 5 before each freeze | 5 |

`programs/multiply.hex` works out 6 x 7 by adding, and uses all nine instructions.

## Run it

Install [Icarus Verilog](https://steveicarus.github.io/iverilog/), then from this folder:

    iverilog -g2005 -o test.vvp cpu.v control.v registers.v alu.v watchdog.v tests/watchdog_test.v
    vvp test.vvp

For the other tests, change `watchdog_test` to `alu_test`, `registers_test` or `cpu_test`.

To see the waveform, open it in GTKWave: `gtkwave watchdog.vcd waveform.gtkw`

## Limits

- A restart clears the registers, so the readings counted so far are lost.
- The watchdog buys time but does not fix the bug, so the program freezes again.
- It cannot catch a program that gives wrong answers but keeps kicking.
- It has only been run in simulation, not on a real chip.

## Credit

Builds on my Computer Architecture course (ES213, with lab, second year) at GIKI, Faculty of Engineering Sciences. This version was written fresh, and the watchdog and the `kick` instruction are added.
