; CpS 230 Lab 7: Alice B. College-Student (acoll555)
;---------------------------------------------------
; micro-printf ("uprintf") function implementation.
;---------------------------------------------------
bits 64
default rel

; This is the only libc function we use
extern putchar

; Our helpers are written in C (also using only putchar)
extern uprintf_puts
extern uprintf_putxMHKJNLIOU89O7Y6T7RT5R
extern uprintf_putu
extern uprintf_putd
extern uprintf_putb

section .text

global uprintf
; void uprintf(const char *fmt, ...)
; Supported format specifiers:
;	%s := 64-bit pointer to NUL-terminated ASCII string to print
;	%c := 64-bit DWORD containing ASCII char code to print [can just use putchar!]
;	%x := 64-bit DWORD to print in [unsigned] hexadecimal]
;	%u := 64-bit DWORD to print in [unsigned] decimal
;	%d := 64-bit DWORD to print in [signed] decimal
;	%b := 64-bit DWORD to print in [unsigned] binary
uprintf:
	; "reposition" return address to be _after_ we have pushed all the register-integer arguments
	pop	rax		; pop return-addres into volatile register for later repositioning
	push	r9		; save argument 6 [RBP+0x38]; stack arguments start at [RBP+0x40]
	push	r8		; save argument 5 [RBP+0x30]
	push	rcx		; save argument 4 [RBP+0x28]
	push	rdx		; save argument 3 [RBP+0x20]
	push	rsi		; save argument 2 [RBP+0x18]
	push	rdi		; save argument 1 [RBP+0x10]
	push	rax		; putting return-address back on stack	 [RBP+0x08]
	push	rbp		; save FP
	mov	rbp, rsp	; set FP
	push	r12		; save r12 for next arg
	push	rbx		; save RBP (for use as next-char pointer) [RBP-0x08]

	; set up non-volatile registers as key "locals"
	mov	rbx, rdi	; rbx -> next character of format string
	lea r12,[rbp + 0x18]
	
	; For each char in <fmt>
	xor	eax, eax	; zero out EAX/RAX
.fmtLoop:
	mov	al, byte [rbx]	; al = fmt[rbx]
	inc	rbx		; ++rbx

	cmp	al, 0		; if char was NUL...
	je	.breakOut	; ...break out of the loop

	cmp	al, '%'		; check if the character is '%'
    je	.checkmodifier		; if not, print the character
	

    jmp	.putc		; if not, print the character

.checkmodifier:
	mov	al, byte [rbx]	
	
	inc	rbx		; ++rbx

	cmp al,'%'
	je .putc

	cmp	al, 'c'	; check if the character is 'c'
	jne .check_s
	mov al,[r12]
    je	.putc		; if not, print the character

.check_s:
	cmp al, 's'
	jne .checkhex
	mov rdi,[r12]
	call uprintf_puts
	add r12, 8
	jmp .fmtLoop

.checkhex:
	cmp al, 'x'
	jne .usig_binary
	mov rdi,[r12]
	call uprintf_putx
	add r12, 8
	jmp .fmtLoop

.usig_binary:
	cmp al,'b'
	jne .usig_decimal
	mov rdi,[r12]
	call uprintf_putb
	add r12, 8
	jmp .fmtLoop

.usig_decimal:
	cmp al,'u'
	jne .sig_decimal
	mov rdi,[r12]
	call uprintf_putu
	add r12, 8
	jmp .fmtLoop

.sig_decimal:
	cmp al,'d'
	jne .putc
	mov rdi,[r12]
	call uprintf_putd
	add r12, 8
	jmp .fmtLoop

	; fall-through to print things out
.putc:	mov	rdi, rax
	call	putchar
	jmp	.fmtLoop	; back to top of loop

.breakOut:
	add	rsp, 8		; re-unalign RSP so we can...
	pop	rbx		; restore saved rbx
	pop	rbp		; restore old FP
	pop	rax		; grab the relocated return address into 
	add	rsp, 40		; skip over the saved register parameters; overwrite the last one with return address
	mov	[rsp], rax	; save the return address back onto the stack in its original slot
	ret			; RETURN!
