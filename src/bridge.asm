;
; FILE: bridge.asm
;
; DESCRIPTION:
; FighterVex Linux Bridge. Stands between the engine and the functions of raylib and C.
; Our own functions follow the convention of Windows everywhere. Linux wants the
; arguments in other registers, wants small structures in registers and large
; ones on the stack, and does not keep rsi, rdi and xmm6 to xmm15.
;
; Every bridge loads the function and a shape, and jumps to Bridge_Enter. The
; shape puts the arguments into place and calls the function.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern DrawCircleV
extern DrawRing
extern DrawTextEx
extern DrawTexturePro
extern Fade
extern GetMouseDelta
extern glad_glGetString

TEXTURE_BYTES                 equ 24                            ; size of a picture on the card, on the stack
IMAGE_BYTES                   equ 24                            ; size of a picture
WAVE_BYTES                    equ 24                            ; size of a wave
SOUND_BYTES                   equ 40                            ; size of a sound
FONT_BYTES                    equ 48                            ; size of letters
MUSIC_BYTES                   equ 56                            ; size of music
SAVED_BYTES                   equ 176                           ; room for the registers that Windows keeps
SAVED_RSI                     equ -8                            ; place of rsi, from rbp
SAVED_RDI                     equ -16                           ; place of rdi, from rbp
SAVED_FLOATS                  equ -176                          ; place of xmm6 to xmm15, from rbp
ARGUMENT_5                    equ 48                            ; place of argument 5, from rbp
ARGUMENT_6                    equ 56                            ; place of argument 6, from rbp
ARGUMENT_7                    equ 64                            ; place of argument 7, from rbp
ARGUMENT_9                    equ 80                            ; place of argument 9, from rbp

; Makes a bridge for numbers alone.
%macro PLAIN_CALL 1
extern %1
global Linux_%1
Linux_%1:
  lea       r11, [%1]                                           ; load the function
  lea       r10, [Bridge_Plain]                                 ; load the shape
  jmp       Bridge_Enter                                        ; go over the bridge
%endmacro

; Makes a bridge for a structure first.
%macro STRUCT_CALL 2
extern %1
global Linux_%1
Linux_%1:
  lea       r11, [%1]                                           ; load the function
  mov       eax, %2                                             ; load size of the structure
  lea       r10, [Bridge_Struct]                                ; load the shape
  jmp       Bridge_Enter                                        ; go over the bridge
%endmacro

; Makes a bridge for a structure as the result.
%macro RESULT_CALL 2
extern %1
global Linux_%1
Linux_%1:
  lea       r11, [%1]                                           ; load the function
  mov       eax, %2                                             ; load size of the structure
  lea       r10, [Bridge_Result]                                ; load the shape
  jmp       Bridge_Enter                                        ; go over the bridge
%endmacro

; Written out below.
%macro OWN_CALL 1
%endmacro

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

%include "calls.inc"

;
; @brief   Saves what Windows keeps, and goes on with the shape.
;
; @details rbp stays at the frame, so a shape may take as much stack as it needs.
;
; @param   r10  shape
; @param   r11  function
; @param   eax  size of a structure, if there is one
; @retval  None
;
Bridge_Enter:
.Bridge_Enter_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; keep the frame
  sub       rsp, SAVED_BYTES                                    ; reserve space on the stack
  mov       [rbp+SAVED_RSI], rsi                                ; save rsi
  mov       [rbp+SAVED_RDI], rdi                                ; save rdi
  movaps    [rbp+SAVED_FLOATS+0], xmm6                          ; save xmm6
  movaps    [rbp+SAVED_FLOATS+16], xmm7                         ; save xmm7
  movaps    [rbp+SAVED_FLOATS+32], xmm8                         ; save xmm8
  movaps    [rbp+SAVED_FLOATS+48], xmm9                         ; save xmm9
  movaps    [rbp+SAVED_FLOATS+64], xmm10                        ; save xmm10
  movaps    [rbp+SAVED_FLOATS+80], xmm11                        ; save xmm11
  movaps    [rbp+SAVED_FLOATS+96], xmm12                        ; save xmm12
  movaps    [rbp+SAVED_FLOATS+112], xmm13                       ; save xmm13
  movaps    [rbp+SAVED_FLOATS+128], xmm14                       ; save xmm14
  movaps    [rbp+SAVED_FLOATS+144], xmm15                       ; save xmm15
.Bridge_Enter_Go:
  jmp       r10                                                 ; go on with the shape

;
; @brief   Restores what Windows keeps, and returns to the engine.
;
; @details The result stays in rax or xmm0, both conventions agree on that.
;
; @param   None
; @retval  rax or xmm0, the result of the function
;
Bridge_Leave:
.Bridge_Leave_Restore:
  movaps    xmm6, [rbp+SAVED_FLOATS+0]                          ; restore xmm6
  movaps    xmm7, [rbp+SAVED_FLOATS+16]                         ; restore xmm7
  movaps    xmm8, [rbp+SAVED_FLOATS+32]                         ; restore xmm8
  movaps    xmm9, [rbp+SAVED_FLOATS+48]                         ; restore xmm9
  movaps    xmm10, [rbp+SAVED_FLOATS+64]                        ; restore xmm10
  movaps    xmm11, [rbp+SAVED_FLOATS+80]                        ; restore xmm11
  movaps    xmm12, [rbp+SAVED_FLOATS+96]                        ; restore xmm12
  movaps    xmm13, [rbp+SAVED_FLOATS+112]                       ; restore xmm13
  movaps    xmm14, [rbp+SAVED_FLOATS+128]                       ; restore xmm14
  movaps    xmm15, [rbp+SAVED_FLOATS+144]                       ; restore xmm15
  mov       rsi, [rbp+SAVED_RSI]                                ; restore rsi
  mov       rdi, [rbp+SAVED_RDI]                                ; restore rdi
.Bridge_Leave_Pop_Registers:
  mov       rsp, rbp                                            ; release the stack
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Moves up to ten numbers, or up to four floats.
;
; @details Floats already are where Linux wants them. Arguments 7 to 10 go on the stack.
;
; @param   r11  function
; @retval  rax or xmm0, the result of the function
;
Bridge_Plain:
.Bridge_Plain_Stack:
  sub       rsp, 32                                             ; reserve space on the stack
  movups    xmm4, [rbp+ARGUMENT_7]                              ; load arguments 7 and 8
  movups    [rsp], xmm4                                         ; store them
  movups    xmm4, [rbp+ARGUMENT_9]                              ; load arguments 9 and 10
  movups    [rsp+16], xmm4                                      ; store them
.Bridge_Plain_Registers:
  mov       rdi, rcx                                            ; move argument 1
  mov       rsi, rdx                                            ; move argument 2
  mov       rdx, r8                                             ; move argument 3
  mov       rcx, r9                                             ; move argument 4
  mov       r8, [rbp+ARGUMENT_5]                                ; load argument 5
  mov       r9, [rbp+ARGUMENT_6]                                ; load argument 6
  xor       eax, eax                                            ; load no floats for functions with a free number of arguments
  call      r11                                                 ; call the function
.Bridge_Plain_Return:
  jmp       Bridge_Leave                                        ; go back

;
; @brief   Copies a structure to the stack.
;
; @details One more number and one more float may follow it.
;
; @param   rcx  address of the structure
; @param   rdx  argument 2, a number
; @param   xmm1 argument 2, a float
; @param   eax  size of the structure
; @param   r11  function
; @retval  rax, the result of the function
;
Bridge_Struct:
.Bridge_Struct_Copy:
  sub       rsp, 64                                             ; reserve space on the stack
  mov       rsi, rcx                                            ; load the structure
  mov       rdi, rsp                                            ; load the place
  mov       ecx, eax                                            ; load its size
  shr       ecx, 3                                              ; count steps of 8 bytes
  rep       movsq                                               ; copy it
.Bridge_Struct_Registers:
  mov       rdi, rdx                                            ; move the number
  movaps    xmm0, xmm1                                          ; move the float
  call      r11                                                 ; call the function
.Bridge_Struct_Return:
  jmp       Bridge_Leave                                        ; go back

;
; @brief   Copies a structure to the stack, for a structure as the result.
;
; @details Both conventions give the place of the result as the first argument.
;
; @param   rcx  place of the result
; @param   rdx  address of the structure
; @param   eax  size of the structure
; @param   r11  function
; @retval  rax, place of the result
;
Bridge_Result:
.Bridge_Result_Copy:
  mov       r8, rcx                                             ; keep place of the result
  mov       rcx, rdx                                            ; load the structure
  sub       rsp, 64                                             ; reserve space on the stack
  mov       rsi, rcx                                            ; load the structure
  mov       rdi, rsp                                            ; load the place
  mov       ecx, eax                                            ; load its size
  shr       ecx, 3                                              ; count steps of 8 bytes
  rep       movsq                                               ; copy it
.Bridge_Result_Registers:
  mov       rdi, r8                                             ; load place of the result
  call      r11                                                 ; call the function
.Bridge_Result_Return:
  jmp       Bridge_Leave                                        ; go back

;
; @brief   Bridge of DrawCircleV.
;
; @details A pair of floats comes in a number register.
;
; @param   rcx  middle, two floats
; @param   xmm1 radius
; @param   r8d  color
; @retval  None
;
global Linux_DrawCircleV
Linux_DrawCircleV:
.Linux_DrawCircleV_Start:
  lea       r10, [.Linux_DrawCircleV_Shape]                     ; load the shape
  jmp       Bridge_Enter                                        ; go over the bridge
.Linux_DrawCircleV_Shape:
  movq      xmm0, rcx                                           ; move the middle
  mov       edi, r8d                                            ; move the color
  call      DrawCircleV                                         ; draw it
.Linux_DrawCircleV_Return:
  jmp       Bridge_Leave                                        ; go back

;
; @brief   Bridge of DrawRing.
;
; @details The last three arguments come on the stack.
;
; @param   rcx  middle, two floats
; @param   xmm1 inner radius
; @param   xmm2 outer radius
; @param   xmm3 angle of the start
; @param   arg5 angle of the end
; @param   arg6 number of pieces
; @param   arg7 color
; @retval  None
;
global Linux_DrawRing
Linux_DrawRing:
.Linux_DrawRing_Start:
  lea       r10, [.Linux_DrawRing_Shape]                        ; load the shape
  jmp       Bridge_Enter                                        ; go over the bridge
.Linux_DrawRing_Shape:
  movq      xmm0, rcx                                           ; move the middle
  movss     xmm4, [rbp+ARGUMENT_5]                              ; load angle of the end
  mov       edi, [rbp+ARGUMENT_6]                               ; load number of pieces
  mov       esi, [rbp+ARGUMENT_7]                               ; load the color
  call      DrawRing                                            ; draw it
.Linux_DrawRing_Return:
  jmp       Bridge_Leave                                        ; go back

;
; @brief   Bridge of DrawTextEx.
;
; @details The letters go on the stack.
;
; @param   rcx  address of the letters
; @param   rdx  text
; @param   r8   place, two floats
; @param   xmm3 size
; @param   arg5 space between two letters
; @param   arg6 color
; @retval  None
;
global Linux_DrawTextEx
Linux_DrawTextEx:
.Linux_DrawTextEx_Start:
  lea       r10, [.Linux_DrawTextEx_Shape]                      ; load the shape
  jmp       Bridge_Enter                                        ; go over the bridge
.Linux_DrawTextEx_Shape:
  mov       eax, FONT_BYTES                                     ; load size of the letters
  sub       rsp, 64                                             ; reserve space on the stack
  mov       rsi, rcx                                            ; load the structure
  mov       rdi, rsp                                            ; load the place
  mov       ecx, eax                                            ; load its size
  shr       ecx, 3                                              ; count steps of 8 bytes
  rep       movsq                                               ; copy it
  mov       rdi, rdx                                            ; move the text
  movq      xmm0, r8                                            ; move the place
  movaps    xmm1, xmm3                                          ; move the size
  movss     xmm2, [rbp+ARGUMENT_5]                              ; load the space
  mov       esi, [rbp+ARGUMENT_6]                               ; load the color
  call      DrawTextEx                                          ; draw it
.Linux_DrawTextEx_Return:
  jmp       Bridge_Leave                                        ; go back

;
; @brief   Bridge of DrawTexturePro.
;
; @details A rectangle goes into two registers, two floats in each.
;
; @param   rcx  address of the picture
; @param   rdx  address of the part to draw
; @param   r8   address of the place
; @param   r9   middle of the turn, two floats
; @param   arg5 angle
; @param   arg6 color
; @retval  None
;
global Linux_DrawTexturePro
Linux_DrawTexturePro:
.Linux_DrawTexturePro_Start:
  lea       r10, [.Linux_DrawTexturePro_Shape]                  ; load the shape
  jmp       Bridge_Enter                                        ; go over the bridge
.Linux_DrawTexturePro_Shape:
  mov       eax, TEXTURE_BYTES                                  ; load size of the picture
  sub       rsp, 64                                             ; reserve space on the stack
  mov       rsi, rcx                                            ; load the structure
  mov       rdi, rsp                                            ; load the place
  mov       ecx, eax                                            ; load its size
  shr       ecx, 3                                              ; count steps of 8 bytes
  rep       movsq                                               ; copy it
  movq      xmm0, [rdx]                                         ; load corner of the part
  movq      xmm1, [rdx+8]                                       ; load its size
  movq      xmm2, [r8]                                          ; load corner of the place
  movq      xmm3, [r8+8]                                        ; load its size
  movq      xmm4, r9                                            ; move middle of the turn
  movss     xmm5, [rbp+ARGUMENT_5]                              ; load the angle
  mov       edi, [rbp+ARGUMENT_6]                               ; load the color
  call      DrawTexturePro                                      ; draw it
.Linux_DrawTexturePro_Return:
  jmp       Bridge_Leave                                        ; go back

;
; @brief   Bridge of Fade.
;
; @details The float is the second argument for Windows, but the first float for Linux.
;
; @param   ecx  color
; @param   xmm1 how much of it stays
; @retval  eax  the new color
;
global Linux_Fade
Linux_Fade:
.Linux_Fade_Start:
  lea       r10, [.Linux_Fade_Shape]                            ; load the shape
  jmp       Bridge_Enter                                        ; go over the bridge
.Linux_Fade_Shape:
  mov       edi, ecx                                            ; move the color
  movaps    xmm0, xmm1                                          ; move the amount
  call      Fade                                                ; make the color
.Linux_Fade_Return:
  jmp       Bridge_Leave                                        ; go back

;
; @brief   Bridge of GetMouseDelta.
;
; @details Windows gives a pair of floats back in a number register.
;
; @param   None
; @retval  rax  way of the mouse, two floats
;
global Linux_GetMouseDelta
Linux_GetMouseDelta:
.Linux_GetMouseDelta_Start:
  lea       r10, [.Linux_GetMouseDelta_Shape]                   ; load the shape
  jmp       Bridge_Enter                                        ; go over the bridge
.Linux_GetMouseDelta_Shape:
  call      GetMouseDelta                                       ; get the way
  movq      rax, xmm0                                           ; move it
.Linux_GetMouseDelta_Return:
  jmp       Bridge_Leave                                        ; go back

;
; @brief   Asks the graphics card for a text.
;
; @details OpenGL gives the address of this function when the window opens.
;
; @param   ecx  number of the text
; @retval  rax  the text
;
Get_String:
.Get_String_Start:
  mov       r11, [glad_glGetString]                             ; load the function
  lea       r10, [Bridge_Plain]                                 ; load the shape
  jmp       Bridge_Enter                                        ; go over the bridge

;
; Data.
; The .data section holds data that starts with a value.
;
section .data                                                   ; data section

global Linux_glad_glGetString
  align     8                                                   ; addresses need multiples of 8
Linux_glad_glGetString:
  dq        Get_String                                          ; the engine calls OpenGL through this address
