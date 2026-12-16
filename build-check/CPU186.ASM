; XENOGENESIS - the geometry of XOR
; TASM XENO.ASM
; TLINK /t XENO.OBJ
; 286 + VGA, no FPU. ESC returns to DOS.
.model tiny
.186
.code
org 100h
start:
 mov ax,13h
 int 10h
 cld
 mov dx,3c8h
 xor ax,ax
 out dx,al
 inc dx
 mov si,offset ramps
 mov cx,4
ramp:
 mov bx,32
component:
 push si
 rept 3
 lodsb
 out dx,al
 add al,[si]
 mov [si-1],al
 inc si
 endm
 pop si
 dec bx
 jnz component
 add si,6
 loop ramp

; Parabolic sine table, signed words scaled by 128
 xor bx,bx
wave:
 mov al,bl
 and al,127
 mov ah,128
 sub ah,al
 mul ah
 shr ax,5
 test bl,bl
 jns short plus
 neg ax
plus:
 mov di,bx
 shl di,1
 mov [di+500h],ax
 inc bl
 jnz wave
 mov bp,400h
 mov [bp],bx
 push 8000h
 pop es
 xor di,di
 xor ax,ax
 mov cx,32000
 rep stosw

again:
 mov ax,[bp]
 ; Let the eye settle on each flat projection for 16 frames.
 sub ax,16
 jnc short moving
 xor ax,ax
moving:
 cmp ax,256
 jb short firsthalf
 sub ax,16
 cmp ax,256
 jae short firsthalf
 mov ax,256
firsthalf:
 mov dx,ax
 ; Distance from the flat triangle (middle of the cycle)
 and ax,511
 sub ax,256
 jns short distance
 neg ax
distance:
 mov [bp+2],ax
 mov [bp+4],dl
 shr dx,1
 mov [bp+5],dl
 ; Twist the middle act by the height of each slice
 mov bl,[bp+4]
 xor bh,bh
 shl bx,1
 mov ax,[bx+500h]
 cmp word ptr [bp+2],128
 jbe short curl
 xor ax,ax
curl:
 mov [bp+6],ax
 xor cx,cx
point:
 ; CL = x, CH = y. Admit successive residues of (x XOR y) mod 5.
 mov al,cl
 xor al,ch
 cmp word ptr [bp+2],128
 jb short face
 mov bl,5
 xor ah,ah
 div bl
 mov al,ah
 xor ah,ah
 shl ax,4
 add ax,[bp+2]
 cmp ax,256
 ja short omit
 jmp short keep
face:
 ; The zero-carry face satisfies x XOR y = x + y.
 mov al,ch
 and al,cl
 cmp al,[bp+2]
 ja short omit
keep:
 ; Lift each point to z = x XOR y and project it through two rotations.
 mov al,cl
 xor al,ch
 sub al,64
 cbw
 mov di,ax
 imul word ptr [bp+6]
 sar ax,7
 mov bl,[bp+4]
 add bl,al
 mov dx,di
 mov al,cl
 sub al,64
 cbw
 call turn
 push ax
 mov al,ch
 sub al,64
 cbw
 mov bl,[bp+5]
 call turn
 pop di
 ; Compress the outer edges of the projection to fit the raster.
 cmp ax,76
 jle short lowedge
 add ax,76
 sar ax,1
lowedge:
 cmp ax,-76
 jge short fitted
 sub ax,76
 sar ax,1
fitted:
 imul ax,ax,320
 add di,ax
 add di,32160
 add dx,128
 shr dx,2
 mov al,es:[di]
 add al,dl
 cmp al,127
 jb short plot
 mov al,127
plot:
 mov es:[di],al
omit:
 inc cl
 jns short backwards
 xor cl,cl
 inc ch
 js short present
backwards:
 jmp point
present:
 mov dx,3dah
vsync:
 in al,dx
 test al,8
 jz vsync
 push es
 pop ds
 push 0a000h
 pop es
 xor si,si
 xor di,di
 mov cx,32000
 rep movsw
 push ds
 pop es
 xor di,di
fade:
 mov al,[di]
 mov ah,al
 shr ah,1
 inc ah
 sub al,ah
 jnc short lit
 xor al,al
lit:
 stosb
 cmp di,64000
 jne fade
 push cs
 pop ds
 inc word ptr [bp]
 cmp word ptr [bp],544
 jb short more
 mov word ptr [bp],0
more:
 in al,60h
 dec al
 jz short quit
 jmp again
quit:
 mov ax,3
 int 10h
 ret

; Rotate (AX,DX) by BL / 256 turns
turn:
 push cx
 mov cx,ax
 mov si,dx
 xor bh,bh
 shl bx,1
 mov di,[bx+500h]
 add bl,128
 jnc short nowrap
 xor bh,1
nowrap:
 mov bx,[bx+500h]
 imul bx
 xchg ax,bx
 push bx
 mov bx,ax
 mov ax,si
 imul di
 pop dx
 sub dx,ax
 push dx
 mov ax,cx
 imul di
 xchg ax,cx
 mov ax,si
 imul bx
 add ax,cx
 sar ax,7
 xchg ax,dx
 pop ax
 sar ax,7
 pop cx
 ret
ramps label byte
 db 0,1,0,0,0,2
 db 31,-1,0,2,63,0
 db 0,2,63,0,63,-2
 db 63,0,63,0,1,2
end start
