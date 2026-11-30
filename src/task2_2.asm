%include "asm_io.inc"

segment .data
        msg     db      "Sum of 1 to 100 is: ", 0

segment .bss
        array   resd    100             ; 100 empty boxes in a row

segment .text
        global asm_main
asm_main:
        pusha

        ; ---- loop 1: fill the boxes with 1..100 ----
        mov     ecx, 0                  ; box number = 0
fill:
        mov     eax, ecx                ; value = box number...
        inc     eax                     ; ...plus 1  (box 0 holds 1, box 99 holds 100)
        mov     [array + ecx*4], eax    ; put the value in box number ecx
        inc     ecx                     ; next box
        cmp     ecx, 100                ; (1) have we done all the boxes?
        jl      fill                    ; not yet? go round again

        ; ---- loop 2: add them all up ----
        mov     ecx, 0                  ; back to box 0
        mov     ebx, 0                  ; total = 0
sum:
        add     ebx, [array + ecx*4]    ; total = total + what's in box ecx
        inc     ecx                     ; next box
        cmp     ecx, 100                ; done all 100?
        jl      sum                     ; (2)(3) not yet? go back to the adding loop

        ; ---- print the answer ----
        mov     eax, msg
        call    print_string
        mov     eax, ebx                ; (4) the total is in which register?
        call    print_int
        call    print_nl

        popa
        mov     eax, 0
        ret
