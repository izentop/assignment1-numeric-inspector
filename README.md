# Assignment 1: Numeric Data Inspector

## A. Project Overview

A small NASM x86-64 program that shows how data of different sizes is stored in memory, moved into registers, and processed by basic arithmetic. There is no input or console output: correctness is verified by inspecting registers and memory in the SASM debugger.

 ## B. Environment and Program Structure

 ### Development environment

| Component | Value |
|---|---|
| Operating system | Linux 6.12 |
| CPU architecture | x86-64 |
| IDE | SASM 3.15 |
| Execution mode | x64 |
| Assembler | NASM 2.16.03 |
| Debugger | GDB 18.1 |

### Program structure

| Element | Purpose |
|---|---|
| `section .data` | Initialized variables (`byte_value`, `word_value`, ..., `signed_number`) |
| `section .bss` | Reserved memory for copies and results (`resb`, `resw`, `resd`, `resq`) |
| `section .text` | Executable instructions |
| `global main` | Makes the `main` label visible to the linker |
| `main:` | Program entry point, the first instruction executed |
| Registers | Fast cells inside the CPU; arithmetic is done in `RAX` / `RDX` |
| Memory | Larger and slower; data is loaded into a register, processed, then stored back |

## C. Data Representation

| Variable | Directive | Size | Hex |
|---|---|---|---|
| `byte_value` | `db` | 1 byte | `0x2A` (`0010 1010`) |
| `word_value` | `dw` | 2 bytes | `0x1234` |
| `dword_value` | `dd` | 4 bytes | `0x12345678` |
| `qword_value` | `dq` | 8 bytes | `0x1122334455667788` |
| `first_number` | `dq` | 8 bytes | `0x7D` (125) |
| `second_number` | `dq` | 8 bytes | `0x08` (8) |
| `signed_number` | `dq` | 8 bytes | `0xFFFFFFFFFFFFFFDB` (-37) |
| `MULTIPLIER` | `equ` | no memory | `0x03` |

A variable is a named memory location whose value can change. A constant (`equ`) is only a name the assembler replaces with a number; it takes no memory.

**Signed numbers** use two's complement: invert the bits of the positive number and add 1. Example: 37 = `00100101` -> `11011010` -> `11011011` = -37 (8 bits).

**Little-endian:** the least significant byte is at the lowest address. `qword_value` is stored as:

| Offset | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 |
|---|---|---|---|---|---|---|---|---|
| Byte | `88` | `77` | `66` | `55` | `44` | `33` | `22` | `11` |

## D. Implementation and Results
 
**Data transfer:** `mov` copies same-size data; `movzx` copies a byte or word and fills the upper bits of the 64-bit register with zeros; `mov ecx, [dword_value]` also clears the upper half of `RCX`. Memory-to-memory copies go through a register. `cmp` + `sete` checks that a copy equals the original.
 
**Arithmetic:** `add`, `sub`, `imul` work on `RAX`. For `div`, `RDX` is cleared first (dividend is `RDX:RAX`); afterwards `RAX` = quotient, `RDX` = remainder. The signed operation uses the same `add`; the sign comes from interpretation.
 
| Operation | Instruction | Expected | Actual |
|---|---|---|---|
| 125 + 8 | `add` | 133 | <FILL IN> |
| 125 - 8 | `sub` | 117 | <FILL IN> |
| 125 * 8 | `imul` | 1000 | <FILL IN> |
| 125 / 8 | `div` | Q: 15, R: 5 | <FILL IN> |
| -37 + 8 | `add` | -29 (`0xFFFFFFFFFFFFFFE3`) | <FILL IN> |
 
### Screenshots
 
![Registers after loading](docs/screenshots/registers_load.png)
 
*Fig. 1. Registers after the six load instructions. `RAX = 0x2A` and `RBX = 0x1234` show zero extension by `movzx`; `RCX = 0x12345678` shows that loading into `ECX` cleared the upper half; `RDX = 0x1122334455667788`, `RSI = 125`, `RDI = 8`.*
 
![Copies in .bss](docs/screenshots/memory_copies.png)
 
*Fig. 2. Memory window with the copies in `.bss` (`byte_copy`, `word_copy`, `dword_copy`, `qword_copy`, `first_copy`, `second_copy`). Their values match the originals, and `R9B = 1` confirms the comparison succeeded.*
 
![Division](docs/screenshots/division.png)
 
*Fig. 3. Registers right after `div`. `RAX = 15` (quotient) and `RDX = 5` (remainder), as expected for 125 / 8.*
 
![Final results](docs/screenshots/final_results.png)
 
*Fig. 4. Memory before `ret`: `sum_result = 133 (0x85)`, `diff_result = 117 (0x75)`, `prod_result = 1000 (0x3E8)`, `quot_result = 15`, `rem_result = 5`, `signed_result = 0xFFFFFFFFFFFFFFE3` (-29 in two's complement).*
 
![Little-endian](docs/screenshots/little_endian.png)
 
*Fig. 5. Bytes of `qword_value` in memory (or in `R8`-`R15`): `88 77 66 55 44 33 22 11`. The lowest byte is first, which is little-endian order.*
 
## E. Instructions to Assemble and Run
 
1. Open SASM, go to Settings, choose assembler **NASM** and mode **x64**.
2. Open `src/numeric_inspector.asm`.
3. Build and run (**Build -> Build & Run**); no output is expected.
4. To inspect: set a breakpoint on `mov rbp, rsp`, start debugging, step through the code, and open **Debug -> Show registers** and **Show memory**.
 
## F. Reflection

This assignment gave me a deeper understanding of how data is handled at a low level: in assembly, values are moved directly between CPU registers and memory, and nothing is hidden from the programmer. In Python I was used to most hardware details being concealed for the sake of simplicity. C++ was where I first met addresses and direct work with memory, and assembly extended that understanding further. The relationship between the three main parts became clear to me: memory stores the data, registers hold the values the CPU is currently working with, and instructions describe how data moves between them or changes. For example, to add two numbers I first load one from memory into `RAX`, then an `add` instruction combines it with the second, and finally a `mov` writes the result back to memory.

The difference between the languages was clear even in this small project. In C++ I would write `125 / 8` and `125 % 8` to get a quotient and a remainder, while in assembly a single `div` instruction produced both values at once, the quotient in `RAX` and the remainder in `RDX`. The main challenge was working in SASM itself. I expected that variables would be added to the memory window automatically during debugging, but in fact each variable has to be added manually with the correct name and size. I also found that the memory window accepts only variable names or addresses, so an expression like `qword_value+1` gave a "Wrong variable or address" error. I solved this by loading the individual bytes into registers in the code and inspecting them there.
```asm
    movzx r8,  byte [qword_value]       ; byte 0 -> 0x88
    movzx r9,  byte [qword_value + 1]   ; byte 1 -> 0x77
    movzx r10, byte [qword_value + 2]   ; byte 2 -> 0x66
    movzx r11, byte [qword_value + 3]   ; byte 3 -> 0x55
    movzx r12, byte [qword_value + 4]   ; byte 4 -> 0x44
    movzx r13, byte [qword_value + 5]   ; byte 5 -> 0x33
    movzx r14, byte [qword_value + 6]   ; byte 6 -> 0x22
    movzx r15, byte [qword_value + 7]   ; byte 7 -> 0x11
```

## Answers to Questions

1. **Binary / decimal / hex:** positional systems with base 2, 10 and 16; hex is a compact form of binary (1 hex digit = 4 bits).
2. **42:** `101010` in binary, `0x2A` in hex.
3. **Sizes:** byte 8 bits, word 16, doubleword 32, quadword 64.
4. **Signed vs unsigned:** unsigned uses all bits for magnitude (0 to 2^n - 1); signed reserves the top bit for sign (-2^(n-1) to 2^(n-1) - 1). `0xFF` is 255 unsigned and -1 signed (8 bits).
5. **Two's complement:** invert all bits of the positive value and add 1.
6. **Little-endian:** a design choice inherited from earlier Intel CPUs and kept for compatibility; the low byte sits at the lowest address. `qword_value` is stored as `88 77 66 55 44 33 22 11`.
7. **Register vs memory:** a register is a tiny, very fast cell inside the CPU with a name and no address; memory is large, slower, and addressed by byte.
8. **MOVZX into a 64-bit register:** the small value is copied into the low part and all upper bits are set to zero.
9. **MOV vs MOVZX:** `mov` copies same-size operands; `movzx` copies a smaller source into a larger destination with zero extension.
10. **RIP and general-purpose registers:** `RIP` holds the address of the next instruction; general-purpose registers (`RAX`, `RBX`, ...) hold operands, results and addresses during execution.
