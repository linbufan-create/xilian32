; Compact XL33 GS tests. Each guest starts at 2000h and must halt or
; fault at 20F0h. A different IP signals a failed guest-side check.
bits 32
org 0x2000
%ifndef CASE
%define CASE 0
%endif
%macro stage 1
    mov al,(%1) & 255
    out 0xb1,al
    mov al,((%1) >> 8) & 255
    out 0xb2,al
    mov al,((%1) >> 16) & 255
    out 0xb3,al
%endmacro
%macro commit 0
    mov al,1
    out 0xb4,al
%endmacro
%macro select_gs 0
    mov eax,0x33
    mov gs,ax
%endmacro

    ; Runs again after each guest exit without asserting external reset.
    in al,0xb0
    cmp al,0x67
    jne fail
    mov eax,-1
    mov eax,gs
    test eax,eax
    jnz fail
    cmp esp,0x800000
    jne fail
%if CASE == 0
    stage 0x123405
    commit
    select_gs
    mov dword [gs:-4],0x11223344
    cmp dword [0x123401],0x11223344
    jne fail
    stage 0x123415
    mov ecx,-8
    cmp dword [gs:ecx+4],0x11223344
    jne fail
    commit
    mov dword [gs:ecx+4],0x55667788
    cmp dword [0x123411],0x55667788
    jne fail
    mov [gs:3],gs
    xor eax,eax
    mov gs,ax
    mov gs,[0x123418]
    mov eax,gs
    cmp eax,0x33
    jne fail
    push dword [gs:-4]
    pop edx
    cmp edx,0x55667788
    jne fail
    mov eax,0x4753544c
%elif CASE == 1 || CASE == 4
    ; A previous HLT (case 0) or guest fault (case 3) must drop the slot.
    mov eax,0x33
%elif CASE == 2
    stage 0x123405
    commit
    mov eax,0x2b
%elif CASE == 3
    stage 0x7ffffd
    commit
    select_gs
%elif CASE == 5
    ; A null selector is legal. A GS memory access is not.
    xor eax,eax
    mov gs,ax
%elif CASE == 6 || CASE == 7 || CASE == 8 || CASE == 9
    stage 0x123405
    commit
%if CASE != 6
    select_gs
    xor eax,eax
%if CASE == 7
    mov gs,ax
%else
    out 0xb4,al
    mov eax,gs
    test eax,eax
    jnz fail
    mov eax,0x33
%endif
%endif
%elif CASE == 10
    stage 0x800000
    mov al,1
%elif CASE == 11
    stage 0x123405
    commit
    select_gs
    mov eax,0x76540000
    mov ax,gs
    cmp eax,0x76540033
    jne fail
    mov bx,0xfffb
    ; 16-bit address wrap must occur before adding the GS base.
    cmp dword [gs:bx+17],0x55667788
    jne fail
    mov eax,0x12345678
    xchg ah,al
    cmp eax,0x12347856
    jne fail
    xchg ah,al
    mov ebx,0xaabbccdd
    stc
    xchg eax,ebx
    jnc fail
    cmp eax,0xaabbccdd
    jne fail
    cmp ebx,0x12345678
    jne fail
    xchg bh,al
    cmp eax,0xaabbcc56
    jne fail
    cmp ebx,0x1234dd78
    jne fail
    mov ecx,0x1004
    ; GS must not affect LEA or cause a memory read.
    gs lea edx,[ecx+12]
    cmp edx,0x1010
    jne fail
    mov eax,0x4753544c
%else
    %error unsupported case
%endif
    jmp near trigger
fail:
    hlt
    times 0xf0-($-$$) db 0xf4
trigger:
%if CASE == 0 || CASE == 11
    hlt
%elif CASE == 1 || CASE == 2 || CASE == 4 || CASE == 9
    mov gs,ax
%elif CASE == 3
    mov dword [gs:0],0xbad0bad0
%elif CASE == 10
    out 0xb4,al
%else
    mov edx,[gs:0]
%endif
    times 256-($-$$) db 0xf4
