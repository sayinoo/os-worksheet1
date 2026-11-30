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
        mov     eax, msg1           ; point at "Enter a number: "
        call    print_string        ; print it
        call    read_int            ; wait for a number -> it lands in eax
        mov     [integer1], eax     ; keep a copy in the box

        cmp     eax, 50             ; compare the number with 50
        jle     bad                 ; 50 or less? turn to page "bad"
        cmp     eax, 100            ; (1) compare with the top limit
        jge     bad                 ; (2) that number or more? turn to page "bad"

        mov     ecx, eax            ; counter = the number
again:                              ; page "again" = start of the loop
        push    ecx                 ; keep the counter safe (print can wreck ecx)
        mov     eax, welcome        ; (3) point at the welcome text
        call    print_string        ; print it
        pop     ecx                 ; get the counter back
        dec     ecx                 ; counter = counter - 1
        jnz     again               ; (4) not zero yet? turn back to the loop page
        jmp     done                ; finished: skip over the error

bad:                                ; page "bad"
        mov     eax, error          ; (5) point at the error text
        call    print_string        ; print it
done:                               ; page "done": both paths end up here
        popa
        mov     eax, 0
        ret
