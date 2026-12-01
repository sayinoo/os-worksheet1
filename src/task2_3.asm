%include "asm_io.inc"

segment .data
        ask_start  db  "Enter start (1-100): ", 0
        ask_end    db  "Enter end (1-100): ", 0
        msg        db  "Sum of range is: ", 0
        bad_msg    db  "Invalid range", 10, 0

segment .bss
        array   resd    100
        start   resd    1
        finish  resd    1

segment .text
        global  asm_main
asm_main:
        pusha

        mov     ecx, 0
fill:
        mov     eax, ecx
        inc     eax
        mov     [array + ecx*4], eax
        inc     ecx
        cmp     ecx, 100
        jl      fill

        mov     eax, ask_start
        call    print_string
        call    read_int
        mov     [start], eax

        mov     eax, ask_end
        call    print_string
        call    read_int
        mov     [finish], eax

        mov     eax, [start]
        cmp     eax, 1
        jl      bad
        mov     eax, [finish]
        cmp     eax, 100
        jg      bad
        mov     eax, [start]
        cmp     eax, [finish]
        jg      bad

        mov     ebx, 0
        mov     ecx, [start]
        dec     ecx
sum_loop:
        add     ebx, [array + ecx*4]
        inc     ecx
        cmp     ecx, [finish]
        jl      sum_loop

        mov     eax, msg
        call    print_string
        mov     eax, ebx
        call    print_int
        call    print_nl
        jmp     done

bad:
        mov     eax, bad_msg
        call    print_string
done:
        popa
        mov     eax, 0
        ret
