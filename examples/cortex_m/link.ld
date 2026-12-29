/* QEMU mps2-an386 (Cortex-M4): 4 MiB code memory at 0, 4 MiB RAM at 0x20000000. */
MEMORY {
    FLASH (rx) : ORIGIN = 0x00000000, LENGTH = 4M
    RAM  (rwx) : ORIGIN = 0x20000000, LENGTH = 4M
}
STACK_SIZE = 16K;
ENTRY(Reset_Handler)

SECTIONS {
    .text : { KEEP(*(.vectors)) *(.text*) *(.rodata*) } > FLASH

    .data : ALIGN(8) { __data_start = .; *(.data*) . = ALIGN(4); __data_end = .; } > RAM AT > FLASH
    __data_load = LOADADDR(.data);

    /* The one thread's thread-locals. */
    .tdata : ALIGN(16) { __tdata_start = .; *(.tdata*) . = ALIGN(4); __tdata_end = .; } > RAM AT > FLASH
    __tdata_load = LOADADDR(.tdata);
    .tbss (NOLOAD) : { *(.tbss*) . = ALIGN(4); } > RAM
    .tbss_space (NOLOAD) : { . += SIZEOF(.tbss); } > RAM
    __tbss_start = ADDR(.tbss);
    __tbss_end = ADDR(.tbss) + SIZEOF(.tbss);
    __tls_tp = ADDR(.tdata) - MAX(8, MAX(ALIGNOF(.tdata), ALIGNOF(.tbss)));

    .bss (NOLOAD) : ALIGN(8) { __bss_start = .; *(.bss*) *(COMMON) . = ALIGN(4); __bss_end = .; } > RAM

    __stack_top = ORIGIN(RAM) + LENGTH(RAM);
    __heap_base = ALIGN(__bss_end, 16);
    __heap_limit = __stack_top - STACK_SIZE;

    /DISCARD/ : { *(.ARM.exidx*) *(.ARM.extab*) }
}
ASSERT(__heap_base < __heap_limit, "no RAM left for the heap")
