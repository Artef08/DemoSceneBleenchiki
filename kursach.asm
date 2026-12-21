format PE GUI 5.0
        entry WinMain

        include 'include/win32ax.inc'

	include 'include/api/Cube.inc'
	include 'include/api/sign.inc'
	include 'include/api/longsign.inc'
	include	'include/api/blin.inc'
	include 'include/api/kernel32.inc'
  	include 'include/api/user32.inc'
  	include 'include/api/gdi32.inc'
  	include 'include/api/opengl.inc'
	include 'include/api/utility.inc'
	include 'include/api/glu.inc'
	include 'include/api/plane.inc'

data import

  library kernel32,'kernel32.dll',user32,'user32.dll',gdi32,'gdi32.dll',opengl32,'opengl32.dll'

end data

	projMatrix dd 1.73205, 0,0,0, 0, 1.73205, 0,0, 0,0, -1.00002, -1.0, 0,0, -0.200002, 0
	fInvTan30  dd 1.73205
	
	FOV             dd       60.0

	vertices        equ     cubeVertices
	colors          equ     cubeColors
	
	wc 	WNDCLASS 		CS_HREDRAW or CS_VREDRAW,WindowProc,0,0,0,0,0,0,0,_class
	pfd     PIXELFORMATDESCRIPTOR   sizeof.PIXELFORMATDESCRIPTOR, 1, PFD_FLAGS, PFD_TYPE_RGBA, COLOR_DEPTH,\
                                                0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,\
                                                COLOR_DEPTH, 0, 0, PFD_MAIN_PLANE, 0, PFD_MAIN_PLANE
  	_class 	db		'Bleenchiki',0

	stepX		dd	2.5
	curRowZ		dd     -9.0
	minus9		dd     -9.0
	minus2		dd     -2.0
	oneHalf		dd	0.4
	stepBlin	dd	0.5

	codeObjs	db	3,2,0,1, 2,1,3,2, 1,2,0,1, 3,2,1,1, 2,0,1,3, 0,3,1,1
	codeEmpty	db	1      , 10      ,3      ,10      , 3      , 2        

	camera		Vector3	        0.0,4.5,3.0
	target		Vector3		0.0,0.0,-12.0

	lightPos	dd		1.0,1.8,1.0,1.0
	lightDif	dd		0.0,0.0,0.0,1.0
	lightAmb	dd		0.65,0.65,0.65,1.0

	lightSpec   	dd  	       1.0,1.0,1.0, 1.0     
	matSpec     	dd  	       0.6, 0.7, 0.9, 1.0     
	matShine    	dd  	       16.0 

	fogColor	dd		0.7,0.7,0.7,1.0

	zPlayer		dd	-4.0
	xCodePlayer	db	2

	animTime	dd	1200
	jumpHeight	dd	3.375
	angle		dd	90.0
	rollStep	dd	0.045

	magick		dd	0.9

	rightAngle	dd	90.0

	spinStep	dd	-4.0

proc WinMain
        xor ebx,ebx
	
	invoke RegisterClass,wc
	invoke  CreateWindowEx,ebx,_class,_class,WS_VISIBLE or WS_OVERLAPPEDWINDOW,ebx,ebx,500,500,ebx,ebx,ebx,ebx
        mov [hWindow],eax	

     	invoke ShowCursor,1
     	invoke GetTickCount
     	mov [time], eax
	
	invoke GetDC,[hWindow]
	mov [hdc],eax

	invoke  ChoosePixelFormat, [hdc], pfd
	invoke  SetPixelFormat, [hdc], eax, pfd

	invoke  wglCreateContext, [hdc]
        invoke  wglMakeCurrent, [hdc], eax

	stdcall changeSize

	invoke glEnable, GL_DEPTH_TEST
	invoke glShadeModel, GL_SMOOTH
	invoke glHint, GL_PERSPECTIVE_CORRECTION_HINT, GL_NICEST
	invoke glHint, GL_FOG_HINT, GL_NICEST
	invoke glEnable,GL_LIGHTING
	invoke glEnable,GL_LIGHT0
	invoke glEnable, GL_COLOR_MATERIAL
	invoke glColorMaterial, GL_FRONT_AND_BACK, GL_AMBIENT_AND_DIFFUSE
	invoke glEnable, GL_CULL_FACE
	invoke glCullFace, GL_BACK
	invoke glFrontFace, GL_CCW
	invoke glEnable, GL_NORMALIZE
	invoke glEnable,GL_FOG
	invoke glFogfv, GL_FOG_COLOR,fogColor

	invoke  glMaterialfv, GL_FRONT_AND_BACK, GL_SPECULAR,  matSpec
	invoke  glMaterialf,  GL_FRONT_AND_BACK, GL_SHININESS, [matShine]
	invoke  glLightfv,    GL_LIGHT0, GL_SPECULAR, lightSpec
	invoke  glLightModeli, GL_LIGHT_MODEL_LOCAL_VIEWER, 1

	invoke glFogi,GL_FOG_MODE,GL_LINEAR
	invoke glFogf,GL_FOG_START,30.0
	invoke glFogf,GL_FOG_END,40.0
	;invoke glFogi,GL_FOG_MODE,GL_EXP2
	;invoke glFogf,GL_FOG_DENSITY,0.0175

	stdcall objMalloc,CUBE_VERTICES_COUNT  ,pVertPoolCube	,pNormPoolCube	,vertices	,cubeVertP
	stdcall objMalloc,SIGN_VERT_COUNT      ,pVertPoolSign	,pNormPoolSign	,signVertices	,signVertP
	stdcall objMalloc,LSIGN_VERT_COUNT     ,pVertPoolLSign	,pNormPoolLSign	,LsignVertices	,LsignVertP
	stdcall objMalloc,BLIN_VERT_COUNT      ,pVertPoolBlin	,pNormPoolBlin	,blinVertices	,blinVertP
	stdcall objMalloc,PLANE_VERT_COUNT     ,pVertPoolPlane  ,pNormPoolPlane ,planeVertices  ,planeVertP
	stdcall objMalloc,APLANE_VERT_COUNT    ,pVertPoolAPlane ,pNormPoolAPlane,AplaneVertices ,AplaneVertP

	stdcall	colMalloc,CUBE_VERTICES_COUNT,pColPoolCube,cubeColor
	stdcall colMalloc,CUBE_VERTICES_COUNT,pColPoolACube,AcubeColor
	stdcall colMalloc,SIGN_VERT_COUNT,pColPoolSigns,signColor
	stdcall colMalloc,BLIN_VERT_COUNT,pColPoolBlin,blinColor
	stdcall colMalloc,PLANE_VERT_COUNT,pColPoolPlane,planeColor
	stdcall colMalloc,APLANE_VERT_COUNT,pColPoolAPlane,AplaneColor
	stdcall colMalloc,SIGN_VERT_COUNT,pColPoolASign,signAColor

	lea esi,[msg]
.cycle:
        invoke  GetMessage, esi, ebx, ebx, ebx
        invoke  DispatchMessage, esi
        jmp     .cycle
endp

proc changeSize
	invoke GetClientRect,[hWindow],clientRect
    	invoke glViewport,0,0,[clientRect.right],[clientRect.bottom]

    	invoke glMatrixMode,GL_PROJECTION
    	fild  [clientRect.right]
    	fidiv [clientRect.bottom]
    	fstp  [aspect]
    	stdcall Matrix_Projection,[aspect]
	invoke glMatrixMode,GL_MODELVIEW
	
	ret
endp

proc objMalloc uses ebx esi edi,count,poolVert,poolNorm,verts,pVerts
	mov esi,[pVerts]
	mov edi,[poolVert]
	mov ecx,[count]
.fillObj:
	movzx eax,byte[esi]
	mov ebx,[verts]
	imul eax,12
	push esi
	lea esi,[ebx+eax]
	movsd
	movsd
	movsd
	pop esi
	inc esi
	loop .fillObj

	mov edi,[poolNorm]
	mov esi,[poolVert]
	mov eax,[count]
	xor edx,edx
	push 3
	pop ecx
	div ecx
	xchg eax,ecx
.fillNorm:
	stdcall NormVert,esi,edi
	add esi,36
	add edi,36
	loop .fillNorm
	ret
endp

proc colMalloc uses esi edi,count,pool,color
	mov esi,[color]
	mov edi,[pool]
	mov ecx,[count]
.fillCol:
	push esi
	movsd
	movsd
	movsd
	pop esi
	loop .fillCol
	ret
endp

proc Draw uses ebx esi edi
	
	locals
		stepZ		dd	-0.1
	endl

	invoke GetTickCount

	mov [currentTime],eax

	sub eax,[time]
	cmp eax,10
	jle .Skip

	mov eax,[currentTime]
	mov [time],eax

	cmp [DEBUG_paused],1
	je .DEBUG_pause

	fld [curRowZ]
	ftst
	fnstsw ax   
	sahf  
	ja .Reset


	fsub [stepZ]
	fstp [curRowZ]
	mov eax,[timer]
	add eax,[drop]
	test eax,eax
	jnz .skipSpin
	fld [spin]
	fadd [spinStep]
	fstp[spin]
.skipSpin:
	fld [angleRoll]
	fld [rollStep]
	faddp
	fstp [angleRoll]
	jmp .Skip

.Reset:
	mov byte[doneInter],0
	mov dword[angle],90.0
	mov dword[drop],0
	mov dword[spin],0
	mov dword[angleRoll],0
	mov dword[stepAngle],2.1

	fstp st0
	fld [minus9]
	fstp [curRowZ]
	mov esi,dword[codeObjs]
	movzx ebx,byte[codeEmpty]

	xor edi,edi
	xor edx,edx
	push 5
	pop ecx
.loopShift:
	mov eax,dword[codeObjs+edi+4]
	mov dword[codeObjs+edi],eax
	movzx eax,byte[codeEmpty+edx+1]
	mov [codeEmpty+edx],al
	add edi,4
	inc edx
	loop .loopShift

	mov dword[codeObjs+20],esi
	mov [codeEmpty+5],bl

	;movzx ebx,byte[codeObjs+3]
	;movzx eax,byte[codeObjs+ebx]
	stdcall RandomMov
	mov [codeObjs+3],al
	movzx ebx,byte[codeObjs+eax]
	test ebx,ebx
	jnz .knownRow
	movzx eax,[codeEmpty]
	xchg eax,ebx
.knownRow:
	;mov [xCodePlayer],dl
	xchg eax,ebx

	mov [xCodePlayer],al

	dec eax
	dec eax
	mov [temp],eax

	fld [stepX]
	fild [temp]
	fmulp
	fstp[xGoal]


.Skip:
	stdcall InterMovement,dword[camera.x],[xGoal]

	mov ebx,dword[curRowZ]
	mov dword[curZ],ebx

	xor ebx,ebx

	mov esi,codeObjs

	invoke  glClearColor, ebx, 0.7, 0.9, 1.0
	invoke  glClear, GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT

	invoke  glMatrixMode, GL_MODELVIEW
	invoke  glLoadIdentity
	invoke glLightfv,GL_LIGHT0,GL_POSITION,lightPos
	invoke glLightfv,GL_LIGHT0,GL_DIFFUSE,lightDif
	invoke glLightfv, GL_LIGHT0, GL_AMBIENT, lightAmb

	stdcall Matrix_LookAtNormal
	
	invoke  glEnableClientState, GL_VERTEX_ARRAY
	invoke  glEnableClientState, GL_COLOR_ARRAY
	invoke  glEnableClientState, GL_NORMAL_ARRAY
	mov [loopCount],4
.loopSpawn:
	stdcall spawnObj,0,ebx,[curZ],CUBE_VERTICES_COUNT,pVertPoolCube,pColPoolACube,pNormPoolCube,0.5,0.5,1.2

	stdcall spawnObj,dword [esi],ebx,[curZ],CUBE_VERTICES_COUNT,pVertPoolCube,pColPoolCube,pNormPoolCube,ebx,ebx,ebx
	
	stdcall spawnObj,dword [esi+1], ebx,[curZ],SIGN_VERT_COUNT,pVertPoolSign,pColPoolSigns,pNormPoolSign,ebx,ebx,ebx
	stdcall spawnBlins,ebx,dword[esi+1],ebx,[curZ]
	
	invoke glVertexPointer, 3, GL_FLOAT, ebx,pVertPoolLSign
	invoke glColorPointer,3,GL_FLOAT,ebx,pColPoolSigns
	invoke  glNormalPointer ,GL_FLOAT, ebx, pNormPoolLSign
	
	stdcall spawnObj,dword [esi+2],ebx,[curZ],LSIGN_VERT_COUNT,pVertPoolLSign,pColPoolSigns,pNormPoolLSign,ebx,ebx,ebx
	push 1
	pop edx
	stdcall spawnBlins,edx,dword[esi+2],ebx,[curZ]
	
	stdcall spawnObj,4,ebx,[curZ],CUBE_VERTICES_COUNT,pVertPoolCube,pColPoolACube,pNormPoolCube,0.5,0.5,1.2
	add esi,4
	
	fld[curZ]
	fld[minus9]
	faddp
	fstp[curZ]
	dec byte[loopCount]
	jnz .loopSpawn

	movzx ebx,byte[codeObjs+3]

	movzx eax,[codeObjs+ebx]
	test eax,eax
	jz .skipInter

	cmp dword[timer],0
	je .noActJump
	
	mov eax,[currentTime]
	stdcall jump,eax

	mov eax,[currentTime]
	sub eax,[timer]
	cmp eax,[animTime]
	jbe .skipInter

	mov dword[timer],0
	mov byte[doneInter],1
	jmp .skipInter
.noActJump:
	cmp ebx,1
	je .tryStartJump

	mov byte[doneInter],0
	fldz
	fstp[yPlayer]


	cmp ebx,2
	jne .skipInter
	cmp [doneInter],1
	je .skipInter

	mov dword[stepAngle],0

	fld[curRowZ]
	fcomp dword[minus2]
	fnstsw ax
	sahf
	ja .skipInter


	stdcall roll,[angleRoll]
	jmp .skipInter
.tryStartJump:
	cmp byte[doneInter],1
	je .skipInter

	mov [stepAngle],2.1

	fld[curRowZ]
	fcomp dword[minus2]
	fnstsw ax
	sahf
	ja .skipInter

	mov eax,[currentTime]
	mov [timer],eax
	stdcall jump,eax

.skipInter:
	xor ebx,ebx
	invoke	glVertexPointer, 3,GL_FLOAT,ebx,pVertPoolBlin
	invoke	glColorPointer,3,GL_FLOAT,ebx,pColPoolBlin
	invoke  glNormalPointer,GL_FLOAT,ebx,pNormPoolBlin
	
	invoke glPushMatrix
	invoke glTranslatef,[camera.x],[yPlayer],[zPlayer]
	invoke glRotatef,[angle],ebx,1.0,ebx
	invoke glRotatef,[spin],ebx,ebx,1.0
	invoke glRotatef,[drop],1.0,ebx,ebx
	invoke glScalef,5.0,5.0,5.0
	invoke glDrawArrays,GL_TRIANGLES,ebx,BLIN_VERT_COUNT
	invoke glPopMatrix

	invoke glDisable,GL_FOG
	invoke glVertexPointer,3,GL_FLOAT,ebx,pVertPoolPlane
	invoke glColorPointer,3,GL_FLOAT,ebx,pColPoolPlane
	invoke glNormalPointer,GL_FLOAT,ebx,pNormPoolPlane
	invoke glDrawArrays, GL_TRIANGLES, ebx, PLANE_VERT_COUNT

	push 3
	pop esi
	fld [stepX]
	fld[matSpec]
	faddp
	fstp[xRail]

	fld [FOV]
	fstp[temp]

.loopRails:		
	invoke glVertexPointer,3,GL_FLOAT,ebx,pVertPoolAPlane
	invoke glColorPointer,3,GL_FLOAT,ebx,pColPoolAPlane
	invoke glNormalPointer,GL_FLOAT,ebx,pNormPoolAPlane

	invoke glPushMatrix
	invoke glTranslatef,[xRail],ebx,[temp]
	invoke glDrawArrays,GL_TRIANGLES,ebx,APLANE_VERT_COUNT
	invoke glPopMatrix
	
	invoke glVertexPointer,3,GL_FLOAT,ebx,pVertPoolSign
	invoke glColorPointer,3,GL_FLOAT,ebx,pColPoolASign
	invoke glNormalPointer,GL_FLOAT,ebx,pNormPoolSign

	push 50
	pop edi
	push dword[temp]
	push dword[xRail]
	mov [temp],45.0
	fld[temp]
	fld[curZ]
	faddp
	fstp[temp]

	fld[xRail]
	fld[oneHalf]
	fsubp
	fstp[xRail]
.loopShpaly:
	invoke glPushMatrix
	invoke glTranslatef,[xRail],dword -1.8,[temp]
	invoke glDrawArrays,GL_TRIANGLES,ebx,SIGN_VERT_COUNT
	invoke glPopMatrix

	fld[temp]
	fld1
	fsubp
	fstp[temp]

	dec edi
	jnz .loopShpaly
	
	pop dword[xRail]
	pop dword[temp]

	invoke glVertexPointer,3,GL_FLOAT,ebx,pVertPoolAPlane
	invoke glColorPointer,3,GL_FLOAT,ebx,pColPoolAPlane
	invoke glNormalPointer,GL_FLOAT,ebx,pNormPoolAPlane
	
	fld [xRail]
	fld [matSpec+8]
	fsubp
	fstp[xRail]
	
	invoke glPushMatrix
	invoke glTranslatef,[xRail],ebx,[temp]
	invoke glDrawArrays,GL_TRIANGLES,ebx,APLANE_VERT_COUNT
	invoke glPopMatrix
	
	fld [xRail]
	fld [lightPos+4]
	fsubp
	fstp[xRail]
	
	
	dec esi
	jnz .loopRails

	invoke glEnable,GL_FOG

	invoke  glDisableClientState, GL_VERTEX_ARRAY
	invoke  glDisableClientState, GL_COLOR_ARRAY
	invoke  glDisableClientState, GL_NORMAL_ARRAY

	invoke  SwapBuffers, [hdc]	
.DEBUG_pause:
	ret
endp

proc jump curTime
	fld [angle]
	fadd[stepAngle]
	fstp[angle]
	fild[curTime]
	fild[timer]
	fsubp
	fild [animTime]
	fdivp
	fst [f]
	fldz
	fcomip st0,st1
	fstp st0
	jbe .notNeg
	xor eax,eax
	mov [f],eax
	jmp .high
.notNeg:
	fld1
	fld[f]
	fcomip st0,st1
	fstp st0
	jbe .high
	fld1
	fstp[f]
.high:
	fld1
	fsub[f]
	fld [f]
	fmulp st1,st0
	fmul[jumpHeight]
	fadd st0,st0
	fadd st0,st0
	fstp[yPlayer]
	ret
endp

proc roll curAngle
	fld[curAngle]
	fsin
	fabs
	fld [rightAngle]
	fmulp
	fstp[drop]
	ret
endp

proc InterMovement curX,goalX
	fld[curX]
	fld[magick]
	fmulp
	
	fld[goalX]
	fld1
	fld[magick]
	fsubp
	fmulp

	faddp
	fstp[camera.x];caution, hardcoded
	;fstp[target.x]
	ret
endp

proc RandomMov uses ebx
	invoke GetTickCount
	mov [timeRand],eax
	movzx eax,byte[codeObjs]
	test eax,eax
	jz .randomCrate
	mov eax,[timeRand]
	shr eax,1
	jc .long
	push 1
	pop eax
	ret
.long:
	push 2
	pop eax
	ret
.randomCrate:
	xor edx,edx
	mov eax,[timeRand]
	push 67
	pop ebx
	mul ebx
	xor edx,edx
	push 3
	pop ebx
	div ebx
	xchg eax,edx
	ret
endp

proc spawnObj uses ebx,xCode,y,z,count,vertPool,colPool,normPool,scaleX,scaleY,scaleZ
	movzx eax,byte [xCode]
	add eax,[scaleX]
	test eax,eax
	jz .skip

	sub eax,[scaleX]

	dec eax
	dec eax
	mov [temp],eax

	fld [stepX]
	fimul [temp]
	fstp  [temp]

	xor ebx,ebx

	invoke glVertexPointer,3,GL_FLOAT,ebx,[vertPool]
	invoke glColorPointer,3,GL_FLOAT,ebx,[colPool]
	invoke glNormalPointer,GL_FLOAT,ebx,[normPool]

	invoke glPushMatrix
	invoke glTranslatef,[temp],[y],[z]
	mov eax,[scaleX]
	test eax,eax
	jz .noScale
	invoke glScalef,[scaleX],[scaleY],[scaleZ]
.noScale:
	invoke glDrawArrays, GL_TRIANGLES, ebx, [count]
	invoke glPopMatrix

.skip:
	ret
endp

proc spawnBlins uses ebx edi,type,xCode,y,z
	movzx eax,byte[xCode]
	test eax,eax
	jz .skip


	xor ebx,ebx

	mov ebx,[type]
	test ebx,ebx
	fld [y]
	jz .higher
	fstp [yNew]
	jmp .loadZ
.higher:
	fld1
	fld1
	faddp
	faddp
	fstp[yNew]
.loadZ:
	fld [z]
	fld1
	fsubp
	fstp[zNew]
	
	push 3
	pop edi
.loopSpawn:
	test ebx,ebx
	jnz .updZ
	
	fld[yNew]
	fld[stepBlin]
	mov eax,edi
	shr eax,1
	jnc .up
	fsubp
	jmp .loadY
.up:
	faddp
.loadY:
	fstp[yNew]
.updZ:
	fld [zNew]
	fld [stepBlin];
	faddp
	fstp[zNew]
	
	movzx eax,byte[xCode]
	cmp al,byte[xCodePlayer]
	jne .skipChecking
	fld [zNew]
	fld [zPlayer]
	fcomip st0,st1
	fstp st0

	jb .SkipSpawn
.skipChecking:
	
	stdcall spawnObj,dword[xCode],dword[yNew],dword[zNew],BLIN_VERT_COUNT,pVertPoolBlin,pColPoolBlin,pNormPoolBlin,ebx,ebx,ebx
.SkipSpawn:	
	dec edi
	jnz .loopSpawn
.skip:
	ret
endp


proc WindowProc uses ebx esi edi, hwnd,wmsg,wparam,lparam
        xor ebx,ebx

	mov eax,[wmsg]

	JumpIf	WM_PAINT,	.Paint
	JumpIf 	WM_DESTROY,	.Exit
	JumpIf  WM_KEYDOWN,	.KeyDown
	JumpIf  WM_SIZE,	.Size

	invoke DefWindowProc,[hwnd],[wmsg],[wparam],[lparam]
	jmp .finish
.Paint:
	stdcall Draw
	jmp .finishZero
.KeyDown:
	mov eax,[wparam]
	JumpIf VK_ESCAPE,	.Exit
	JumpIf 'W',		.Pause
	JumpIf 'T',		.Resume
	jmp .finishZero
.Pause:
	mov dword[DEBUG_paused],1
	jmp .finishZero
.Resume:
	mov dword[DEBUG_paused],ebx
	jmp .finishZero
.Size:
	stdcall changeSize
	jmp .finishZero
.Exit:
	invoke ExitProcess,ebx
.finishZero:
	xor eax,eax
	ret
.finish:
        ret
endp

spin		dd	?

timeRand	dd	?

loopCount	db	?

msg 		MSG	?		
clientRect	RECT 	?

xGoal		dd	?

drop		dd	?
angleRoll	dd	?

timer		dd	?
doneInter	db	?

yPlayer		dd	?

DEBUG_paused	dd	?

stepAngle	dd	?

curZ		dd	?
currentTime 	dd 	?

hWindow dd	?
time    dd	?
hdc 	dd	?
aspect  dd	?

temp		dd	?

zNew	dd	?
yNew	dd	?

f	dd	?

xRail		dd	?

pVertPoolCube	dd 	CUBE_VERTICES_COUNT*3	dup(?)
pVertPoolSign	dd	SIGN_VERT_COUNT*3	dup(?)
pVertPoolLSign	dd	LSIGN_VERT_COUNT*3 	dup(?)
pVertPoolBlin	dd	BLIN_VERT_COUNT*3	dup(?)
pVertPoolPlane	dd	PLANE_VERT_COUNT*3	dup(?)
pVertPoolAPlane dd	APLANE_VERT_COUNT*3	dup(?)
pColPoolCube	dd	CUBE_VERTICES_COUNT*3	dup(?)
pColPoolACube	dd 	CUBE_VERTICES_COUNT*3	dup(?)
pColPoolSigns   dd	SIGN_VERT_COUNT*3	dup(?)
pColPoolBlin	dd	BLIN_VERT_COUNT*3 	dup(?)
pColPoolPlane	dd	PLANE_VERT_COUNT*3	dup(?)
pColPoolAPlane	dd	APLANE_VERT_COUNT*3	dup(?)
pColPoolASign	dd	SIGN_VERT_COUNT*3	dup(?)
pNormPoolCube   dd	CUBE_VERTICES_COUNT*3 	dup(?)
pNormPoolSign	dd	SIGN_VERT_COUNT*3	dup(?)
pNormPoolLSign 	dd	LSIGN_VERT_COUNT*3	dup(?)
pNormPoolBlin	dd	BLIN_VERT_COUNT*3 	dup(?)
pNormPoolPlane	dd	PLANE_VERT_COUNT*3	dup(?)
pNormPoolAPlane dd	APLANE_VERT_COUNT*3	dup(?)

