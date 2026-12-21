macro JumpIf value, label
{
        cmp     eax, value
        je      label
}

COLOR_DEPTH     =       24
PFD_FLAGS       =       PFD_SUPPORT_OPENGL or PFD_DOUBLEBUFFER or PFD_DRAW_TO_WINDOW
WINDOW_STYLE    =       WS_VISIBLE or WS_MAXIMIZE or WS_POPUP

struct Vector3
	x	dd	?
	y	dd	?
	z	dd	?
ends

struct Vector4
	x	dd	?
	y	dd	?
	z	dd	?
	w	dd	?
ends

struct	Matrix4
	m11	dd	?
	m12	dd	?
	m13	dd	?
	m14	dd	?
	m21	dd	?
	m22	dd	?
	m23	dd	?
	m24	dd	?
	m31	dd	?
	m32	dd	?
	m33	dd	?
	m34	dd	?
	m41	dd	?
	m42	dd	?
	m43	dd	?
	m44	dd	?
ends

proc Vector3_Norm uses edi,vec
	mov edi,[vec]
	push 8
	pop eax
	push 3
	pop ecx
.loopSquare:
	fld dword[edi+eax]
	fmul st0,st0	
	sub eax,4
	loop .loopSquare
	faddp
	faddp
	fsqrt				
	ftst
	fnstsw ax
	sahf
	jnz .lenOk
	fstp st0			
	fld1
.lenOk:
	mov eax,-4
.loopDiv:
	add eax,4			
	fld dword[edi+eax]
	fdiv st0,st1			
	fstp dword[edi+eax]
	cmp eax,8
	jne .loopDiv
	fstp st0
	ret
endp

proc Vector3_Cross uses esi edi ebx,vec1,vec2,result
	mov esi,[vec1]
	mov edi,[vec2]
	mov ebx,[result]

	fld dword[esi+Vector3.y]
	fmul dword[edi+Vector3.z]
	fld dword[esi+Vector3.z]
	fmul dword[edi+Vector3.y]
	fsubp				
	fstp dword[ebx+Vector3.x]

	fld dword[esi+Vector3.z]
	fmul dword[edi+Vector3.x]
	fld dword[esi+Vector3.x]
	fmul dword[edi+Vector3.z]
	fsubp
	fstp dword[ebx+Vector3.y]

	fld dword[esi+Vector3.x]
	fmul dword[edi+Vector3.y]
	fld dword[esi+Vector3.y]
	fmul dword[edi+Vector3.x]
	fsubp
	fstp dword[ebx+Vector3.z]
	ret
endp

proc Vector3_Copy uses esi edi,dest,src

        mov esi,[src]
        mov edi,[dest]
        mov ecx,3
        rep movsd

        ret
endp

proc Vector3_Sub uses esi edi,dest,src
	push 8
	pop eax
        mov esi,[src]
        mov edi,[dest]
.loopSub:
        fld dword[edi+eax]
        fsub dword[esi+eax]
        fstp dword[edi+eax]
	sub eax,4
	jns .loopSub

        ret
endp

proc NormVert uses esi edi ecx,src,dest
	locals
		edges	dd 6 dup(?)
	endl

	mov esi,[src]
	lea edi,[edges]

	push 3
	pop ecx
.edge:
	fld dword[esi+12]
	fsub dword[esi]
	fstp dword[edi]
	fld dword[esi+24]
	fsub dword[esi]
	fstp dword[edi+12]
	add esi,4
	add edi,4
	loop .edge

	lea esi,[edges]
	lea edi,[edges+12]
	stdcall Vector3_Cross,esi,edi,dword[dest]
	stdcall Vector3_Norm,dword[dest]

	mov edi,[dest]
	mov esi,edi
	add edi,12
	movsd
	movsd
	movsd
	movsd
	movsd
	movsd
	ret
endp

proc Interpolate A,B,C,f
	locals
		r	dd	?
	endl
	fld1
	fsub[f]
	fstp[r]

	fld[A]
	fmul[f]
	fld[B]
	fmul[r]
	faddp
	mov eax,[C]
	fstp dword[eax]
	ret
endp
