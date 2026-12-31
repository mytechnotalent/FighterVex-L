;
; FILE: platform.asm
;
; DESCRIPTION:
; FighterVex Linux Part. Everything that only Linux has: the icon of the window, the
; full screen, and packets to other computers. No other file of the engine calls
; the system for these. It also tells if a debugger is watching the program.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 31, 2026
;

default rel                                                     ; addresses are relative to rip

extern __errno_location
extern bind
extern close
extern freeaddrinfo
extern getaddrinfo
extern GetCurrentMonitor
extern GetMonitorHeight
extern GetMonitorWidth
extern getrandom
extern glfwGetCurrentContext
extern glfwGetMonitors
extern glfwGetWindowPos
extern glfwGetWindowSize
extern glfwSetWindowAttrib
extern glfwSetWindowMonitor
extern ioctl
extern LoadImageFromMemory
extern recvfrom
extern sendto
extern SetWindowIcon
extern socket
extern UnloadImage

AF_INET                       equ 2                             ; usual addresses of the internet
SOCK_DGRAM                    equ 2                             ; single packets
IPPROTO_UDP                   equ 17                            ; UDP
FIONBIO                       equ 0x5421                        ; command that switches waiting
EAGAIN                        equ 11                            ; error: no packet waits
ADDRESS_BYTES                 equ 16                            ; size of an address
GLFW_AUTO_ICONIFY             equ 0x20006                       ; makes a full screen small when another window is used
GLFW_DONT_CARE                equ -1                            ; any number of pictures per second
INFO_ADDRESS                  equ 24                            ; place of the address in a found entry
SYS_READ                      equ 0                             ; number of the read system call
SYS_CLOSE                     equ 3                             ; number of the close system call
SYS_OPENAT                    equ 257                           ; number of the openat system call
AT_FDCWD                      equ -100                          ; open names from the working folder
STATUS_BYTES                  equ 1024                          ; room for the top of the status file
TRACER_LETTERS                equ 10                            ; letters of the tracer name

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the window its icon.
;
; @details raylib already knows the window, so its handle is not needed.
;
; @param   rcx  window handle
; @retval  None
;
global PlatformSetIcons
PlatformSetIcons:
.image                        equ 32                            ; place of the picture
.PlatformSetIcons_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [rsp+.image]                                   ; load place of the picture
  lea       rdx, [Platform_Type]                                ; load kind of the file
  lea       r8, [Platform_Icon]                                 ; load the file
  mov       r9d, Platform_Icon_End - Platform_Icon              ; load its size
  call      LoadImageFromMemory                                 ; read the picture
  cmp       qword [rsp+.image], 0                               ; test the picture
  je        .PlatformSetIcons_Pop_Registers                     ; branch if there is none
  lea       rcx, [rsp+.image]                                   ; load the picture
  call      SetWindowIcon                                       ; set the icon
  lea       rcx, [rsp+.image]                                   ; load the picture
  call      UnloadImage                                         ; release it
.PlatformSetIcons_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Changes between window and full screen.
;
; @details Replaces the function of raylib. That one removes the frame of the window
;          first, and Linux then gives the keyboard to another window.
;
; @param   None
; @retval  None
;
global ToggleBorderlessWindowed
ToggleBorderlessWindowed:
.ToggleBorderlessWindowed_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve shadow space
  call      glfwGetCurrentContext                               ; get the window
  mov       rbx, rax                                            ; keep the window
  xor       dword [Platform_Full], 1                            ; change the state
  jz        .ToggleBorderlessWindowed_Window                    ; branch if it was the full screen
  mov       rcx, rbx                                            ; load the window
  call      Fill_Screen                                         ; use the whole screen
  jmp       .ToggleBorderlessWindowed_Pop_Registers             ; branch to the end
.ToggleBorderlessWindowed_Window:
  mov       rcx, rbx                                            ; load the window
  xor       edx, edx                                            ; load no monitor
  lea       r8, [Platform_Place]                                ; load place and size from before
  call      Place_Window                                        ; go back to them
.ToggleBorderlessWindowed_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Lets a window fill the monitor that it is on.
;
; @details Keeps its place and size for the way back.
;
; @param   rcx  window handle
; @retval  None
;
Fill_Screen:
.place                        equ 32                            ; place of the new place and size
.count                        equ 48                            ; place of the number of monitors
.Fill_Screen_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      rsi                                                 ; push rsi to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the window
  lea       rdx, [Platform_Place]                               ; load place of X
  lea       r8, [Platform_Place+4]                              ; load place of Y
  call      glfwGetWindowPos                                    ; keep the place
  mov       rcx, rbx                                            ; load the window
  lea       rdx, [Platform_Place+8]                             ; load place of the width
  lea       r8, [Platform_Place+12]                             ; load place of the height
  call      glfwGetWindowSize                                   ; keep the size
  mov       rcx, rbx                                            ; load the window
  mov       edx, GLFW_AUTO_ICONIFY                              ; load what to change
  xor       r8d, r8d                                            ; load no
  call      glfwSetWindowAttrib                                 ; stay open when another window is used
.Fill_Screen_Monitor:
  call      GetCurrentMonitor                                   ; get number of the monitor
  mov       esi, eax                                            ; keep the number
  mov       qword [rsp+.place], 0                               ; start in the corner
  mov       ecx, esi                                            ; load the number
  call      GetMonitorWidth                                     ; get its width
  mov       [rsp+.place+8], eax                                 ; store it
  mov       ecx, esi                                            ; load the number
  call      GetMonitorHeight                                    ; get its height
  mov       [rsp+.place+12], eax                                ; store it
  lea       rcx, [rsp+.count]                                   ; load place of the number of monitors
  call      glfwGetMonitors                                     ; get all monitors
  mov       rcx, rbx                                            ; load the window
  mov       rdx, [rax+rsi*8]                                    ; load the monitor
  lea       r8, [rsp+.place]                                    ; load place and size
  call      Place_Window                                        ; fill it
.Fill_Screen_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  pop       rsi                                                 ; pop rsi from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts a window on a monitor, or back on the desktop.
;
; @details Four numbers say where: X, Y, width and height.
;
; @param   rcx  window handle
; @param   rdx  monitor, or 0 for the desktop
; @param   r8   address of the four numbers
; @retval  None
;
Place_Window:
.width                        equ 32                            ; place of argument 5, the width
.height                       equ 40                            ; place of argument 6, the height
.rate                         equ 48                            ; place of argument 7, the pictures per second
.Place_Window_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       eax, [r8+8]                                         ; load the width
  mov       [rsp+.width], eax                                   ; store it
  mov       eax, [r8+12]                                        ; load the height
  mov       [rsp+.height], eax                                  ; store it
  mov       dword [rsp+.rate], GLFW_DONT_CARE                   ; keep the pictures per second
  mov       r9d, [r8+4]                                         ; load Y
  mov       r8d, [r8]                                           ; load X
  call      glfwSetWindowMonitor                                ; move the window
.Place_Window_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Finds the address of a computer.
;
; @details Without a name it is the address that listens to everybody.
;
; @param   rcx  name or number of the computer, or 0
; @param   rdx  port as text
; @param   r8   place for the address, 16 bytes
; @retval  eax  1 if it is found, else 0
;
global PlatformNetFind
PlatformNetFind:
.result                       equ 32                            ; place of the list
.PlatformNetFind_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      rsi                                                 ; push rsi to the stack
  push      rdi                                                 ; push rdi to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  mov       rsi, rdx                                            ; keep the port
  mov       rdi, r8                                             ; keep the place
  mov       rdx, rsi                                            ; load the port
  lea       r8, [Platform_Wish]                                 ; load what is wanted
  lea       r9, [rsp+.result]                                   ; load place of the list
  call      getaddrinfo                                         ; find the address
  test      eax, eax                                            ; test the result
  mov       eax, 0                                              ; load result, not found
  jnz       .PlatformNetFind_Pop_Registers                      ; branch if there is none
  mov       rcx, [rsp+.result]                                  ; load the first address
  mov       rax, [rcx+INFO_ADDRESS]                             ; load where it is
  movups    xmm0, [rax]                                         ; load it
  movups    [rdi], xmm0                                         ; store it
  call      freeaddrinfo                                        ; release the list
  mov       eax, 1                                              ; load result, found
.PlatformNetFind_Pop_Registers:
  add       rsp, 48                                             ; release the stack
  pop       rdi                                                 ; pop rdi from the stack
  pop       rsi                                                 ; pop rsi from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Opens the way to other computers.
;
; @details Packets are never waited for.
;
; @param   rcx  address to listen at, or 0 for a player who joins
; @retval  eax  1 if it is open, else 0
;
global PlatformNetOpen
PlatformNetOpen:
.PlatformNetOpen_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve shadow space
  mov       rbx, rcx                                            ; keep the address
  mov       ecx, AF_INET                                        ; load the usual addresses
  mov       edx, SOCK_DGRAM                                     ; load single packets
  mov       r8d, IPPROTO_UDP                                    ; load UDP
  call      socket                                              ; open it
  cmp       eax, -1                                             ; test the result
  je        .PlatformNetOpen_Fail                               ; branch if there is none
  mov       [Platform_Socket], rax                              ; store it
  mov       dword [Platform_Mode], 1                            ; load mode without waiting
  mov       rcx, rax                                            ; load the socket
  mov       edx, FIONBIO                                        ; load the command
  lea       r8, [Platform_Mode]                                 ; load address of the mode
  call      ioctl                                               ; use it
  mov       eax, 1                                              ; load result, open
  test      rbx, rbx                                            ; test the address
  jz        .PlatformNetOpen_Pop_Registers                      ; branch if nobody has to find this player
  mov       rcx, [Platform_Socket]                              ; load the socket
  mov       rdx, rbx                                            ; load the address
  mov       r8d, ADDRESS_BYTES                                  ; load its size
  call      bind                                                ; listen there
  test      eax, eax                                            ; test the result
  mov       eax, 1                                              ; load result, open
  jz        .PlatformNetOpen_Pop_Registers                      ; branch if it works
  call      PlatformNetClose                                    ; close it, the port is in use
.PlatformNetOpen_Fail:
  xor       eax, eax                                            ; load result, not open
.PlatformNetOpen_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Closes the way to other computers.
;
; @details Does nothing if it is closed.
;
; @param   None
; @retval  None
;
global PlatformNetClose
PlatformNetClose:
.PlatformNetClose_Push_Registers:
  sub       rsp, 40                                             ; reserve shadow space
  mov       rcx, [Platform_Socket]                              ; load the socket
  test      rcx, rcx                                            ; test it
  jz        .PlatformNetClose_Pop_Registers                     ; branch if it is closed
  mov       qword [Platform_Socket], 0                          ; forget it
  call      close                                               ; close it
.PlatformNetClose_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Sends one packet.
;
; @details A packet can get lost, so nobody asks for the result.
;
; @param   rcx  address of the bytes
; @param   edx  number of bytes
; @param   r8   address of the receiver
; @retval  None
;
global PlatformNetSend
PlatformNetSend:
.to                           equ 32                            ; place of argument 5, the receiver
.size                         equ 40                            ; place of argument 6, size of its address
.PlatformNetSend_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       [rsp+.to], r8                                       ; store the receiver
  mov       dword [rsp+.size], ADDRESS_BYTES                    ; store the size
  mov       r8d, edx                                            ; load number of bytes
  mov       rdx, rcx                                            ; load the bytes
  mov       rcx, [Platform_Socket]                              ; load the socket
  xor       r9d, r9d                                            ; load no special wishes
  call      sendto                                              ; send it
.PlatformNetSend_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Takes one packet.
;
; @details Any other fault counts as an empty packet, more can wait behind it.
;
; @param   rcx  place for the bytes
; @param   edx  size of the place
; @param   r8   place for the address of the sender
; @retval  eax  number of bytes, 0 for a broken packet, -1 if none waits
;
global PlatformNetReceive
PlatformNetReceive:
.from                         equ 32                            ; place of argument 5, the sender
.size                         equ 40                            ; place of argument 6, address of the size
.PlatformNetReceive_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       [rsp+.from], r8                                     ; store place of the sender
  mov       dword [Platform_Size], ADDRESS_BYTES                ; store the size
  lea       rax, [Platform_Size]                                ; load address of the size
  mov       [rsp+.size], rax                                    ; store it
  mov       r8d, edx                                            ; load size of the place
  mov       rdx, rcx                                            ; load the place
  mov       rcx, [Platform_Socket]                              ; load the socket
  xor       r9d, r9d                                            ; load no special wishes
  call      recvfrom                                            ; take a packet
  test      eax, eax                                            ; test the result
  jns       .PlatformNetReceive_Pop_Registers                   ; branch if there is one
  call      __errno_location                                    ; get place of the reason
  mov       eax, [rax]                                          ; load the reason
  cmp       eax, EAGAIN                                         ; compare with an empty queue
  mov       eax, -1                                             ; load result, none
  je        .PlatformNetReceive_Pop_Registers                   ; branch if none waits
  xor       eax, eax                                            ; load result, a broken packet
.PlatformNetReceive_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Makes random bytes that nobody can guess.
;
; @details Linux collects them for secrets.
;
; @param   rcx  place for the bytes
; @param   edx  number of bytes
; @retval  None
;
global PlatformRandom
PlatformRandom:
.PlatformRandom_Push_Registers:
  sub       rsp, 40                                             ; reserve shadow space
  xor       r8d, r8d                                            ; load no special wishes
  call      getrandom                                           ; fill the place
.PlatformRandom_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Tells if a debugger is watching this program.
;
; @details Reads the tracer from the status file of the process, without a
;          library call that a debugger could hook.
;
; @param   None
; @retval  eax  1 if a debugger watches, else 0
;
global PlatformDebugger
PlatformDebugger:
.PlatformDebugger_Push_Registers:
  push      rbx                                                 ; push rbx to the stack and align it
.PlatformDebugger_Open:
  mov       eax, SYS_OPENAT                                     ; load the open call
  mov       edi, AT_FDCWD                                       ; start at the working folder
  lea       rsi, [Platform_Status]                              ; load name of the file
  xor       edx, edx                                            ; open it only to read
  syscall                                                       ; ask the system
  test      rax, rax                                            ; test the result
  js        .PlatformDebugger_None                              ; branch if it cannot be opened
  mov       rbx, rax                                            ; keep the file
.PlatformDebugger_Read:
  xor       eax, eax                                            ; load the read call
  mov       rdi, rbx                                            ; load the file
  lea       rsi, [Platform_Status_Text]                         ; load place for the text
  mov       edx, STATUS_BYTES                                   ; load its size
  syscall                                                       ; read the text
  mov       r8, rax                                             ; keep number of bytes
  mov       eax, SYS_CLOSE                                      ; load the close call
  mov       rdi, rbx                                            ; load the file
  syscall                                                       ; close the file
  mov       rcx, r8                                             ; load number of bytes
  call      Find_Tracer                                         ; look for a tracer
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
.PlatformDebugger_None:
  xor       eax, eax                                            ; load result, no debugger
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Looks for a tracer in the status text.
;
; @details Finds the tracer name and tests whether its number is more than zero.
;
; @param   rcx  number of bytes in the text
; @retval  eax  1 if a tracer is there, else 0
;
Find_Tracer:
.Find_Tracer_Start:
  lea       rdx, [Platform_Status_Text]                         ; load the text
  sub       ecx, TRACER_LETTERS                                 ; last place where the name can start
  js        .Find_Tracer_None                                   ; branch if the text is too short
.Find_Tracer_Next:
  xor       r9d, r9d                                            ; start at the first letter
  lea       r8, [Platform_Tracer]                               ; load the name
.Find_Tracer_Compare:
  mov       al, [rdx+r9]                                        ; load a letter of the text
  cmp       al, [r8+r9]                                         ; compare with the name
  jne       .Find_Tracer_Skip                                   ; branch if it is another one
  inc       r9d                                                 ; go to the next letter
  cmp       r9d, TRACER_LETTERS                                 ; compare with the length
  jb        .Find_Tracer_Compare                                ; branch until the name is done
  jmp       .Find_Tracer_Value                                  ; the name is found
.Find_Tracer_Skip:
  inc       rdx                                                 ; go to the next place
  dec       ecx                                                 ; count the places
  jns       .Find_Tracer_Next                                   ; branch while places are left
.Find_Tracer_None:
  xor       eax, eax                                            ; load result, no debugger
  ret                                                           ; return to caller
.Find_Tracer_Value:
  add       rdx, TRACER_LETTERS                                 ; step over the name
.Find_Tracer_Space:
  mov       al, [rdx]                                           ; load a letter after the name
  inc       rdx                                                 ; go to the next one
  cmp       al, ' '                                             ; compare with a space
  je        .Find_Tracer_Space                                  ; branch if it is one
  cmp       al, 9                                               ; compare with a tab
  je        .Find_Tracer_Space                                  ; branch if it is one
  cmp       al, '0'                                             ; compare the first digit with zero
  setne     al                                                  ; set 1 if it is more than zero
  movzx     eax, al                                             ; extend the sign
  ret                                                           ; return to caller

;
; Constants.
; The .rdata section is used for constants and static data.
;
section .rdata                                                  ; read-only data section

Platform_Type:
  db        ".png", 0                                           ; kind of the icon
Platform_Icon:
  incbin    "assets/icon.png"                                   ; icon of the window
Platform_Icon_End:                                              ; end of the icon
  align     8                                                   ; addresses need multiples of 8
Platform_Wish:
  dd        1, AF_INET, SOCK_DGRAM, IPPROTO_UDP                 ; wanted kind of address, 1 for one that listens
  dq        0, 0, 0, 0                                          ; nothing else is wanted
Platform_Status:
  db        "/proc/self/status", 0                              ; file with the tracer of the process
Platform_Tracer:
  db        "TracerPid:"                                        ; name of the tracer field, ten letters

;
; Variables.
; The .bss section is used for data that starts as zero.
;
section .bss                                                    ; section of variables

  alignb    8                                                   ; addresses need multiples of 8
Platform_Socket:
  resq      1                                                   ; way to other computers, or 0
Platform_Mode:
  resd      1                                                   ; mode without waiting
Platform_Size:
  resd      1                                                   ; size of an address
Platform_Full:
  resd      1                                                   ; 1 if the window fills the screen
Platform_Place:
  resd      4                                                   ; place and size of the window before the full screen
Platform_Status_Text:
  resb      STATUS_BYTES                                        ; the text of the status file
