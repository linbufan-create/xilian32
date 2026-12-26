; XL33 flat-mode interrupt and return. CASE 0 succeeds, others must fault.
bits 32
org 0x2000
%ifndef CASE
%define CASE 0
%endif
    in al,0x99
    cmp al,0x80
    jne fail
    mov dword [0x400],0x80000+handler
    mov dword [0x404],0x8e00
%if CASE == 0
    mov edi,esp
    mov eax,0x7fffffff
    add eax,1
    int 0x80
resume:
    jno fail
    jns fail
    jnp fail
    jz fail
    jc fail
    cmp esp,edi
    jne fail
    cmp eax,0x12345678
    jne fail
    ; High 16 bits of both handler and return address are significant.
    mov dword [0x400],0x80000
    mov dword [0x404],0x18e00
    mov byte [0x10000],0xcf
    mov dword [0x20000],0x90c380cd
    mov eax,0x20000
    call eax
    cmp esp,edi
    jne fail
    mov edx,0x3f8
    mov al,'I'
    out dx,al
    mov al,13
    out dx,al
    mov al,10
    out dx,al
    hlt
%else
    mov dword [0x7ffffc],0xcafe5678
    mov edx,0x3f8
    mov al,'N'
    out dx,al
    mov al,13
    out dx,al
    mov al,10
    out dx,al
%if CASE == 1
    int 0x81
%elif CASE == 2
    mov dword [0x404],0x0e00
    int 0x80
%elif CASE == 3
    mov esp,11
    int 0x80
%elif CASE == 4
    mov dword [0x404],0x808e00
    int 0x80
%elif CASE == 5
    mov esp,0x7ffff5
    iretd
%elif CASE == 6
    push dword 2
    push dword 0
    push dword unexpected
    iretd
%elif CASE == 7
    db 0x66,0xcd,0x80
%endif
unexpected:
    hlt
%endif
handler:
%if CASE == 0
    cmp dword [esp],resume
    jne fail
    cmp dword [esp+4],8
    jne fail
    ; OF, SF, AF, PF and the reserved bit 1.
    cmp dword [esp+8],0x896
    jne fail
    mov eax,0x12345678
    xor ecx,ecx
    iretd
%else
    hlt
%endif
fail:
    ud2
