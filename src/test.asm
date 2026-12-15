section .data
  test_value dq 5

section .bss
  test_copy resq 1

section .text

global main
main:
  mov rbp, rsp
  mov rax, [test_value]
  mov [test_copy], rax
  xor rax, rax
  ret
