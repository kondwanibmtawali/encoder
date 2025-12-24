# Interactive Offset-Based Encryptor (x86-64 Assembly)

This repository contains an **interactive offset-based text encryptor** written in **x86-64 assembly language** (GAS syntax) for Linux.

The program allows the user to:
- Enter an integer offset value
- Input up to 5 lines of text (each up to 255 characters)
- Displays the original lines
- Encrypts each line using a custom Caesar-style cipher with wrapping and case-flipping
- Prints the encrypted versions

## Encryption Details

For each printable ASCII character (32–126):
1. The offset (user-provided integer) is added to the character's ASCII value.
2. The result is masked and wrapped within the printable range (32–126):
   - If the value exceeds 126, it wraps around by subtracting 95 (127 → 32, 128 → 33, etc.).
3. If the original character was alphabetic, its case is flipped (uppercase ↔ lowercase) using XOR with 0x20.
4. Non-printable or non-alphabetic characters outside 32–126 are left unchanged.

This creates a reversible (with the negative offset) but non-standard Caesar cipher with added case toggling.

## Features

- Interactive input via `printf` and `fgets`
- Supports up to 5 input lines
- Input ends early on blank line or after 5 lines
- Clean separation of input, display, and encryption phases
- Uses bit masking and conditional wrapping for safe ASCII range handling
- Case conversion via efficient XOR trick
- Written in pure 64-bit assembly (no C library dependencies beyond libc)

## File

- `encoder.s` – Main source code (GNU Assembler syntax)

## How to Build and Run (Linux)

### Requirements
- GCC and binutils (standard on most Linux distributions)
- NASM is **not** needed — this uses GAS (GNU Assembler) syntax

### Compile and Link

```bash
gcc -no-pie encoder.s -o encoder
