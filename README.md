# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations 

## A. Project Overview
This project is a small x86-64 assembly program called "Register Analyzer", written in NASM syntax and built in SASM.

The purpose of the Register and Memory Operations Analyzer is to show how low level CPU components work together during program execution.

Implemented functionality:
- **General-Purpose Register Operations**: Loading values of different sizes (64bit, 16bit, 8bit) and demonstrating the relationship between RAX, EAX, AX, AL.
- **Addressing Modes**: Register, immediate, direct memory, register indirect, based-indexed, and displacement-indexed addressing on a 64bit integer array.
- **Processor Flags**: Observing Zero Flag(ZF), Carry Flag(CF), Sign Flag(SF) and Overflow Flag(OF) using targeted arithmetic instructions.
- **Bitwise Operations**: Performing AND, OR, XOR and NOT operations by AL and storing results in memory.

## B. Register Organization
### General-Purpose Registers
- 64-bit: RAX, RBX, RCX, RDX
- 32-bit: EAX, EBX, ECX, EDX (lower half of the 64bit register)
- 16-bit: AX, BX, CX, DX (lower 16 bits)
- 8-bit: AL, BL, CL, DL 

### Register Relationships

Instruction                  | Expected Effect on RAX
-----------------------------+---------------------------------------------------------
mov rax, 0x123456789ABCDEF0  | 0x123456789ABCDEF0
mov al, 0x55                 | 0x123456789ABCDE55 (low byte is updated only)
mov ax, 0x1122               | 0x123456789ABC1122 (low 16bits are updated)
mov eax, 0xAABBCCDD          | 0x00000000AABBCCDD (upper 32bits are zeroed)

Why writing to EAX clears the upper 32 bits of RAX? This is a built-in CPU rule that avoids slowdowns from mixing old leftover data in the upper half with the new data in the lower half. (It is not like AL and AX, because they keep the upper bits unchanged).

### Special-Purpose Registers

Register | Category                  | Purpose
---------+---------------------------+-------------------------------------------------------------------------
RIP      | Special (Instruction Ptr) | Holds the address of the next instruction; advances after fetch/execution or changes on branches/calls/returns.
RFLAGS   | Special (Flags)           | Status register containing arithmetic, sign, carry, overflow, and system flags.
RSP      | Special (Stack Pointer)   | Points to the current top of the stack.
RBP      | Special (Base Pointer)    | Frame base pointer (mov rbp, rsp is used at entry for debugging).
CS       | Segment                   | Code segment (conceptual; do not modify directly in x86-64 user code).
DS       | Segment                   | Data segment (conceptual).
SS       | Segment                   | Stack segment (conceptual).
ES       | Segment                   | Extra segment (conceptual).

### Screenshots of register values from SASM
![Register at RAX](docs/screenshots/1reg_at_rax.png)
![Register after AL](docs/screenshots/1reg_after_al.png)
![Register after AX](docs/screenshots/1reg_after_ax.png)
![Register after EAX](docs/screenshots/1reg_after_eax.png)

## C. Addressing Modes
Effective memory addresses in x86-64 follow:
**Effective Address = Base + Index * Scale + Displacement**

- Base - starting address, usually in a register (rbx)
- Index - element position, usually in a register too (rcx)
- Scale - size of one element in bytes (8 for dq arrays, so *8)
- Displacement - fixed offset or label address (numbers)

Addressing Mode   | Example from register_analyzer.asm          | How It Works
------------------+-----------------------------------------------+--------------------------------------------------------------
Register          | mov rax, rbx                                  | Copies data from one register to another.
Immediate         | mov rcx, 100 / mov rdx, 0x1234                | Uses a constant number written right in the instruction.
Direct memory     | mov rax, [numbers]                            | Reads directly from the label address (numbers[0] = 10).
Register indirect | lea rbx, [numbers] / mov rax, [rbx]           | Loads the array address into rbx, then reads [rbx] (10).
Based-indexed     | mov rcx, 3 / mov rax, [rbx + rcx*8]           | Adds rbx + 3*8 to read numbers[3] (40).
Displacement+idx  | mov rcx, 1/2/4 / mov rax, [numbers + rcx*8]   | Adds numbers + rcx*8 to read 20, 30, and 50.

### Screenshots demonstrating memory access
![Indirect Addressing](docs/screenshots/2indirect.png)
![Indexed Addressing](docs/screenshots/2indexed.png)
![Second element](docs/screenshots/2element1.png)
![Third element](docs/screenshots/2element2.png)
![Fifth element](docs/screenshots/2element4.png)

## D. Processor Flags
- ZF (Zero Flag) - 1 when the result is 0
- CF (Carry Flag) - 1 on unsigned carry out or borrow
- SF (Sign Flag) - 1 when the most significant bit of the result is 1
- OF (Overflow Flag) - 1 on signed arithmetic overflow

### Experiment Results

| Operation | Expected Result | ZF | CF | SF | OF | .bss Variable |
| --- | --- | --- | --- | --- | --- | --- |
| '25 - 25' ('RAX', 64bit) | '0' | '1' | '0' | '0' | '0' | 'flag_zf' |
| '3 - 5' ('AX', 16bit) | '0xFFFE' ('-2') | '0' | '1' | '1' | '0' | 'flag_cf' |
| '127 + 1' ('AL', 8bit) | '0x80' ('-128') | '0' | '0' | '1' | '1' | 'flag_of' |

- **Signed Overflow** - OF is for signed numbers (positive and negative). It turns on when the answer goes outside the allowed range for that size.
- **Unsigned Carry** - CF is for unsigned numbers (only positive(starting with 0)). It turns on when addition overflows the top or subtraction has to borrow.
- Example: for 8bits the biggest signed number is +127(0x7F), when you add 1, you get 0x80, which in signed math is -128, so OF=1.

### Screenshots of RFLAGS in SASM
![Zero Flag](docs/screenshots/3flag_zf.png)
![Carry Flag](docs/screenshots/3flag_cf.png)
![Overflow Flag](docs/screenshots/3flag_of.png)
![Result of RFLAGS](docs/screenshots/3flag_result.png)

## E. Bitwise Operations
### Results of bitwise operations and their explanation

| Operation | Operand A (hex / bin) | Operand B (hex / bin) | Result (hex / bin) | Role |
| --- | --- | --- | --- | --- |
| 'AND' | '0x3C' ('00111100') | '0x0F' ('00001111') | '0x0C' ('00001100') | Masking (keeps bits set in both operands) |
| 'OR' | '0x3C' ('00111100') | '0x0F' ('00001111') | '0x3F' ('00111111') | Combining (sets bits present in either operand) |
| 'XOR' | '0x3C' ('00111100') | '0x0F' ('00001111') | '0x33' ('00110011') | Difference detection (1 where bits differ) |
| 'NOT' | '0x3C' ('00111100') | — | '0xC3' ('11000011') | Bitwise inversion of all 8 bits |

Why NOT does not modify flags? NOT just flips every bit (0 to 1, 1 to 0) and leaves the CPU flags untouched, because this is how x86 works. AND, OR, and XOR can clear CF and OF to 0, and update result flags like ZF and SF.


### Screenshots demonstrating the resulting register values
![AND Operation](docs/screenshots/4and_result.png)
![OR Operation](docs/screenshots/4or_result.png)
![XOR Operation](docs/screenshots/4xor_result.png)
![NOT Operation](docs/screenshots/4not_result.png)

## F. Instructions to Compile and Run
- Source File: 'register_analyzer.asm'
- Required environment configuration:
    - SASM IDE
    - Assembler: NASM
    - Architecture: x86-64
    - Syntax: Intel
- Steps to open, assemble and run in SASM:
    1. Open SASM and go to "Settings" -> "Build" to choose "NASM" and set mode "x86-64"
    2. Open 'register_analyzer.asm' by "File" -> "Open" (or you can create a new file by "File" -> "Save")
    3. Click "Build" -> "Build and Run" in SASM to assemble
    4. Use "Debug" -> "Step Over" to go through every line, and tick boxes "Show registers" and "Show memory" and inspect them to verify loaded values, operations, results, everything.


## G. Reflection
What stuck with me most in this assignment wasn't the instructions themselves, but how easy it is to mess up a small detail while debugging. Looking at addresses, offsets, and flags in SASM, most bugs just came from using the wrong operand size, messing up LEA, or checking RFLAGS one step too late. The bitwise part was actually the easiest to wrap my head around, since it's just flipping or masking specific bits.
