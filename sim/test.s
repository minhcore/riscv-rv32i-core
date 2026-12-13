.option norvc
.section .text
.globl _start

_start:
	addi x1, x0, 5
	add x2, x1, x0
	addi x3, x1, -10
	sub x1, x2, x3
