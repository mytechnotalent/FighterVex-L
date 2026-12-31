;
; FILE: calls.inc
;
; DESCRIPTION:
; FighterVex Linux Calls. Lists every function of raylib and C that the engine calls.
; The engine gives numbers to a function in the way of Windows, on Linux too.
; Linux itself wants them in other registers, so bridge.asm stands in between.
; This list is read two times: names.inc turns each name into the name of its
; bridge, and bridge.asm makes the bridges.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

; Numbers and addresses alone, or floats alone.
  PLAIN_CALL __errno_location                                   ; bridge of __errno_location
  PLAIN_CALL atan2f                                             ; bridge of atan2f
  PLAIN_CALL atof                                               ; bridge of atof
  PLAIN_CALL atoi                                               ; bridge of atoi
  PLAIN_CALL BeginDrawing                                       ; bridge of BeginDrawing
  PLAIN_CALL bind                                               ; bridge of bind
  PLAIN_CALL ClearBackground                                    ; bridge of ClearBackground
  PLAIN_CALL ClearWindowState                                   ; bridge of ClearWindowState
  PLAIN_CALL close                                              ; bridge of close
  PLAIN_CALL CloseAudioDevice                                   ; bridge of CloseAudioDevice
  PLAIN_CALL CloseWindow                                        ; bridge of CloseWindow
  PLAIN_CALL cosf                                               ; bridge of cosf
  PLAIN_CALL DisableCursor                                      ; bridge of DisableCursor
  PLAIN_CALL DrawRectangle                                      ; bridge of DrawRectangle
  PLAIN_CALL EnableCursor                                       ; bridge of EnableCursor
  PLAIN_CALL EndDrawing                                         ; bridge of EndDrawing
  PLAIN_CALL expf                                               ; bridge of expf
  PLAIN_CALL FileExists                                         ; bridge of FileExists
  PLAIN_CALL freeaddrinfo                                       ; bridge of freeaddrinfo
  PLAIN_CALL GenTextureMipmaps                                  ; bridge of GenTextureMipmaps
  PLAIN_CALL getaddrinfo                                        ; bridge of getaddrinfo
  PLAIN_CALL GetApplicationDirectory                            ; bridge of GetApplicationDirectory
  PLAIN_CALL GetCharPressed                                     ; bridge of GetCharPressed
  PLAIN_CALL GetClipboardText                                   ; bridge of GetClipboardText
  PLAIN_CALL GetCurrentMonitor                                  ; bridge of GetCurrentMonitor
  PLAIN_CALL GetFileName                                        ; bridge of GetFileName
  PLAIN_CALL GetFPS                                             ; bridge of GetFPS
  PLAIN_CALL GetFrameTime                                       ; bridge of GetFrameTime
  PLAIN_CALL GetKeyPressed                                      ; bridge of GetKeyPressed
  PLAIN_CALL GetMonitorHeight                                   ; bridge of GetMonitorHeight
  PLAIN_CALL GetMonitorWidth                                    ; bridge of GetMonitorWidth
  PLAIN_CALL GetMouseWheelMove                                  ; bridge of GetMouseWheelMove
  PLAIN_CALL GetMouseY                                          ; bridge of GetMouseY
  PLAIN_CALL getrandom                                          ; bridge of getrandom
  PLAIN_CALL GetRenderHeight                                    ; bridge of GetRenderHeight
  PLAIN_CALL GetRenderWidth                                     ; bridge of GetRenderWidth
  PLAIN_CALL GetTime                                            ; bridge of GetTime
  PLAIN_CALL GetWindowHandle                                    ; bridge of GetWindowHandle
  PLAIN_CALL glfwGetCurrentContext                              ; bridge of glfwGetCurrentContext
  PLAIN_CALL glfwGetMonitors                                    ; bridge of glfwGetMonitors
  PLAIN_CALL glfwGetWindowPos                                   ; bridge of glfwGetWindowPos
  PLAIN_CALL glfwGetWindowSize                                  ; bridge of glfwGetWindowSize
  PLAIN_CALL glfwSetWindowAttrib                                ; bridge of glfwSetWindowAttrib
  PLAIN_CALL glfwSetWindowMonitor                               ; bridge of glfwSetWindowMonitor
  PLAIN_CALL ImageFormat                                        ; bridge of ImageFormat
  PLAIN_CALL InitAudioDevice                                    ; bridge of InitAudioDevice
  PLAIN_CALL InitWindow                                         ; bridge of InitWindow
  PLAIN_CALL ioctl                                              ; bridge of ioctl
  PLAIN_CALL IsKeyDown                                          ; bridge of IsKeyDown
  PLAIN_CALL IsKeyPressed                                       ; bridge of IsKeyPressed
  PLAIN_CALL IsKeyPressedRepeat                                 ; bridge of IsKeyPressedRepeat
  PLAIN_CALL IsMouseButtonDown                                  ; bridge of IsMouseButtonDown
  PLAIN_CALL IsMouseButtonReleased                              ; bridge of IsMouseButtonReleased
  PLAIN_CALL IsWindowReady                                      ; bridge of IsWindowReady
  PLAIN_CALL LoadFileData                                       ; bridge of LoadFileData
  PLAIN_CALL LoadFileText                                       ; bridge of LoadFileText
  PLAIN_CALL LoadFontFromMemory                                 ; bridge of LoadFontFromMemory
  PLAIN_CALL LoadImageFromMemory                                ; bridge of LoadImageFromMemory
  PLAIN_CALL LoadMusicStreamFromMemory                          ; bridge of LoadMusicStreamFromMemory
  PLAIN_CALL LoadWaveFromMemory                                 ; bridge of LoadWaveFromMemory
  PLAIN_CALL MemAlloc                                           ; bridge of MemAlloc
  PLAIN_CALL MemFree                                            ; bridge of MemFree
  PLAIN_CALL MemRealloc                                         ; bridge of MemRealloc
  PLAIN_CALL recvfrom                                           ; bridge of recvfrom
  PLAIN_CALL rlActiveTextureSlot                                ; bridge of rlActiveTextureSlot
  PLAIN_CALL rlClearColor                                       ; bridge of rlClearColor
  PLAIN_CALL rlClearScreenBuffers                               ; bridge of rlClearScreenBuffers
  PLAIN_CALL rlDisableBackfaceCulling                           ; bridge of rlDisableBackfaceCulling
  PLAIN_CALL rlDisableColorBlend                                ; bridge of rlDisableColorBlend
  PLAIN_CALL rlDisableDepthTest                                 ; bridge of rlDisableDepthTest
  PLAIN_CALL rlDisableFramebuffer                               ; bridge of rlDisableFramebuffer
  PLAIN_CALL rlDisableShader                                    ; bridge of rlDisableShader
  PLAIN_CALL rlDisableTexture                                   ; bridge of rlDisableTexture
  PLAIN_CALL rlDisableVertexArray                               ; bridge of rlDisableVertexArray
  PLAIN_CALL rlDrawRenderBatchActive                            ; bridge of rlDrawRenderBatchActive
  PLAIN_CALL rlDrawVertexArray                                  ; bridge of rlDrawVertexArray
  PLAIN_CALL rlEnableBackfaceCulling                            ; bridge of rlEnableBackfaceCulling
  PLAIN_CALL rlEnableColorBlend                                 ; bridge of rlEnableColorBlend
  PLAIN_CALL rlEnableDepthTest                                  ; bridge of rlEnableDepthTest
  PLAIN_CALL rlEnableFramebuffer                                ; bridge of rlEnableFramebuffer
  PLAIN_CALL rlEnableShader                                     ; bridge of rlEnableShader
  PLAIN_CALL rlEnableTexture                                    ; bridge of rlEnableTexture
  PLAIN_CALL rlEnableVertexArray                                ; bridge of rlEnableVertexArray
  PLAIN_CALL rlEnableVertexAttribute                            ; bridge of rlEnableVertexAttribute
  PLAIN_CALL rlFramebufferAttach                                ; bridge of rlFramebufferAttach
  PLAIN_CALL rlFramebufferComplete                              ; bridge of rlFramebufferComplete
  PLAIN_CALL rlGetLocationUniform                               ; bridge of rlGetLocationUniform
  PLAIN_CALL rlLoadFramebuffer                                  ; bridge of rlLoadFramebuffer
  PLAIN_CALL rlLoadShaderProgram                                ; bridge of rlLoadShaderProgram
  PLAIN_CALL rlLoadTexture                                      ; bridge of rlLoadTexture
  PLAIN_CALL rlLoadTextureDepth                                 ; bridge of rlLoadTextureDepth
  PLAIN_CALL rlLoadVertexArray                                  ; bridge of rlLoadVertexArray
  PLAIN_CALL rlLoadVertexBuffer                                 ; bridge of rlLoadVertexBuffer
  PLAIN_CALL rlSetUniform                                       ; bridge of rlSetUniform
  PLAIN_CALL rlSetVertexAttribute                               ; bridge of rlSetVertexAttribute
  PLAIN_CALL rlTextureParameters                                ; bridge of rlTextureParameters
  PLAIN_CALL rlUnloadFramebuffer                                ; bridge of rlUnloadFramebuffer
  PLAIN_CALL rlUnloadTexture                                    ; bridge of rlUnloadTexture
  PLAIN_CALL rlUnloadVertexArray                                ; bridge of rlUnloadVertexArray
  PLAIN_CALL rlUnloadVertexBuffer                               ; bridge of rlUnloadVertexBuffer
  PLAIN_CALL rlUpdateVertexBuffer                               ; bridge of rlUpdateVertexBuffer
  PLAIN_CALL rlViewport                                         ; bridge of rlViewport
  PLAIN_CALL sendto                                             ; bridge of sendto
  PLAIN_CALL SetConfigFlags                                     ; bridge of SetConfigFlags
  PLAIN_CALL SetExitKey                                         ; bridge of SetExitKey
  PLAIN_CALL SetWindowPosition                                  ; bridge of SetWindowPosition
  PLAIN_CALL SetWindowSize                                      ; bridge of SetWindowSize
  PLAIN_CALL sinf                                               ; bridge of sinf
  PLAIN_CALL socket                                             ; bridge of socket
  PLAIN_CALL strcmp                                             ; bridge of strcmp
  PLAIN_CALL strncpy                                            ; bridge of strncpy
  PLAIN_CALL TakeScreenshot                                     ; bridge of TakeScreenshot
  PLAIN_CALL TextFormat                                         ; bridge of TextFormat
  PLAIN_CALL TraceLog                                           ; bridge of TraceLog
  PLAIN_CALL UnloadFileData                                     ; bridge of UnloadFileData
  PLAIN_CALL WindowShouldClose                                  ; bridge of WindowShouldClose

; One structure first, that Windows gives as an address.
  STRUCT_CALL IsMusicValid, MUSIC_BYTES                         ; asks if music is good
  STRUCT_CALL PlayMusicStream, MUSIC_BYTES                      ; starts music
  STRUCT_CALL PlaySound, SOUND_BYTES                            ; plays a sound
  STRUCT_CALL SetSoundPan, SOUND_BYTES                          ; moves a sound to a side
  STRUCT_CALL SetSoundVolume, SOUND_BYTES                       ; changes how loud a sound is
  STRUCT_CALL SetTextureFilter, TEXTURE_BYTES                   ; smooths a picture
  STRUCT_CALL SetWindowIcon, IMAGE_BYTES                        ; sets the icon of the window
  STRUCT_CALL StopMusicStream, MUSIC_BYTES                      ; stops music
  STRUCT_CALL UnloadFont, FONT_BYTES                            ; releases letters
  STRUCT_CALL UnloadImage, IMAGE_BYTES                          ; releases a picture
  STRUCT_CALL UnloadMusicStream, MUSIC_BYTES                    ; releases music
  STRUCT_CALL UnloadSound, SOUND_BYTES                          ; releases a sound
  STRUCT_CALL UnloadSoundAlias, SOUND_BYTES                     ; releases a second voice
  STRUCT_CALL UpdateMusicStream, MUSIC_BYTES                    ; keeps music going

; A structure as the result, made from another structure.
  RESULT_CALL LoadSoundAlias, SOUND_BYTES                       ; makes a second voice
  RESULT_CALL LoadSoundFromWave, WAVE_BYTES                     ; makes a sound
  RESULT_CALL LoadTextureFromImage, IMAGE_BYTES                 ; sends a picture to the graphics card

; Functions with a bridge of their own.
  OWN_CALL  DrawCircleV                                         ; draws a round area
  OWN_CALL  DrawRing                                            ; draws a ring
  OWN_CALL  DrawTextEx                                          ; draws text
  OWN_CALL  DrawTexturePro                                      ; draws a picture
  OWN_CALL  Fade                                                ; makes a color clearer
  OWN_CALL  GetMouseDelta                                       ; gets the way of the mouse
  OWN_CALL  glad_glGetString                                    ; asks the graphics card for a text
  OWN_CALL  ToggleBorderlessWindowed                            ; changes the window, in platform.asm
  OWN_CALL  main                                                ; start of the program
