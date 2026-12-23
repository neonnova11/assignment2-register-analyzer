# Assignment 2 — Register and Memory Operations Analyzer

NASM x86-64 · SASM · GDB

## A. Project Overview

This program shows how an x86-64 processor works with registers, memory and individual bits. It loads values of different sizes, reads five numbers from an array and saves the results in memory. It also shows how arithmetic and bitwise operations affect processor flags.

The program has no console output. I used the **Registers** and **Memory** windows in SASM to check the results. The yellow line in each screenshot shows the next instruction to run.

## B. Register Organization

### General-purpose registers

The program uses RAX, RBX, RCX and RDX for calculations and data transfer. In the array experiment, RBX holds the starting address, RCX holds the index and RAX holds the value read from memory.

| 64 bits | Low 32 bits | Low 16 bits | Bits 8–15 | Bits 0–7 |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

Each row describes parts of one register. For example, AH and AL together form AX.

### Loading values

The program first loads 100 into RAX, 250 into RBX and 500 into RCX. Then it loads `0x3A` into AL and `0x1234` into DX. This explains why the first screenshot shows 58 in RAX. The instruction changed the low byte of 100 (`0x64`) to `0x3A`. RDX shows `0x771234` because writing to DX only changes the lowest 16 bits.

![01 — Registers after loading the variables](docs/screenshots/01_registers.png)

### How smaller registers change RAX

At the start of the experiment, RAX was `0x123456789ABCDEF0`. Its smaller parts were EAX = `0x9ABCDEF0`, AX = `0xDEF0`, AH = `0xDE` and AL = `0xF0`.

| Instruction just executed | RAX after the instruction | Screenshot |
|---|---|---|
| `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` | [02 — Initial value](docs/screenshots/02_rax_initial.png) |
| `mov al, 0x55` | `0x123456789ABCDE55` | [03 — AL](docs/screenshots/03_rax_al.png) |
| `mov ax, 0x1122` | `0x123456789ABC1122` | [04 — AX](docs/screenshots/04_rax_ax.png) |
| `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` | [05 — EAX](docs/screenshots/05_rax_eax.png) |

Writing to AL or AX keeps the other bits unchanged. In 64-bit mode, x86-64 automatically fills the upper 32 bits with zeros when a program writes to EAX. This rule gives RAX a complete 64-bit value without needing its old upper bits. SASM hides the leading zeros and displays `0xaabbccdd`. The same rule applies to EBX, ECX and EDX.

### Special-purpose registers

| Register | Purpose |
|---|---|
| RIP | Holds the address of the next instruction to run. |
| RFLAGS | Stores flags that describe results and control processor behavior. SASM shows the lower part as `eflags`. |
| RSP | Points to the top of the stack. It changes when the program pushes or pops a value. |
| RBP | Can mark the base of a stack frame. Here, `mov rbp, rsp` saves the current stack position in RBP. |
| CS | Selects the code segment for instructions. |
| DS | Selects the default data segment for many memory accesses. |
| SS | Selects the stack segment. |
| ES | Selects an extra data segment, traditionally used for the destination of string operations. |

In 64-bit mode, the processor treats the bases of CS, DS, SS and ES as zero. The program leaves these segment registers unchanged.

In screenshots 05 and 06, RIP changed from `0x401521` to `0x401566`. During normal execution, RIP moves forward by the size of each instruction in bytes. Comments and blank lines take no processor steps. RSP stayed at `0x60fe58` and EFLAGS stayed at `0x202` during these register moves.

![06 — RIP, RSP and EFLAGS after the register experiments](docs/screenshots/06_special.png)

## C. Addressing Modes

### Register and immediate addressing

In NASM, the destination comes first and the source comes second. Register addressing reads a value from another register. Immediate addressing uses a constant written in the instruction.

| Instruction | Destination | Source | Result |
|---|---|---|---|
| `mov rax, rbx` | RAX | RBX | `0xAABBCCDD` |
| `mov rcx, 100` | RCX | Decimal constant 100 | `0x64` |
| `mov rdx, 0x1234` | RDX | Hex constant `0x1234` | 4660 |

![07 — Register and immediate addressing](docs/screenshots/07_addressing.png)

### Memory addressing

The array is declared as `numbers dq 10, 20, 30, 40, 50`. Each element takes 8 bytes. The first element has index 0.

The instruction `lea rbx, [rel numbers]` puts the address of the array in RBX. Then `mov rax, [rbx]` reads the value at that address.

**Effective address = base + index × scale + displacement**

RBX is the base address. RCX is the index. The scale is 8 because each element is 8 bytes long. The displacement is an extra number of bytes added to the address.

| Mode | Memory operand | Offset | Saved in | Value |
|---|---|---:|---|---:|
| Direct | `[numbers]` | 0 | `direct_result` | 10 |
| Register indirect | `[rbx]` | 0 | `indirect_result` | 10 |
| Base and index | `[rbx + rcx*8]`, RCX = 2 | 16 | `indexed_result` | 30 |
| Base and displacement | `[rbx + 8]` | 8 | `second_element` | 20 |
| Index and displacement | `[rbx + rcx*8 + 8]`, RCX = 1 | 16 | `third_element` | 30 |
| Index and displacement | `[rbx + rcx*8 + 8]`, RCX = 3 | 32 | `fifth_element` | 50 |

For the fifth element, the offset is `3 × 8 + 8 = 32` bytes. This is the same as index 4 multiplied by 8. The Memory window shows 50 in `fifth_element`.

![08 — All six values in the Memory window](docs/screenshots/08_memory.png)

## D. Processor Flags

I checked EFLAGS after each arithmetic operation, before the next instruction changed the flags.

| Flag | When it becomes 1 |
|---|---|
| ZF — Zero Flag | The result is zero. |
| CF — Carry Flag | Unsigned addition produces a carry or subtraction needs a borrow. |
| SF — Sign Flag | The highest bit of the result is 1. |
| OF — Overflow Flag | The signed result is outside the range of the register. |

| Operation | Result | ZF | CF | SF | OF | EFLAGS |
|---|---|---:|---:|---:|---:|---|
| 25 − 25, 64 bits | `0` | 1 | 0 | 0 | 0 | `0x246` |
| 3 − 5, 16 bits | `0xFFFE` | 0 | 1 | 1 | 0 | `0x293` |
| 127 + 1, 8 bits | `0x80` | 0 | 0 | 1 | 1 | `0xA92` |

### Zero Flag

Subtracting 25 from itself gives zero, so ZF becomes 1.

![09 — RAX is zero and ZF is set](docs/screenshots/09_zf.png)

### Carry and Sign Flags

An unsigned value of 3 is smaller than 5, so the subtraction needs a borrow and CF becomes 1. AX contains `0xFFFE`. This means 65534 as an unsigned 16-bit number or −2 as a signed 16-bit number. Its highest bit is 1, so SF is set. The value −2 fits in a signed 16-bit register, so OF stays 0.

![10 — CF and SF after subtraction](docs/screenshots/10_cf_sf.png)

### Overflow Flag

The largest signed 8-bit number is 127. Adding 1 gives the bit pattern `10000000`, which means −128 as a signed byte. OF becomes 1 because +128 is outside the signed range. CF stays 0 because 128 fits in the unsigned range from 0 to 255.

SASM shows RAX = `0xFF80`. The operation only changed AL to `0x80`. AH still contains `0xFF` from the previous experiment.

![11 — Signed overflow in AL](docs/screenshots/11_of.png)

## E. Bitwise Operations

The program loads `bit_a` into AL before each operation. Bit positions start at 0 on the right.

| Operation | Operand A | Operand B | Result | Binary result | Screenshot |
|---|---|---|---|---|---|
| AND | `0x3C` = `00111100` | `0x0F` = `00001111` | `0x0C` | `00001100` | [12 — AND](docs/screenshots/12_and.png) |
| OR | `0x3C` = `00111100` | `0x0F` = `00001111` | `0x3F` | `00111111` | [13 — OR](docs/screenshots/13_or.png) |
| XOR | `0x3C` = `00111100` | `0x0F` = `00001111` | `0x33` | `00110011` | [14 — XOR](docs/screenshots/14_xor.png) |
| NOT | `0x3C` = `00111100` | — | `0xC3` | `11000011` | [15 — NOT](docs/screenshots/15_not.png) |

- **AND** keeps a 1 when both input bits are 1. Only bits 2 and 3 remain set.
- **OR** sets a bit when at least one input bit is 1. Bits 0 to 5 are set.
- **XOR** sets a bit when the input bits are different. They differ at positions 0, 1, 4 and 5.
- **NOT** changes each 0 to 1 and each 1 to 0. It uses only one operand.

AND, OR and XOR clear CF and OF and update ZF and SF from the result. The x86 instruction set defines NOT as a bit inversion that leaves the flags unchanged. The screenshots show EFLAGS = `0x206` after both XOR and NOT. Even though the highest bit of `0xC3` is 1, SF keeps its previous value of 0.

The program stores the four bytes in `and_result`, `or_result`, `xor_result` and `not_result`.

## F. Instructions to Compile and Run

1. Open SASM and select NASM in 64-bit mode. Use GDB for debugging. Make sure SASM can find `io64.inc`.
2. Open [src/register_analyzer.asm](src/register_analyzer.asm). The screenshots show the working filename `numeric_inspector.asm`.
3. Build the program and check the build log for errors. Run it normally to check that it finishes.
4. To inspect the results, set breakpoints and start debugging. Open the Registers and Memory windows.
5. Step through the register instructions. For memory access, add the six variable names from section C to the Memory window.
6. For each flag or bitwise experiment, stop on the `mov` instruction that saves the result. Read the register and flags, then take one more step to write the value to memory.
7. After the final store, check the four result bytes in memory and continue to the end of the program.

## G. Reflection

At first, I found it hard to read the full RAX value when the program only changed AL. For example, I expected to see `0x80` after adding 1 to 127, but SASM showed `0xFF80`. Looking at the last two hex digits helped me understand which part of the register changed. I also learned why the same subtraction can tell me about both a borrow and the sign of a result.

The array experiment helped me understand how an index becomes a memory address. I could reach the same value, 30, with two different address calculations. I also learned to check flags before another operation changes them. In a real program, I could use AND to check a setting, OR to turn it on and XOR to switch it on or off.
