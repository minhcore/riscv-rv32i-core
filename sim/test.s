.option norvc
.section .text
.globl _start

_start:
	addi x1, x0, 11
	addi x2, x0, 11
	beq x1, x2, TEST
	addi x3, x0, -100
	addi x4, x0, -25
TEST:
	add x5, x1, x2
LOOP:
	jal x0, LOOP
