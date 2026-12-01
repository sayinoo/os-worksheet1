%include "asm_io.inc"

segment .data
        msg     db      "Sum of 1 to 100 is: ", 0

segment .bss
        array   resd    100

segment .text
        global asm_main
asm_main:
        pusha

        ; ---- loop 1: fill the boxes with 1..100 ----
        mov     ecx, 0
fill:
        mov     eax, ecx
        inc     eax
        mov     [array + ecx*4], eax
        inc     ecx
        cmp     ecx, 100
        jl      fill


        mov     ecx, 0
        mov     ebx, 0
sum:
        add     ebx, [array + ecx*4]
        inc     ecx
        cmp     ecx, 100
        jl      sum


        mov     eax, msg
        call    print_string
        mov     eax, ebx
        call    print_int
        call    print_nl

        popa
        mov     eax, 0
        ret
