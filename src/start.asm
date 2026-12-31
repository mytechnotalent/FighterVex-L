;
; FILE: start.asm
;
; DESCRIPTION:
; FighterVex Linux Start. Linux starts a program here. The start of the engine is the
; same as on Windows, it only waits for its arguments in other registers.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern Linux_main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Starts the engine.
;
; @details Windows gives the first two arguments in ecx and rdx.
;
; @param   edi  number of words
; @param   rsi  address of the words
; @retval  eax  result of the program
;
global main
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve shadow space
  mov       ecx, edi                                            ; move number of words
  mov       rdx, rsi                                            ; move the words
  call      Linux_main                                          ; run the engine
.main_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller
