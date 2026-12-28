; UART integration ROM. The peer verifies both serial outputs and sends
; one COM1 byte and a continuous 115200 baud OK response on COM2.
bits 16
org 0
%define COM1 0x3f8
%define COM2 0x2f8

%macro write_reg 2
    mov dx, %1
    mov al, %2
    out dx, al
%endmacro

%macro expect_reg 2
    mov dx, %1
    in al, dx
    cmp al, %2
    jne fail
%endmacro

%macro receive 2
    mov dx, %1+5
%%poll:
    in al, dx
    test al, 0x1e
    jnz fail
    test al, 1
    jz %%poll
    expect_reg %1, %2
%endmacro

start:
    cli
    expect_reg COM2+3, 3
    expect_reg COM2+5, 0x60
    expect_reg COM2+7, 0
    write_reg COM1+7, 0xa5
    write_reg COM2+7, 0x5a
    expect_reg COM1+7, 0xa5
    expect_reg COM2+7, 0x5a
    expect_reg 0x12ff, 0xff
    expect_reg 0x2f7, 0xff
    expect_reg 0x300, 0xff
    write_reg COM2+3, 0x83
    expect_reg COM2, 15
    expect_reg COM2+1, 0
    expect_reg COM1+3, 3
    write_reg COM2+3, 3
    write_reg COM2+2, 7
    expect_reg COM2+2, 0xc1
    expect_reg COM1+2, 1

    write_reg COM1, 0xa6
    write_reg COM2, 0x55
    receive COM1, 0x3c
    receive COM2, 'O'
    receive COM2, 'K'
    receive COM2, 13
    receive COM2, 10
    expect_reg COM2+5, 0x60
    expect_reg COM1+5, 0x60

    ; Change COM2 to 562500 baud without changing COM1.
    write_reg COM2+3, 0x83
    write_reg COM2, 3
    write_reg COM2+3, 3
    write_reg COM2, 0xc3
    write_reg COM1, 0x96
    mov al, 1
    out 0x80, al
.spin:
    jmp short .spin
fail:
    hlt
times 0xfff0-($-$$) db 0x90
    cli
    jmp near start
times 0x10000-($-$$) db 0x90
