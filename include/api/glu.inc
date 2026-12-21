upVec	dd	0.0,1.0,0.0

proc Matrix_LookAtNormal uses esi edi ebx
	locals
		matrix	Matrix4
		xAxis	Vector3
		yAxis	Vector3
		zAxis	Vector3
	endl
	lea edi,[matrix]
	push 16
	pop ecx
	xor eax,eax
	rep stosd

	mov edi,camera
	mov esi,target
	lea ebx,[zAxis]
	push 8
	pop eax

.subVector:
	fld dword[edi+eax]
	fsub dword[esi+eax]
	fstp dword[ebx+eax]
	sub eax,4
	jns .subVector

	stdcall Vector3_Norm,ebx

	lea edi,[xAxis]
	stdcall Vector3_Cross,upVec,ebx,edi
	stdcall Vector3_Norm,edi

	lea esi,[yAxis]
	stdcall Vector3_Cross,ebx,edi,esi

	lea esi,[xAxis]
	lea edi,[matrix]
	push edi
	push 3
	pop edx
.outer:
	push 3
	pop ecx
.inner:
	mov eax,[esi]
	mov [edi],eax
	add esi,4
	add edi,16
	loop .inner
	sub edi,44
	dec edx
	jnz .outer

	fld1
	fstp dword[matrix+60]
	pop edi
	invoke glMultMatrixf,edi

	mov esi,camera
	push 3
	pop ecx
	push 8
	pop eax
.loopCam:
	mov edx,[esi+eax]
	btc edx,31
	push edx
	sub eax,4
	loop .loopCam

	invoke glTranslatef
	ret
endp

proc Matrix_Projection, aspect
  	fld  [fInvTan30]
  	fdiv [aspect]
  	fstp [projMatrix]             
  	invoke glLoadMatrixf, projMatrix
 	ret
endp

