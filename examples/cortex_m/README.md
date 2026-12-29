# Blood on Cortex-M4

A Blood program running bare metal on a Cortex-M4, checked in the QEMU `mps2-an386` machine.
It has not been tried on a physical board.

## Tools

`clang` and `ld.lld` (LLVM), `qemu-system-arm`, and `arm-none-eabi-gcc` (only for its `libgcc.a`).
On Ubuntu:

```sh
apt install clang lld qemu-system-arm gcc-arm-none-eabi
```

## Build and run

`blood build` stops at LLVM IR for this target, so compile and link it yourself.
From the repository root:

```sh
blood load --stage-only .
repo=$PWD
(cd examples/cortex_m && blood build --dev hello.main --target cortex-m4 --emit ir -o /tmp/hello/out)
cd /tmp/hello/out
flags="--target=thumbv7em-none-eabi -mcpu=cortex-m4 -mthumb -mfloat-abi=soft -ffreestanding -ffunction-sections -fdata-sections -O2"
mkdir -p obj
for f in $(find . -maxdepth 1 -name '*.ll'); do clang -w -c $flags "$f" -o "obj/$(basename "$f" .ll).o"; done
ld.lld --gc-sections -T "$repo/examples/cortex_m/link.ld" obj/*.o \
  "$(arm-none-eabi-gcc -mcpu=cortex-m4 -mthumb -mfloat-abi=soft -print-libgcc-file-name)" -o app.elf
qemu-system-arm -M mps2-an386 -nographic -semihosting-config enable=on,target=native -kernel app.elf
```

Expected output:

```
hello from Blood on Cortex-M4
sum of squares 1..10 = 385, average 38
```

## What to change for a real board

- `link.ld`: flash and RAM addresses and sizes, stack size. The heap is whatever RAM is left.
- `hello.blood`: the UART registers. They are those of the `mps2-an386` UART0.
- Exit and fault messages use semihosting, which needs a debugger or emulator attached.

## Limits

- Only `cortex-m4` (soft float). No STM32, ESP32 or AVR targets yet.
- No interrupt handlers. All fault vectors stop the program.
- 64-bit atomics mask interrupts, so they are only correct on a single core.
- Structs cannot be passed by value to C functions.
- `@target(os="wasm")` also matches this target.
