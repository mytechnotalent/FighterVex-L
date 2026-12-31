;
; FILE: names.inc
;
; DESCRIPTION:
; FighterVex Linux Names. build.sh reads this file in front of every file of the engine.
; It turns each name of raylib and C into the name of its bridge, so the engine
; itself needs no change for Linux.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

; Name with numbers alone.
%macro PLAIN_CALL 1
%define %1 Linux_%1
%endmacro

; Name with a structure first.
%macro STRUCT_CALL 2
%define %1 Linux_%1
%endmacro

; Name with a structure as the result.
%macro RESULT_CALL 2
%define %1 Linux_%1
%endmacro

; Name with a bridge of its own.
%macro OWN_CALL 1
%define %1 Linux_%1
%endmacro

%include "calls.inc"
