PLANE_VERT_COUNT   =3*2
APLANE_VERT_COUNT  =8*3 

pln0	equ	-7.0,-0.5, 50.0
pln1	equ	 7.0,-0.5, 50.0
pln2	equ	 7.0,-0.5,-50.0
pln3 	equ	-7.0,-0.5,-50.0

pln4	equ	 0.1,-0.75,-100.0
pln5 	equ	 0.0,-0.75,-100.0
pln6 	equ	 0.0,-0.25,-100.0
pln7	equ	 0.1,-0.25,-100.0
pln8	equ 	 0.1,-0.75, 100.0
pln9	equ 	 0.0,-0.75, 100.0
pln10	equ	 0.0,-0.25, 100.0
pln11	equ	 0.1,-0.25, 100.0

planeVertices	dd	pln0,pln1,pln2,pln3

planeVertP	db	0,1,2,\
			0,2,3

AplaneVertices	dd 	pln4,pln5,pln6,pln7,pln8,pln9,pln10,pln11

AplaneVertP	db	0,4,1,\
			4,5,1,\
			2,1,5,\
			5,6,2,\
			2,6,3,\
			6,7,3,\
			0,3,7,\
			0,7,4

planeColor	dd	0.75,0.75,0.75
AplaneColor	dd	0.9,0.9,0.9
