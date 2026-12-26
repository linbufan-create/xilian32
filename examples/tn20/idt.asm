; XL33 programmable IDTR: exhaustive CD imm8, nested traps and fault cases.
bits 32
org 0x2000
%ifndef CASE
%define CASE 0
%endif
%define TABLE 0x12345
%macro emit 1
    mov edx,0x3f8
    mov al,%1
    out dx,al
    mov al,13
    out dx,al
    mov al,10
    out dx,al
%endmacro
    in al,0x9a
    cmp al,1
    jne fail
    sidt [saved]
    cmp word [saved],0x407
    jne fail
    cmp dword [saved+2],0
    jne fail
    mov edi,esp
    mov ebx,desc-3
    lidt [ebx+3]
%if CASE == 0
    mov ebx,saved
    sidt [ebx]
    cmp word [saved],2047
    jne fail
    cmp dword [saved+2],TABLE
    jne fail
    xor ecx,ecx
next_gate:
    mov dword [TABLE+ecx*8],0x80000+handler
    mov dword [TABLE+ecx*8+4],0x8e00
    mov [invoke+1],cl
    xor eax,eax
    cmp eax,eax
    stc
invoke:
    int 0
resume:
    jnc fail
    cmp eax,0x1357
    jne fail
    cmp esp,edi
    jne fail
    mov dword [TABLE+ecx*8+4],0
    inc ecx
    cmp ecx,256
    jne next_gate
    ; Move the table, use exact limit 39, and nest INTO inside INT3.
    mov dword [desc+2],0x40000
    mov word [desc],39
    lidt [desc]
    xor eax,eax
    into
    mov dword [0x40018],0x80000+breakpoint
    mov dword [0x4001c],0x8f00
    mov dword [0x40020],0x80000+overflow
    mov dword [0x40024],0x8e00
    int3
    cmp eax,0x12345678
    jne fail
    cmp esp,edi
    jne fail
    emit 'D'
    hlt
handler:
    cmp dword [esp],resume
    jne fail
    cmp dword [esp+4],8
    jne fail
    cmp dword [esp+8],0x47
    jne fail
    mov eax,0x1357
    iretd
breakpoint:
    mov eax,0x7fffffff
    add eax,1
    into
    jno fail
    iretd
overflow:
    xor eax,eax
    mov eax,0x12345678
    iretd
%else
    mov dword [0x7ffffc],0xcafe5678
    mov dword [TABLE+2040],0x80000+wrong
    mov dword [TABLE+2044],0x8e00
    emit 'N'
%if CASE == 1
    mov word [desc],2046
    lidt [desc]
    int 0xff
%elif CASE == 2
    mov dword [desc+2],0x7ff801
    lidt [desc]
    int 0xff
%elif CASE == 3
    mov dword [desc+2],0xfffffc00
    mov dword [0],0x80000+wrong
    mov dword [4],0x8e00
    lidt [desc]
    int 0x80
%elif CASE == 4
    lidt [0x7ffffb]
%elif CASE == 5
    sidt [0x7ffffb]
%elif CASE == 6
    mov dword [TABLE+2044],0x8c00
    int 0xff
%elif CASE == 7
    mov dword [TABLE+2040],0x100000+wrong
    int 0xff
%elif CASE == 8
    db 0x0f,0x01,0xd8
%elif CASE == 9
    o16 lidt [desc]
%endif
wrong:
    hlt
%endif
fail:
    ud2
desc: dw 2047
      dd TABLE
saved: times 6 db 0
