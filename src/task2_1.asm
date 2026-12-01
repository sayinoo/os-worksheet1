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
        mov     eax, msg1
        call    print_string
        call    read_int
        mov     [integer1], eax

        cmp     eax, 50
        jle     bad
        cmp     eax, 100
        jge     bad

        mov     ecx, eax
again:
        push    ecx
        mov     eax, welcome
        call    print_string
        pop     ecx
        dec     ecx
        jnz     again
        jmp     done

bad:
        mov     eax, error
        call    print_string
done:
        popa
        mov     eax, 0
        ret
