%include "asm_io.inc"

segment .data
        msg1    db      "Enter a number: ", 0
	welcome db      "Welcome to the program", 10, 0
	error db        "Error. Number should be betweek 50 and 100", 10, 0
segment .bss
        integer1        resd    1       ; first integer

segment .text
        global asm_main
asm_main:
        pusha

        popa
        mov     eax, 0
        ret
