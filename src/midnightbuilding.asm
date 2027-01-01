; ==========================================================================
; Midnight Building - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x8010
;   0x8000..0x8010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB..............

; ======================================================================
; CODIGO 0x8010..0x86d3  (1731 bytes)
; ======================================================================


inicio_1:		; al principio de verdad
	jp inicio		;8010   ; La pantalla, los dibujos en los tres tercios, los colores y el record

; ----------------------------------------------------------------------
; ===== MOVERSE POR EL PLANO =====
; ----------------------------------------------------------------------
cabe_arriba:		; HL, la casilla; C y B, la linea y la columna. Deja la respuesta en E032
	call no_puede		;8013   ; de momento, no
	ld a,c			;8016
	cp 000h		;8017
	ret z			;8019
	and 007h		;801a   ; justo en una casilla?
	jr z,arriba_desde_una_casilla		;801c
	ld a,b			;801e
	and 007h		;801f   ; ¿justo en una casilla?
	jr z,entre_dos_arriba		;8021
	ld a,(hl)			;8023
	cp 004h		;8024   ; menos de 4, pared
	ret c			;8026
	inc hl			;8027   ; ocupa dos casillas
	ld a,(hl)			;8028
	cp 004h		;8029   ; ¿pared?
	ret c			;802b
entre_dos_arriba:
	jp puede_sin_cambiar		;802c
sube_cuatro_puntos:
	dec c			;802f
	dec c			;8030
	dec c			;8031
	dec c			;8032
	ld (iy+000h),c		;8033   ; este: su linea
	ld (iy+001h),b		;8036   ; este: su columna
	ld a,(0e014h)		;8039   ; el dibujo del otro paso, o lo que queda de cortinilla
	ld hl,(0e02fh)		;803c   ; cual de los sprites se mueve
	call pon_el_sprite		;803f   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ret			;8042
arriba_desde_una_casilla:
	ld de,0ffe0h		;8043   ; la casilla de encima
	add hl,de			;8046
	ld a,(hl)			;8047
	cp 004h		;8048   ; ¿pared?
	jr c,esquiva_hacia_la_derecha		;804a
	ld a,b			;804c
	and 007h		;804d   ; ¿justo en una casilla?
	jr z,pasa_arriba		;804f
	inc hl			;8051
	ld a,(hl)			;8052
	cp 004h		;8053   ; ¿pared?
	jr c,esquiva_hacia_la_izquierda		;8055   ; Solo el ladron: si medio cuerpo choca, se aparta
	dec hl			;8057
pasa_arriba:
	jp puede_y_cambia		;8058
esquiva_hacia_la_izquierda:		; Solo el ladron: si medio cuerpo choca, se aparta
	ld a,(0e04eh)		;805b   ; FFh, se mueve un guardia; 0, el ladron
	cp 0ffh		;805e   ; los guardias, no
	ret z			;8060
	ld l,(ix+000h)		;8061   ; este: su casilla
	ld h,(ix+001h)		;8064   ; este: su casilla
	call mueve_a_la_izquierda		;8067
	call no_puede		;806a   ; de momento, no
	ld l,(ix+000h)		;806d   ; este: su casilla
	ld h,(ix+001h)		;8070   ; este: su casilla
	ld c,(iy+000h)		;8073   ; este: su linea
	ld b,(iy+001h)		;8076   ; este: su columna
	ld de,0ffe0h		;8079   ; una casilla hacia arriba
	add hl,de			;807c
	jr pasa_arriba		;807d
esquiva_hacia_la_derecha:
	ld a,(0e04eh)		;807f   ; FFh, se mueve un guardia; 0, el ladron
	cp 0ffh		;8082   ; ¿es un guardia?
	ret z			;8084
	ld a,b			;8085
	and 007h		;8086   ; ¿justo en una casilla?
	ret z			;8088
	inc hl			;8089
	ld a,(hl)			;808a
	cp 004h		;808b   ; ¿pared?
	ret c			;808d
	ld l,(ix+000h)		;808e   ; este: su casilla
	ld h,(ix+001h)		;8091   ; este: su casilla
	call mueve_a_la_derecha		;8094
	call no_puede		;8097   ; de momento, no
	call pinta_lo_iluminado		;809a   ; y la luz con el
	call apaga_lo_que_queda_atras		;809d   ; Una columna o una linea
	ld l,(ix+000h)		;80a0   ; este: su casilla
	ld h,(ix+001h)		;80a3   ; este: su casilla
	ld c,(iy+000h)		;80a6   ; este: su linea
	ld b,(iy+001h)		;80a9   ; este: su columna
	ld de,0ffe0h		;80ac   ; una casilla hacia arriba
	add hl,de			;80af
	jp puede_y_cambia		;80b0
sube_y_cambia_de_casilla:
	ld (ix+000h),l		;80b3   ; este: su casilla
	ld (ix+001h),h		;80b6   ; este: su casilla
	dec c			;80b9
	dec c			;80ba
	dec c			;80bb
	dec c			;80bc
	ld (iy+000h),c		;80bd   ; este: su linea
	ld (iy+001h),b		;80c0   ; este: su columna
	ld a,(0e013h)		;80c3   ; el dibujo de un paso, o lo que queda de cortinilla
	ld hl,(0e02fh)		;80c6   ; cual de los sprites se mueve
	call pon_el_sprite		;80c9   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ld a,l			;80cc
	cp 000h		;80cd   ; ¿0?
	ret nz			;80cf
	ld a,010h		;80d0   ; la luz se corre hacia arriba
	ld (0e031h),a		;80d2   ; hacia donde ha pasado de casilla: 10 arriba, 20 abajo, 30 derecha, 40 izquierda
	ret			;80d5
cabe_abajo:
	call no_puede		;80d6   ; de momento, no
	ld a,c			;80d9
	cp 098h		;80da   ; el fondo
	ret z			;80dc
	and 007h		;80dd   ; ¿justo en una casilla?
	jr nz,abajo_entre_casillas		;80df
	ld de,00020h		;80e1   ; la casilla de debajo
	add hl,de			;80e4
	ld a,(hl)			;80e5
	cp 004h		;80e6   ; ¿pared?
	jr c,esquiva_abajo_a_la_derecha		;80e8
	ld a,b			;80ea
	and 007h		;80eb   ; ¿justo en una casilla?
	jr z,entre_dos_abajo		;80ed
	inc hl			;80ef
	ld a,(hl)			;80f0
	cp 004h		;80f1   ; ¿pared?
	jr c,esquiva_abajo_a_la_izquierda		;80f3
entre_dos_abajo:
	jp puede_sin_cambiar		;80f5
esquiva_abajo_a_la_izquierda:
	ld a,(0e04eh)		;80f8   ; FFh, se mueve un guardia; 0, el ladron
	cp 0ffh		;80fb   ; ¿es un guardia?
	ret z			;80fd
	ld l,(ix+000h)		;80fe   ; este: su casilla
	ld h,(ix+001h)		;8101   ; este: su casilla
	call mueve_a_la_izquierda		;8104
	call no_puede		;8107   ; de momento, no
	ld c,(iy+000h)		;810a   ; este: su linea
	ld b,(iy+001h)		;810d   ; este: su columna
	jr entre_dos_abajo		;8110
esquiva_abajo_a_la_derecha:
	ld a,(0e04eh)		;8112   ; FFh, se mueve un guardia; 0, el ladron
	cp 0ffh		;8115   ; ¿es un guardia?
	ret z			;8117
	ld a,b			;8118
	and 007h		;8119   ; ¿justo en una casilla?
	ret z			;811b
	inc hl			;811c
	ld a,(hl)			;811d
	cp 004h		;811e   ; ¿pared?
	ret c			;8120
	ld l,(ix+000h)		;8121   ; este: su casilla
	ld h,(ix+001h)		;8124   ; este: su casilla
	call mueve_a_la_derecha		;8127
	call no_puede		;812a   ; de momento, no
	call pinta_lo_iluminado		;812d   ; Nueve casillas por nueve, alrededor del ladron
	call apaga_lo_que_queda_atras		;8130   ; Una columna o una linea
	ld c,(iy+000h)		;8133   ; este: su linea
	ld b,(iy+001h)		;8136   ; este: su columna
	jp puede_sin_cambiar		;8139
baja_cuatro_puntos:
	inc c			;813c
	inc c			;813d
	inc c			;813e
	inc c			;813f
	ld (iy+000h),c		;8140   ; este: su linea
	ld (iy+001h),b		;8143   ; este: su columna
	ld a,(0e014h)		;8146   ; el dibujo del otro paso, o lo que queda de cortinilla
	ld hl,(0e02fh)		;8149   ; cual de los sprites se mueve
	jp pon_el_sprite		;814c   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
abajo_entre_casillas:
	ld de,00020h		;814f   ; un renglon de la pantalla
	add hl,de			;8152
	ld a,(hl)			;8153
	cp 004h		;8154   ; ¿pared?
	ret c			;8156
	jp puede_y_cambia		;8157
baja_y_cambia_de_casilla:
	ld (ix+000h),l		;815a   ; este: su casilla
	ld (ix+001h),h		;815d   ; este: su casilla
	inc c			;8160
	inc c			;8161
	inc c			;8162
	inc c			;8163
	ld (iy+000h),c		;8164   ; este: su linea
	ld (iy+001h),b		;8167   ; este: su columna
	ld a,(0e013h)		;816a   ; el dibujo de un paso, o lo que queda de cortinilla
	ld hl,(0e02fh)		;816d   ; cual de los sprites se mueve
	call pon_el_sprite		;8170   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ld a,l			;8173
	cp 000h		;8174   ; ¿0?
	ret nz			;8176
	ld a,020h		;8177   ; la luz se corre hacia abajo
	ld (0e031h),a		;8179   ; hacia donde ha pasado de casilla: 10 arriba, 20 abajo, 30 derecha, 40 izquierda
	ret			;817c
cabe_a_la_derecha:
	call no_puede		;817d   ; de momento, no
	ld a,b			;8180
	cp 0f8h		;8181   ; el borde
	ret nc			;8183
	ld a,b			;8184
	and 007h		;8185   ; ¿justo en una casilla?
	jr nz,derecha_entre_casillas		;8187
	ld a,c			;8189
	and 007h		;818a   ; ¿justo en una casilla?
	jr z,derecha_desde_una_casilla		;818c
	inc hl			;818e
	ld a,(hl)			;818f
	cp 004h		;8190   ; ¿pared?
	jr c,esquiva_derecha_hacia_abajo		;8192
	ld de,00020h		;8194   ; un renglon de la pantalla
	add hl,de			;8197
	ld a,(hl)			;8198
	cp 004h		;8199   ; ¿pared?
	jr c,esquiva_derecha_hacia_arriba		;819b
	jr entre_dos_derecha		;819d
derecha_desde_una_casilla:
	inc hl			;819f
	ld a,(hl)			;81a0
	cp 004h		;81a1   ; ¿pared?
	ret c			;81a3
entre_dos_derecha:
	jp puede_sin_cambiar		;81a4
esquiva_derecha_hacia_arriba:
	ld a,(0e04eh)		;81a7   ; FFh, se mueve un guardia; 0, el ladron
	cp 0ffh		;81aa   ; ¿es un guardia?
	ret z			;81ac
	ld l,(ix+000h)		;81ad   ; este: su casilla
	ld h,(ix+001h)		;81b0   ; este: su casilla
	call mueve_arriba		;81b3
	call no_puede		;81b6   ; de momento, no
	ld b,(iy+001h)		;81b9   ; este: su columna
	ld c,(iy+000h)		;81bc   ; este: su linea
	jr entre_dos_derecha		;81bf
esquiva_derecha_hacia_abajo:
	ld a,(0e04eh)		;81c1   ; FFh, se mueve un guardia; 0, el ladron
	cp 0ffh		;81c4   ; ¿es un guardia?
	ret z			;81c6
	ld de,00020h		;81c7   ; un renglon de la pantalla
	add hl,de			;81ca
	ld a,(hl)			;81cb
	cp 004h		;81cc   ; ¿pared?
	ret c			;81ce
	ld l,(ix+000h)		;81cf   ; este: su casilla
	ld h,(ix+001h)		;81d2   ; este: su casilla
	call mueve_abajo		;81d5
	call no_puede		;81d8   ; de momento, no
	call pinta_lo_iluminado		;81db   ; Nueve casillas por nueve, alrededor del ladron
	call apaga_lo_que_queda_atras		;81de   ; Una columna o una linea
	ld c,(iy+000h)		;81e1   ; este: su linea
	ld b,(iy+001h)		;81e4   ; este: su columna
	jp puede_sin_cambiar		;81e7
cuatro_puntos_a_la_derecha:
	inc b			;81ea
	inc b			;81eb
	inc b			;81ec
	inc b			;81ed
	ld a,(0e014h)		;81ee   ; el dibujo del otro paso, o lo que queda de cortinilla
	ld hl,(0e02fh)		;81f1   ; cual de los sprites se mueve
	call pon_el_sprite		;81f4   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ld (iy+000h),c		;81f7   ; este: su linea
	ld (iy+001h),b		;81fa   ; este: su columna
	ret			;81fd
derecha_entre_casillas:
	inc l			;81fe
	ld a,(hl)			;81ff
	cp 004h		;8200   ; ¿pared?
	ret c			;8202
	jp puede_y_cambia		;8203
derecha_y_cambia_de_casilla:
	ld (ix+000h),l		;8206   ; este: su casilla
	ld (ix+001h),h		;8209   ; este: su casilla
	inc b			;820c
	inc b			;820d
	inc b			;820e
	inc b			;820f
	ld a,(0e013h)		;8210   ; el dibujo de un paso, o lo que queda de cortinilla
	ld hl,(0e02fh)		;8213   ; cual de los sprites se mueve
	call pon_el_sprite		;8216   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ld (iy+000h),c		;8219   ; este: su linea
	ld (iy+001h),b		;821c   ; este: su columna
	ld a,l			;821f
	cp 000h		;8220   ; ¿0?
	ret nz			;8222
	ld a,030h		;8223   ; la luz se corre a la derecha
	ld (0e031h),a		;8225   ; hacia donde ha pasado de casilla: 10 arriba, 20 abajo, 30 derecha, 40 izquierda
	ret			;8228
cabe_a_la_izquierda:
	call no_puede		;8229   ; de momento, no
	ld a,b			;822c
	cp 000h		;822d   ; el borde
	ret z			;822f
	ld a,b			;8230
	and 007h		;8231   ; ¿justo en una casilla?
	jr z,izquierda_desde_una_casilla		;8233
	jp puede_sin_cambiar		;8235
cuatro_puntos_a_la_izquierda:
	dec b			;8238
	dec b			;8239
	dec b			;823a
	dec b			;823b
	ld (iy+000h),c		;823c   ; este: su linea
	ld (iy+001h),b		;823f   ; este: su columna
	ld a,(0e014h)		;8242   ; el dibujo del otro paso, o lo que queda de cortinilla
	ld hl,(0e02fh)		;8245   ; cual de los sprites se mueve
	call pon_el_sprite		;8248   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ret			;824b
izquierda_desde_una_casilla:
	ld a,c			;824c
	and 007h		;824d   ; ¿justo en una casilla?
	jr z,izquierda_justa		;824f
	dec l			;8251
	ld a,(hl)			;8252
	cp 004h		;8253   ; ¿pared?
	jr c,esquiva_izquierda_hacia_abajo		;8255
	ld de,00020h		;8257   ; un renglon de la pantalla
	add hl,de			;825a
	ld a,(hl)			;825b
	cp 004h		;825c   ; ¿pared?
	jr c,esquiva_izquierda_hacia_arriba		;825e
	ld de,0ffe0h		;8260   ; una casilla hacia arriba
	add hl,de			;8263
	jr pasa_a_la_izquierda		;8264
izquierda_justa:
	dec l			;8266
	ld a,(hl)			;8267
	cp 004h		;8268   ; ¿pared?
	ret c			;826a
pasa_a_la_izquierda:
	jp puede_y_cambia		;826b
esquiva_izquierda_hacia_arriba:
	ld a,(0e04eh)		;826e   ; FFh, se mueve un guardia; 0, el ladron
	cp 0ffh		;8271   ; ¿es un guardia?
	ret z			;8273
	ld l,(ix+000h)		;8274   ; este: su casilla
	ld h,(ix+001h)		;8277   ; este: su casilla
	call mueve_arriba		;827a
	call no_puede		;827d   ; de momento, no
	ld l,(ix+000h)		;8280   ; este: su casilla
	ld h,(ix+001h)		;8283   ; este: su casilla
	ld c,(iy+000h)		;8286   ; este: su linea
	ld b,(iy+001h)		;8289   ; este: su columna
	dec l			;828c
	jp puede_y_cambia		;828d
esquiva_izquierda_hacia_abajo:
	ld a,(0e04eh)		;8290   ; FFh, se mueve un guardia; 0, el ladron
	cp 0ffh		;8293   ; ¿es un guardia?
	ret z			;8295
	ld de,00020h		;8296   ; un renglon de la pantalla
	add hl,de			;8299
	ld a,(hl)			;829a
	cp 004h		;829b   ; ¿pared?
	ret c			;829d
	ld l,(ix+000h)		;829e   ; este: su casilla
	ld h,(ix+001h)		;82a1   ; este: su casilla
	call mueve_abajo		;82a4
	call no_puede		;82a7   ; de momento, no
	call pinta_lo_iluminado		;82aa   ; Nueve casillas por nueve, alrededor del ladron
	call apaga_lo_que_queda_atras		;82ad   ; Una columna o una linea
	ld h,(ix+001h)		;82b0   ; este: su casilla
	ld l,(ix+000h)		;82b3   ; este: su casilla
	ld c,(iy+000h)		;82b6   ; este: su linea
	ld b,(iy+001h)		;82b9   ; este: su columna
	dec l			;82bc
	jp puede_y_cambia		;82bd
izquierda_y_cambia_de_casilla:
	ld (ix+000h),l		;82c0   ; este: su casilla
	ld (ix+001h),h		;82c3   ; este: su casilla
	dec b			;82c6
	dec b			;82c7
	dec b			;82c8
	dec b			;82c9
	ld (iy+000h),c		;82ca   ; este: su linea
	ld (iy+001h),b		;82cd   ; este: su columna
	ld a,(0e013h)		;82d0   ; el dibujo de un paso, o lo que queda de cortinilla
	ld hl,(0e02fh)		;82d3   ; cual de los sprites se mueve
	call pon_el_sprite		;82d6   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ld a,l			;82d9
	cp 000h		;82da   ; ¿0?
	ret nz			;82dc
	ld a,040h		;82dd   ; la luz se corre a la izquierda
	ld (0e031h),a		;82df   ; hacia donde ha pasado de casilla: 10 arriba, 20 abajo, 30 derecha, 40 izquierda
	ret			;82e2
pon_el_sprite:		; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	push hl			;82e3
	push bc			;82e4
	ld d,a			;82e5
	ld a,c			;82e6
	call 0004dh		;82e7   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;82ea
	ld a,b			;82eb
	call 0004dh		;82ec   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;82ef
	ld a,d			;82f0
	call 0004dh		;82f1   ; BIOS WRTVRM - Writes data in VRAM
	pop bc			;82f4
	pop hl			;82f5
	ret			;82f6
espera:
	push de			;82f7
	ld de,00900h		;82f8
otra_vuelta_de_espera:
	dec de			;82fb
	ld a,d			;82fc
	cp 000h		;82fd   ; ¿0?
	jr nz,otra_vuelta_de_espera		;82ff
	pop de			;8301
	ret			;8302
no_puede:
	xor a			;8303
	ld (0e032h),a		;8304   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	ret			;8307
puede_sin_cambiar:
	ld a,080h		;8308   ; el muro numero 128
	ld (0e032h),a		;830a   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	ret			;830d
puede_y_cambia:
	ld a,081h		;830e   ; el muro numero 129
	ld (0e032h),a		;8310   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	ret			;8313
ladron_arriba:
	ld a,001h		;8314   ; el muro numero 1
	ld (0e046h),a		;8316   ; hacia donde mira el ladron
mueve_arriba:
	call cabe_arriba		;8319   ; HL, la casilla; C y B, la linea y la columna. Deja la respuesta en E032
	xor a			;831c
	ld (0e013h),a		;831d   ; el dibujo de un paso, o lo que queda de cortinilla
	inc a			;8320   ; sin muro ahi, el de detras
	ld (0e014h),a		;8321   ; el dibujo del otro paso, o lo que queda de cortinilla
	ld a,(0e032h)		;8324   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	cp 080h		;8327   ; ¿sin cambiar de casilla?
	jp z,sube_cuatro_puntos		;8329
	cp 081h		;832c   ; ¿pasa a otra?
	jp z,sube_y_cambia_de_casilla		;832e
	ret			;8331
ladron_abajo:
	ld a,003h		;8332   ; el muro numero 3
	ld (0e046h),a		;8334   ; hacia donde mira el ladron
mueve_abajo:
	call cabe_abajo		;8337
	xor a			;833a
	ld (0e013h),a		;833b   ; el dibujo de un paso, o lo que queda de cortinilla
	inc a			;833e   ; sin muro ahi, el de detras
	ld (0e014h),a		;833f   ; el dibujo del otro paso, o lo que queda de cortinilla
	ld a,(0e032h)		;8342   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	cp 080h		;8345   ; ¿sin cambiar de casilla?
	jp z,baja_cuatro_puntos		;8347
	cp 081h		;834a   ; ¿pasa a otra?
	jp z,baja_y_cambia_de_casilla		;834c
	ret			;834f
ladron_a_la_derecha:
	ld a,002h		;8350   ; el muro numero 2
	ld (0e046h),a		;8352   ; hacia donde mira el ladron
mueve_a_la_derecha:
	call cabe_a_la_derecha		;8355
	ld a,004h		;8358   ; el muro numero 4
	ld (0e013h),a		;835a   ; el dibujo de un paso, o lo que queda de cortinilla
	inc a			;835d   ; sin muro ahi, el de detras
	ld (0e014h),a		;835e   ; el dibujo del otro paso, o lo que queda de cortinilla
	ld a,(0e032h)		;8361   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	cp 080h		;8364   ; ¿sin cambiar de casilla?
	jp z,cuatro_puntos_a_la_derecha		;8366
	cp 081h		;8369   ; ¿pasa a otra?
	jp z,derecha_y_cambia_de_casilla		;836b
	ret			;836e
ladron_a_la_izquierda:
	ld a,004h		;836f   ; el muro numero 4
	ld (0e046h),a		;8371   ; hacia donde mira el ladron
mueve_a_la_izquierda:
	call cabe_a_la_izquierda		;8374
	ld a,002h		;8377   ; el muro numero 2
	ld (0e014h),a		;8379   ; el dibujo del otro paso, o lo que queda de cortinilla
	inc a			;837c   ; sin muro ahi, el de detras
	ld (0e013h),a		;837d   ; el dibujo de un paso, o lo que queda de cortinilla
	ld a,(0e032h)		;8380   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	cp 080h		;8383   ; ¿sin cambiar de casilla?
	jp z,cuatro_puntos_a_la_izquierda		;8385
	cp 081h		;8388   ; ¿pasa a otra?
	jp z,izquierda_y_cambia_de_casilla		;838a
	ret			;838d

; ----------------------------------------------------------------------
; ===== COMO PERSIGUE UN GUARDIA =====
; ----------------------------------------------------------------------
prueba_arriba_y_abajo:		; Si esta cerrado por un lado, por el otro
	ld a,(0e035h)		;838e   ; FFh, no cabe hacia arriba
	cp 000h		;8391   ; ¿cabe?
	jp z,va_hacia_arriba		;8393
	ld a,(0e036h)		;8396   ; FFh, no cabe hacia abajo
	cp 000h		;8399   ; ¿cabe?
	jp z,va_hacia_abajo		;839b
	ld a,(0e001h)		;839e   ; la columna del ladron, en puntos
	cp b			;83a1   ; en la misma columna que el ladron?
	jp nz,primero_en_horizontal		;83a2
	call por_donde_cabe		;83a5   ; Pregunta por los cuatro lados y lo apunta
	ld a,(0e001h)		;83a8   ; la columna del ladron, en puntos
	cp b			;83ab
	jr nc,prueba_derecha_e_izquierda		;83ac   ; el ladron, a la derecha
	jr prueba_izquierda_y_derecha		;83ae
prueba_abajo_y_arriba:
	ld a,(0e036h)		;83b0   ; FFh, no cabe hacia abajo
	cp 000h		;83b3   ; ¿cabe?
	jp z,va_hacia_abajo		;83b5
	ld a,(0e035h)		;83b8   ; FFh, no cabe hacia arriba
	cp 000h		;83bb   ; ¿cabe?
	jp z,va_hacia_arriba		;83bd
	ld a,(0e001h)		;83c0   ; la columna del ladron, en puntos
	cp b			;83c3
	jp nz,primero_en_horizontal		;83c4
	call por_donde_cabe		;83c7   ; Pregunta por los cuatro lados y lo apunta
	ld a,(0e001h)		;83ca   ; la columna del ladron, en puntos
	cp b			;83cd
	jr nc,prueba_derecha_e_izquierda		;83ce
	jr prueba_izquierda_y_derecha		;83d0
prueba_derecha_e_izquierda:
	ld a,(0e037h)		;83d2   ; FFh, no cabe hacia la derecha
	cp 000h		;83d5   ; ¿cabe?
	jr z,va_a_la_derecha		;83d7
	ld a,(0e038h)		;83d9   ; FFh, no cabe hacia la izquierda
	cp 000h		;83dc   ; ¿cabe?
	jr z,va_a_la_izquierda		;83de
	ld a,(0e000h)		;83e0   ; la linea del ladron, en puntos
	cp c			;83e3   ; en la misma linea?
	jp nz,primero_en_vertical		;83e4
	call por_donde_cabe		;83e7   ; Pregunta por los cuatro lados y lo apunta
	ld a,(0e000h)		;83ea   ; la linea del ladron, en puntos
	cp c			;83ed
	jr nc,prueba_abajo_y_arriba		;83ee   ; el ladron, mas abajo
	jr prueba_arriba_y_abajo		;83f0   ; Si esta cerrado por un lado, por el otro
prueba_izquierda_y_derecha:
	ld a,(0e038h)		;83f2   ; FFh, no cabe hacia la izquierda
	cp 000h		;83f5   ; ¿cabe?
	jr z,va_a_la_izquierda		;83f7
	ld a,(0e037h)		;83f9   ; FFh, no cabe hacia la derecha
	cp 000h		;83fc   ; ¿cabe?
	jr z,va_a_la_derecha		;83fe
	ld a,(0e000h)		;8400   ; la linea del ladron, en puntos
	cp c			;8403
	jp nz,primero_en_vertical		;8404
	call por_donde_cabe		;8407   ; Pregunta por los cuatro lados y lo apunta
	ld a,(0e000h)		;840a   ; la linea del ladron, en puntos
	cp c			;840d
	jr nc,prueba_abajo_y_arriba		;840e
	jp prueba_arriba_y_abajo		;8410   ; Si esta cerrado por un lado, por el otro
va_hacia_arriba:
	ld a,001h		;8413   ; el muro numero 1
	ld (0e03ch),a		;8415   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	jp mueve_arriba		;8418
va_hacia_abajo:
	ld a,003h		;841b   ; el muro numero 3
	ld (0e03ch),a		;841d   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	jp mueve_abajo		;8420
va_a_la_derecha:
	ld a,002h		;8423   ; el muro numero 2
	ld (0e03ch),a		;8425   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	jp mueve_a_la_derecha		;8428
va_a_la_izquierda:
	ld a,004h		;842b
	ld (0e03ch),a		;842d   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	jp mueve_a_la_izquierda		;8430
por_donde_cabe:		; Pregunta por los cuatro lados y lo apunta
	push hl			;8433
	push bc			;8434
	ld b,004h		;8435
	ld hl,0e035h		;8437   ; FFh, no cabe hacia arriba
	xor a			;843a
borra_las_cuatro:
	ld (hl),a			;843b   ; FFh, no cabe hacia arriba
	inc hl			;843c
	djnz borra_las_cuatro		;843d
	pop bc			;843f
	pop hl			;8440
	push hl			;8441
	push bc			;8442
	call cabe_arriba		;8443   ; arriba
	pop bc			;8446
	pop hl			;8447
	ld a,(0e032h)		;8448   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	cp 000h		;844b   ; ¿no cabe?
	jr nz,mira_abajo		;844d
	ld a,0ffh		;844f
	ld (0e035h),a		;8451   ; FFh, no cabe hacia arriba
mira_abajo:
	push hl			;8454
	push bc			;8455
	call cabe_abajo		;8456
	pop bc			;8459
	pop hl			;845a
	ld a,(0e032h)		;845b   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	cp 000h		;845e   ; ¿no cabe?
	jr nz,mira_a_la_derecha		;8460
	ld a,0ffh		;8462
	ld (0e036h),a		;8464   ; FFh, no cabe hacia abajo
mira_a_la_derecha:
	push hl			;8467
	push bc			;8468
	call cabe_a_la_derecha		;8469
	pop bc			;846c
	pop hl			;846d
	ld a,(0e032h)		;846e   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	cp 000h		;8471   ; ¿no cabe?
	jr nz,mira_a_la_izquierda		;8473
	ld a,0ffh		;8475
	ld (0e037h),a		;8477   ; FFh, no cabe hacia la derecha
mira_a_la_izquierda:
	push hl			;847a
	push bc			;847b
	call cabe_a_la_izquierda		;847c
	pop bc			;847f
	pop hl			;8480
	ld a,(0e032h)		;8481   ; si puede: 0, no; 80h, entre dos casillas; 81h, pasa a otra
	cp 000h		;8484   ; ¿no cabe?
	ret nz			;8486
	ld a,0ffh		;8487
	ld (0e038h),a		;8489   ; FFh, no cabe hacia la izquierda
	ret			;848c
no_des_la_vuelta_arriba:		; Venia bajando: que no suba, salvo que no haya otra salida
	push af			;848d
	ld a,(0e036h)		;848e   ; FFh, no cabe hacia abajo
	cp 000h		;8491   ; ¿cabe?
	jr z,cierra_arriba		;8493
	ld a,(0e037h)		;8495   ; FFh, no cabe hacia la derecha
	cp 000h		;8498   ; ¿cabe?
	jr z,cierra_arriba		;849a
	ld a,(0e038h)		;849c   ; FFh, no cabe hacia la izquierda
	cp 000h		;849f   ; ¿cabe?
	jr z,cierra_arriba		;84a1
	xor a			;84a3
	ld (0e03ch),a		;84a4   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	pop af			;84a7
	ret			;84a8
cierra_arriba:
	ld a,0ffh		;84a9
	ld (0e035h),a		;84ab   ; FFh, no cabe hacia arriba
	pop af			;84ae
	ret			;84af
no_des_la_vuelta_abajo:
	push af			;84b0
	ld a,(0e035h)		;84b1   ; FFh, no cabe hacia arriba
	cp 000h		;84b4   ; ¿cabe?
	jr z,cierra_abajo		;84b6
	ld a,(0e037h)		;84b8   ; FFh, no cabe hacia la derecha
	cp 000h		;84bb   ; ¿cabe?
	jr z,cierra_abajo		;84bd
	ld a,(0e038h)		;84bf   ; FFh, no cabe hacia la izquierda
	cp 000h		;84c2   ; ¿cabe?
	jr z,cierra_abajo		;84c4
	xor a			;84c6
	ld (0e03ch),a		;84c7   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	pop af			;84ca
	ret			;84cb
cierra_abajo:
	ld a,0ffh		;84cc
	ld (0e036h),a		;84ce   ; FFh, no cabe hacia abajo
	pop af			;84d1
	ret			;84d2
no_des_la_vuelta_a_la_derecha:
	push af			;84d3
	ld a,(0e036h)		;84d4   ; FFh, no cabe hacia abajo
	cp 000h		;84d7   ; ¿cabe?
	jr z,cierra_la_derecha		;84d9
	ld a,(0e035h)		;84db   ; FFh, no cabe hacia arriba
	cp 000h		;84de   ; ¿cabe?
	jr z,cierra_la_derecha		;84e0
	ld a,(0e038h)		;84e2   ; FFh, no cabe hacia la izquierda
	cp 000h		;84e5   ; ¿cabe?
	jr z,cierra_la_derecha		;84e7
	xor a			;84e9
	ld (0e03ch),a		;84ea   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	pop af			;84ed
	ret			;84ee
cierra_la_derecha:
	ld a,0ffh		;84ef
	ld (0e037h),a		;84f1   ; FFh, no cabe hacia la derecha
	pop af			;84f4
	ret			;84f5
no_des_la_vuelta_a_la_izquierda:		; Mira dos veces abajo y ninguna arriba: un despiste
	push af			;84f6
	ld a,(0e036h)		;84f7   ; FFh, no cabe hacia abajo
	cp 000h		;84fa   ; ¿cabe?
	jr z,cierra_la_izquierda		;84fc
	ld a,(0e037h)		;84fe   ; FFh, no cabe hacia la derecha
	cp 000h		;8501   ; ¿cabe?
	jr z,cierra_la_izquierda		;8503
	ld a,(0e036h)		;8505   ; FFh, no cabe hacia abajo
	cp 000h		;8508   ; ¿cabe?
	jr z,cierra_la_izquierda		;850a
	xor a			;850c
	ld (0e03ch),a		;850d   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	pop af			;8510
	ret			;8511
cierra_la_izquierda:
	ld a,0ffh		;8512
	ld (0e038h),a		;8514   ; FFh, no cabe hacia la izquierda
	pop af			;8517
	ret			;8518
mueve_a_un_guardia:
	ld a,0ffh		;8519   ; es un guardia
	ld (0e04eh),a		;851b   ; FFh, se mueve un guardia; 0, el ladron
	call por_donde_cabe		;851e   ; Pregunta por los cuatro lados y lo apunta
	ld a,(0e000h)		;8521   ; la linea del ladron, en puntos
	sub c			;8524   ; la distancia en lineas
	jr nc,distancia_en_columnas		;8525
	cpl			;8527   ; las que no estan apretadas, a cero
	inc a			;8528
distancia_en_columnas:
	ld d,a			;8529
	ld a,(0e001h)		;852a   ; la columna del ladron, en puntos
	sub b			;852d
	jr nc,por_donde_primero		;852e
	cpl			;8530   ; las que no estan apretadas, a cero
	inc a			;8531
por_donde_primero:
	cp d			;8532   ; por donde este mas lejos
	jr z,primero_en_horizontal		;8533
	jr c,primero_en_horizontal		;8535
primero_en_vertical:
	call ya_lo_tiene		;8537   ; si esta encima, no sigue
	ld a,(0e03ch)		;853a   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	cp 000h		;853d   ; ¿empieza?
	jr z,hacia_arriba_o_hacia_abajo		;853f
	cp 001h		;8541   ; ¿iba hacia arriba?
	call z,no_des_la_vuelta_abajo		;8543
	cp 003h		;8546
	call z,no_des_la_vuelta_arriba		;8548   ; Venia bajando: que no suba, salvo que no haya otra salida
hacia_arriba_o_hacia_abajo:
	ld a,(0e000h)		;854b   ; la linea del ladron, en puntos
	cp c			;854e
	jr z,primero_en_horizontal		;854f
	jp nc,prueba_abajo_y_arriba		;8551
	jp prueba_arriba_y_abajo		;8554   ; Si esta cerrado por un lado, por el otro
primero_en_horizontal:
	call ya_lo_tiene		;8557   ; si esta encima, no sigue
	ld a,(0e03ch)		;855a   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	cp 000h		;855d   ; ¿empieza?
	jr z,hacia_un_lado_o_el_otro		;855f
	cp 002h		;8561   ; ¿iba a la derecha?
	call z,no_des_la_vuelta_a_la_izquierda		;8563   ; Mira dos veces abajo y ninguna a la derecha: un despiste
	cp 004h		;8566   ; ¿pared?
	call z,no_des_la_vuelta_a_la_derecha		;8568
hacia_un_lado_o_el_otro:
	ld a,(0e001h)		;856b   ; la columna del ladron, en puntos
	cp b			;856e
	jr z,primero_en_vertical		;856f
	jp nc,prueba_derecha_e_izquierda		;8571
	jp prueba_izquierda_y_derecha		;8574
ya_lo_tiene:
	ld a,(0e000h)		;8577   ; la linea del ladron, en puntos
	cp c			;857a
	ret nz			;857b
	ld a,(0e001h)		;857c   ; la columna del ladron, en puntos
	cp b			;857f
	ret nz			;8580
	pop af			;8581
	ret			;8582

; ----------------------------------------------------------------------
; ===== LOS PUNTOS =====
; ----------------------------------------------------------------------
pinta_el_numero:
	push bc			;8583
	push hl			;8584
	ld bc,0e020h		;8585   ; sus cinco cifras
	ld hl,(0e01eh)		;8588   ; el numero que se pinta
	call saca_las_cinco_cifras		;858b   ; HL, el numero; BC, a donde
	jr pinta_las_cifras		;858e
saca_las_cinco_cifras:		; HL, el numero; BC, a donde
	ld de,02710h		;8590   ; diez mil
	call saca_una_cifra		;8593   ; Restando
	ld de,003e8h		;8596   ; mil
	call saca_una_cifra		;8599   ; Restando
	ld de,00064h		;859c   ; cien
	call saca_una_cifra		;859f   ; Restando
	ld de,0000ah		;85a2   ; diez
	call saca_una_cifra		;85a5   ; Restando
	ld de,00001h		;85a8
	call saca_una_cifra		;85ab   ; Restando
	ret			;85ae
saca_una_cifra:		; Restando
	xor a			;85af
	and a			;85b0
otra_resta:
	inc a			;85b1
	sbc hl,de		;85b2
	jr nc,otra_resta		;85b4
	add hl,de			;85b6   ; lo que sobra
	dec a			;85b7
	ld (bc),a			;85b8
	inc bc			;85b9
	ret			;85ba
pinta_las_cifras:
	ld de,0e020h		;85bb   ; sus cinco cifras
	ld hl,(0e018h)		;85be   ; donde se pinta el numero
	ld b,005h		;85c1
otra_cifra:
	ld a,(de)			;85c3
	ld c,010h		;85c4
	add a,c			;85c6   ; de numero a letra
	push hl			;85c7
	push bc			;85c8
	call 0004dh		;85c9   ; BIOS WRTVRM - Writes data in VRAM
	pop bc			;85cc
	pop hl			;85cd
	inc hl			;85ce
	inc de			;85cf
	djnz otra_cifra		;85d0
	pop hl			;85d2
	pop bc			;85d3
	ret			;85d4
que_hay_aqui:
	ld hl,(0e008h)		;85d5   ; en que casilla del plano esta el ladron
	ld a,(hl)			;85d8
	cp 033h		;85d9   ; nada
	ret c			;85db
	cp 03ah		;85dc   ; una llave
	jr c,coge_la_llave		;85de
	cp 03ch		;85e0   ; la caja
	jr z,abre_la_caja		;85e2
	cp 041h		;85e4   ; la puerta
	jp z,abre_la_puerta		;85e6
	cp 040h		;85e9
	jr z,abre_la_puerta		;85eb
	ret			;85ed
coge_la_llave:
	sub 02fh		;85ee   ; el suelo que habia debajo
	ld (hl),a			;85f0
	ld de,05700h		;85f1   ; del plano, en E100, a la pantalla
	add hl,de			;85f4
	call escribe_en_la_pantalla		;85f5   ; un caracter
	ld a,(0e045h)		;85f8   ; las cosas que lleva: cinco llaves y la caja
	inc a			;85fb
	ld (0e045h),a		;85fc   ; las cosas que lleva: cinco llaves y la caja
	ld hl,03ad9h		;85ff   ; al cuadro de cosas
	add a,l			;8602
	ld l,a			;8603
	ld a,033h		;8604   ; el dibujo de una llave
	call escribe_en_la_pantalla		;8606   ; un caracter
	ld hl,(0e01ah)		;8609   ; los puntos, entre diez
	ld de,00014h		;860c   ; 200 puntos
	add hl,de			;860f
	ld (0e01ah),hl		;8610   ; los puntos, entre diez
	call pinta_los_puntos		;8613
	call suena_la_llave		;8616
	ret			;8619
abre_la_caja:
	ld a,(0e045h)		;861a   ; las cosas que lleva: cinco llaves y la caja
	cp 005h		;861d   ; con las cinco llaves
	ret nz			;861f
	inc a			;8620
	ld (0e045h),a		;8621   ; las cosas que lleva: cinco llaves y la caja
	push hl			;8624
	ld de,086d3h		;8625   ; letrero GO DOOR
	ld hl,03ad9h		;8628   ; el dibujo del sprite 22
	ld b,007h		;862b   ; "GO DOOR", en vez de las llaves
	call pinta_letras		;862d   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,(0e01ah)		;8630   ; los puntos, entre diez
	ld de,00064h		;8633   ; 1.000 puntos
	add hl,de			;8636
	ld (0e01ah),hl		;8637   ; los puntos, entre diez
	call pinta_los_puntos		;863a
	pop hl			;863d
	ld a,046h		;863e   ; la caja, abierta
	ld (hl),a			;8640
	inc hl			;8641
	inc a			;8642
	ld (hl),a			;8643
	ld de,05700h		;8644   ; del plano, en E100, a la pantalla
	add hl,de			;8647
	call escribe_en_la_pantalla		;8648   ; un caracter
	dec a			;864b
	dec hl			;864c
	call escribe_en_la_pantalla		;864d   ; un caracter
	ld de,0ffe0h		;8650   ; una casilla hacia arriba
	add hl,de			;8653
	ld a,044h		;8654
	call escribe_en_la_pantalla		;8656   ; un caracter
	inc hl			;8659
	inc a			;865a
	call escribe_en_la_pantalla		;865b   ; un caracter
	ld de,0a900h		;865e
	add hl,de			;8661
	ld (hl),a			;8662
	dec hl			;8663
	dec a			;8664
	ld (hl),a			;8665
	call suena_la_llave		;8666
	ret			;8669
abre_la_puerta:
	ld a,(0e045h)		;866a   ; las cosas que lleva: cinco llaves y la caja
	cp 006h		;866d   ; con lo de la caja
	ret nz			;866f
	ld b,020h		;8670   ; 32 veces 100 puntos
otra_vez_la_puerta:
	ld hl,0392fh		;8672   ; el dibujo del sprite 9
	ld a,048h		;8675
pinta_la_puerta_abierta:
	call suena_la_puerta		;8677
	call escribe_en_la_pantalla		;867a   ; un caracter
	inc a			;867d
	inc hl			;867e
	call escribe_en_la_pantalla		;867f   ; un caracter
	inc a			;8682
	ld de,0001fh		;8683
	add hl,de			;8686
	cp 04eh		;8687
	jr nz,pinta_la_puerta_abierta		;8689
	ld hl,(0e01ah)		;868b   ; los puntos, entre diez
	ld de,0000ah		;868e
	add hl,de			;8691
	ld (0e01ah),hl		;8692   ; los puntos, entre diez
	push bc			;8695
	call pinta_los_puntos		;8696
	pop bc			;8699
	call espera		;869a   ; lo que dura una vuelta
	djnz otra_vez_la_puerta		;869d
	ld ix,(0e025h)		;869f   ; el plano que toca
	ld (0e027h),ix		;86a3   ; el plano de esta planta, por si hay que repetirla
	call calla_todo		;86a7
	ld b,040h		;86aa
espera_con_la_puerta:
	call espera		;86ac   ; lo que dura una vuelta
	djnz espera_con_la_puerta		;86af
	pop af			;86b1
	ld a,(0e029h)		;86b2   ; la planta: empieza en la 8
	dec a			;86b5   ; una planta mas abajo
	ld (0e029h),a		;86b6   ; la planta: empieza en la 8
	or a			;86b9
	jr z,ha_salido_del_edificio		;86ba   ; Y vuelta a la octava
	jp empieza_la_planta		;86bc
ha_salido_del_edificio:		; Y vuelta a la octava
	ld a,008h		;86bf
	ld (0e029h),a		;86c1   ; la planta: empieza en la 8
	ld ix,0a303h		;86c4   ; la primera
	ld (0e025h),ix		;86c8   ; el plano que toca
	ld (0e027h),ix		;86cc   ; el plano de esta planta, por si hay que repetirla
	jp empieza_la_planta		;86d0

; ----------------------------------------------------------------------
; DATOS letrero_GO_DOOR: "GO DOOR", en el sitio de las llaves
;   0x86d3..0x86da  (7 bytes)
DATA_letrero_GO_DOOR:
	defb 020h,028h,00bh,01dh,028h,028h,02ah	; 86d3

; ======================================================================
; CODIGO 0x86da..0x875a  (128 bytes)
; ======================================================================


lo_ha_cogido_un_guardia:		; Si alguno de los tres, sin aturdir, esta en su mismo sitio
	ld de,(0e000h)		;86da   ; la linea del ladron, en puntos
	ld a,(0e047h)		;86de   ; lo que le queda de aturdido al primer guardia
	cp 000h		;86e1   ; ¿despierto?
	jr nz,el_segundo_guardia		;86e3
	ld hl,(0e002h)		;86e5   ; el sitio del primer guardia
	call 00020h		;86e8   ; BIOS DCOMPR - Compares HL with DE | en el mismo sitio?
	jr z,cogido		;86eb
el_segundo_guardia:
	ld a,(0e048h)		;86ed   ; lo que le queda de aturdido al segundo
	cp 000h		;86f0   ; ¿despierto?
	jr nz,el_tercer_guardia		;86f2
	ld hl,(0e004h)		;86f4   ; el sitio del segundo guardia
	call 00020h		;86f7   ; BIOS DCOMPR - Compares HL with DE
	jr z,cogido		;86fa
el_tercer_guardia:
	ld a,(0e049h)		;86fc   ; lo que le queda de aturdido al tercero
	cp 000h		;86ff   ; ¿despierto?
	ret nz			;8701
	ld hl,(0e006h)		;8702   ; el sitio del tercer guardia
	call 00020h		;8705   ; BIOS DCOMPR - Compares HL with DE
	ret nz			;8708
cogido:
	call suena_cogido		;8709
	ld ix,(0e027h)		;870c   ; el plano de esta planta, por si hay que repetirla
	ld (0e025h),ix		;8710   ; el plano que toca
	ld b,030h		;8714
espera_cogido:
	call espera		;8716   ; lo que dura una vuelta
	djnz espera_cogido		;8719
	call calla_todo		;871b
	ld a,(0e02bh)		;871e   ; los hombres que quedan
	cp 001h		;8721   ; era el ultimo
	jr z,fin_de_la_partida		;8723
	dec a			;8725
	ld (0e02bh),a		;8726   ; los hombres que quedan
	ld ix,(0e027h)		;8729   ; el plano de esta planta, por si hay que repetirla
	ld (0e025h),ix		;872d   ; el plano que toca
	pop af			;8731
	jp empieza_la_planta		;8732
fin_de_la_partida:
	ld hl,0e100h		;8735   ; ensena la planta entera
	ld de,03800h		;8738
	ld bc,002a0h		;873b
	call 0005ch		;873e   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld b,009h		;8741
	ld de,0875ah		;8743   ; letrero GAME OVER
	ld hl,0394ch		;8746   ; el dibujo del sprite 10
	call pinta_letras		;8749   ; B, cuantas; DE, de donde; HL, a donde
	ld b,080h		;874c
espera_el_final:
	call espera		;874e   ; lo que dura una vuelta
	djnz espera_el_final		;8751
	pop hl			;8753
	call mira_el_record		;8754
	jp creditos		;8757   ; "PRODUCED BY WAYLIMIT. COPYRIGHT 1983 BY M. YAMANA"

; ----------------------------------------------------------------------
; DATOS letrero_GAME_OVER
;   0x875a..0x8763  (9 bytes)
DATA_letrero_GAME_OVER:
	defb 020h,01ah,026h,01eh,004h,028h,02eh,01eh,02ah	; 875a   .&..(..*

; ======================================================================
; CODIGO 0x8763..0x8df4  (1681 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== UNA VUELTA DEL JUEGO =====
; ----------------------------------------------------------------------
vuelta_del_juego:
	call mueve_al_ladron		;8763
	ld a,(0e031h)		;8766   ; hacia donde ha pasado de casilla: 10 arriba, 20 abajo, 30 derecha, 40 izquierda
	cp 000h		;8769
	call nz,mueve_la_luz		;876b   ; mueve la luz
	call mueve_a_los_guardias		;876e
	call lo_ha_cogido_un_guardia		;8771   ; Si alguno de los tres, sin aturdir, esta en su mismo sitio
	call mueve_el_disparo		;8774
	call que_hay_aqui		;8777
	call espera		;877a   ; lo que dura una vuelta
	jp vuelta_del_juego		;877d
mueve_al_ladron:
	ld a,(0e017h)		;8780   ; lo que falta para mover al ladron
	cp 000h		;8783   ; ¿ya le toca?
	jr z,le_toca		;8785
	dec a			;8787
	ld (0e017h),a		;8788   ; lo que falta para mover al ladron
	ret			;878b
le_toca:
	ld a,003h		;878c
	ld (0e017h),a		;878e   ; lo que falta para mover al ladron
	ld hl,03b00h		;8791   ; el dibujo del sprite 24
	ld (0e02fh),hl		;8794   ; cual de los sprites se mueve
	ld ix,0e008h		;8797   ; en que casilla del plano esta el ladron
	ld iy,0e000h		;879b   ; la linea del ladron, en puntos
	xor a			;879f
	ld (0e04eh),a		;87a0   ; FFh, se mueve un guardia; 0, el ladron
	ld (0e031h),a		;87a3   ; hacia donde ha pasado de casilla: 10 arriba, 20 abajo, 30 derecha, 40 izquierda
	xor a			;87a6
	call mira_la_palanca		;87a7   ; los cursores y el mando 1
	ld a,001h		;87aa
	call mira_la_palanca		;87ac   ; y el mando 2
	ret			;87af
mira_la_palanca:		; A, cual
	push af			;87b0
	call mira_el_boton		;87b1   ; ¿aprieta?
	ld a,(0e052h)		;87b4   ; FFh, acaba de apretar el boton
	cp 0ffh		;87b7   ; ¿acaba de apretar?
	call z,dispara		;87b9
	pop af			;87bc
	call 000d5h		;87bd   ; BIOS GTSTCK - Returns the joystick status
	ld bc,(0e000h)		;87c0   ; la linea del ladron, en puntos
	ld hl,(0e008h)		;87c4   ; en que casilla del plano esta el ladron
	cp 001h		;87c7   ; arriba
	jp z,ladron_arriba		;87c9
	cp 003h		;87cc   ; derecha
	jp z,ladron_a_la_derecha		;87ce
	cp 005h		;87d1   ; abajo
	jp z,ladron_abajo		;87d3
	cp 007h		;87d6   ; izquierda
	jp z,ladron_a_la_izquierda		;87d8
	ret			;87db
mira_el_boton:
	xor a			;87dc
	call 000d8h		;87dd   ; BIOS GTTRIG - Returns current trigger status
	ld b,a			;87e0
	push bc			;87e1
	ld a,001h		;87e2   ; el boton de la palanca 1
	call 000d8h		;87e4   ; BIOS GTTRIG - Returns current trigger status
	pop bc			;87e7
	or b			;87e8
	ld b,a			;87e9
	ld a,(0e04bh)		;87ea   ; como estaba el boton
	push af			;87ed
	ld a,b			;87ee
	ld (0e04bh),a		;87ef   ; como estaba el boton
	pop af			;87f2
	cp b			;87f3
	jr z,sin_cambios		;87f4
	cp 0ffh		;87f6
	jr z,sin_cambios		;87f8
	ld a,0ffh		;87fa
	ld (0e052h),a		;87fc   ; FFh, acaba de apretar el boton
	ret			;87ff
sin_cambios:
	xor a			;8800
	ld (0e052h),a		;8801   ; FFh, acaba de apretar el boton
	ret			;8804
dispara:
	xor a			;8805
	ld (0e052h),a		;8806   ; FFh, acaba de apretar el boton
	ld a,(0e04ah)		;8809   ; lo que le queda de vuelo al disparo
	cp 000h		;880c   ; ¿hay uno volando?
	ret nz			;880e
	ld a,007h		;880f   ; siete pasos de vuelo
	ld (0e04ah),a		;8811   ; lo que le queda de vuelo al disparo
	ld a,(0e04fh)		;8814   ; los disparos que le quedan
	cp 000h		;8817   ; no le quedan
	jp z,quita_el_disparo		;8819
	dec a			;881c
	ld (0e04fh),a		;881d   ; los disparos que le quedan
	ld hl,03b13h		;8820   ; el dibujo del sprite 24
	ld a,00fh		;8823
	call escribe_en_la_pantalla		;8825   ; un caracter
	ld hl,(0e008h)		;8828   ; en que casilla del plano esta el ladron
	ld bc,(0e000h)		;882b   ; la linea del ladron, en puntos
	ld a,(0e046h)		;882f   ; hacia donde mira el ladron
	ld (0e050h),a		;8832   ; hacia donde va el disparo
	cp 001h		;8835
	jr z,dispara_hacia_arriba		;8837
	cp 002h		;8839
	jr z,dispara_a_la_derecha		;883b
	cp 003h		;883d
	jr z,dispara_hacia_abajo		;883f
	jr dispara_a_la_izquierda		;8841
dispara_hacia_arriba:
	ld de,0ffe0h		;8843   ; una casilla hacia arriba
	add hl,de			;8846
	ld a,(hl)			;8847
	cp 003h		;8848   ; contra la pared
	jp c,no_lo_gasta		;884a   ; Disparar contra la pared que se tiene delante no cuenta
	ld a,(0e001h)		;884d   ; la columna del ladron, en puntos
	and 007h		;8850   ; ¿justo en una casilla?
	jp nz,quita_el_disparo		;8852
	ld a,c			;8855
	sub 008h		;8856
	ld c,a			;8858
	ld (0e04ch),bc		;8859   ; donde va el disparo
	jp mueve_el_disparo		;885d
dispara_hacia_abajo:
	ld de,00020h		;8860   ; un renglon de la pantalla
	add hl,de			;8863
	ld a,(hl)			;8864
	cp 003h		;8865
	jp c,no_lo_gasta		;8867   ; Disparar contra la pared que se tiene delante no cuenta
	ld a,(0e001h)		;886a   ; la columna del ladron, en puntos
	and 007h		;886d   ; ¿justo en una casilla?
	jp nz,quita_el_disparo		;886f
	ld a,c			;8872
	add a,008h		;8873
	ld c,a			;8875
	ld (0e04ch),bc		;8876   ; donde va el disparo
	jp mueve_el_disparo		;887a
dispara_a_la_derecha:
	inc hl			;887d
	ld a,(hl)			;887e
	cp 003h		;887f
	jp c,no_lo_gasta		;8881   ; Disparar contra la pared que se tiene delante no cuenta
	ld a,(0e000h)		;8884   ; la linea del ladron, en puntos
	and 007h		;8887   ; ¿justo en una casilla?
	jp nz,quita_el_disparo		;8889
	ld a,b			;888c
	add a,008h		;888d
	ld b,a			;888f
	ld (0e04ch),bc		;8890   ; donde va el disparo
	jp mueve_el_disparo		;8894
dispara_a_la_izquierda:
	dec hl			;8897
	ld a,(hl)			;8898
	cp 003h		;8899
	jp c,no_lo_gasta		;889b   ; Disparar contra la pared que se tiene delante no cuenta
	ld a,(0e000h)		;889e   ; la linea del ladron, en puntos
	and 007h		;88a1   ; ¿justo en una casilla?
	jp nz,quita_el_disparo		;88a3
	ld a,b			;88a6
	sub 008h		;88a7
	ld b,a			;88a9
	ld (0e04ch),bc		;88aa   ; donde va el disparo
	jp mueve_el_disparo		;88ae
mira_el_record:
	ld hl,(0e01ah)		;88b1   ; los puntos, entre diez
	ld de,(0e01ch)		;88b4   ; el record, entre diez
	call 00020h		;88b8   ; BIOS DCOMPR - Compares HL with DE
	ret z			;88bb
	ret c			;88bc
	ld hl,(0e01ah)		;88bd   ; los puntos, entre diez
	ld (0e01ch),hl		;88c0   ; el record, entre diez
	ret			;88c3
mueve_el_disparo:
	ld a,(0e04ah)		;88c4   ; lo que le queda de vuelo al disparo
	cp 000h		;88c7   ; ¿hay uno volando?
	jp z,quita_el_disparo		;88c9
	dec a			;88cc
	ld (0e04ah),a		;88cd   ; lo que le queda de vuelo al disparo
	ld hl,03b13h		;88d0   ; el dibujo del sprite 24
	ld a,00fh		;88d3
	call escribe_en_la_pantalla		;88d5   ; un caracter
	ld bc,(0e04ch)		;88d8   ; donde va el disparo
	call casilla_de_un_sitio		;88dc   ; que hay delante
	ld a,(hl)			;88df
	push af			;88e0
	ld a,(0e050h)		;88e1   ; hacia donde va el disparo
	cp 001h		;88e4   ; ¿hacia arriba?
	jr z,disparo_hacia_arriba		;88e6
	cp 002h		;88e8   ; ¿a la derecha?
	jp z,disparo_a_la_derecha		;88ea
	cp 003h		;88ed   ; ¿hacia abajo?
	jp z,disparo_hacia_abajo		;88ef
	jp disparo_a_la_izquierda		;88f2
disparo_hacia_arriba:
	pop af			;88f5
	cp 004h		;88f6   ; pared
	jp c,quita_el_disparo		;88f8
	push bc			;88fb
	ld a,c			;88fc
	sub 004h		;88fd
	ld c,a			;88ff
	ld (0e04ch),bc		;8900   ; donde va el disparo
	pop bc			;8904
	ld a,006h		;8905
	ld hl,03b10h		;8907   ; el dibujo del sprite 24
	call pon_el_sprite		;890a   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	call le_da_a_un_guardia		;890d
	jp donde_ha_llegado		;8910
disparo_hacia_abajo:
	pop af			;8913
	cp 004h		;8914   ; ¿pared?
	jp c,quita_el_disparo		;8916
	push bc			;8919
	ld a,c			;891a
	add a,004h		;891b
	ld c,a			;891d
	ld (0e04ch),bc		;891e   ; donde va el disparo
	pop bc			;8922
	ld a,006h		;8923
	ld hl,03b10h		;8925   ; el dibujo del sprite 24
	call pon_el_sprite		;8928   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	call le_da_a_un_guardia		;892b
	jp donde_ha_llegado		;892e
disparo_a_la_derecha:
	pop af			;8931
	cp 004h		;8932   ; ¿pared?
	jp c,quita_el_disparo		;8934
	push bc			;8937
	ld a,b			;8938
	add a,004h		;8939
	ld b,a			;893b
	ld (0e04ch),bc		;893c   ; donde va el disparo
	pop bc			;8940
	ld a,007h		;8941
	ld hl,03b10h		;8943   ; el dibujo del sprite 24
	call pon_el_sprite		;8946   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	call le_da_a_un_guardia		;8949
	jp donde_ha_llegado		;894c
disparo_a_la_izquierda:
	pop af			;894f
	cp 004h		;8950   ; ¿pared?
	jp c,quita_el_disparo		;8952
	push bc			;8955
	ld a,b			;8956
	sub 004h		;8957
	ld b,a			;8959
	ld (0e04ch),bc		;895a   ; donde va el disparo
	pop bc			;895e
	ld a,007h		;895f
	ld hl,03b10h		;8961   ; el dibujo del sprite 24
	call pon_el_sprite		;8964   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	call le_da_a_un_guardia		;8967
donde_ha_llegado:
	ld bc,(0e04ch)		;896a   ; donde va el disparo
le_da_a_un_guardia:
	ld a,(0e04ah)		;896e   ; lo que le queda de vuelo al disparo
	or a			;8971   ; ¿sigue volando?
	ret z			;8972
	ld hl,(0e002h)		;8973   ; el sitio del primer guardia
	ld d,b			;8976
	ld e,c			;8977
	call 00020h		;8978   ; BIOS DCOMPR - Compares HL with DE
	jr nz,al_segundo		;897b
	ld a,00ah		;897d   ; diez vueltas aturdido
	ld (0e047h),a		;897f   ; lo que le queda de aturdido al primer guardia
	ld bc,(0e002h)		;8982   ; el sitio del primer guardia
	ld a,008h		;8986   ; tumbado
	ld hl,03b04h		;8988   ; el dibujo del sprite 24
	call pon_el_sprite		;898b   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	call quita_el_disparo		;898e
	ret			;8991
al_segundo:
	ld hl,(0e004h)		;8992   ; el sitio del segundo guardia
	call 00020h		;8995   ; BIOS DCOMPR - Compares HL with DE
	jr nz,al_tercero		;8998
	ld a,00ah		;899a
	ld (0e048h),a		;899c   ; lo que le queda de aturdido al segundo
	ld bc,(0e004h)		;899f   ; el sitio del segundo guardia
	ld a,008h		;89a3
	ld hl,03b08h		;89a5   ; el dibujo del sprite 24
	call pon_el_sprite		;89a8   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	call quita_el_disparo		;89ab
	ret			;89ae
al_tercero:
	ld hl,(0e006h)		;89af   ; el sitio del tercer guardia
	call 00020h		;89b2   ; BIOS DCOMPR - Compares HL with DE
	ret nz			;89b5
	ld a,00ah		;89b6
	ld (0e049h),a		;89b8   ; lo que le queda de aturdido al tercero
	ld bc,(0e006h)		;89bb   ; el sitio del tercer guardia
	ld a,008h		;89bf
	ld hl,03b0ch		;89c1   ; el dibujo del sprite 24
	call pon_el_sprite		;89c4   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	call quita_el_disparo		;89c7
	ret			;89ca
no_lo_gasta:		; Disparar contra la pared que se tiene delante no cuenta
	ld a,(0e04fh)		;89cb   ; los disparos que le quedan
	inc a			;89ce
	ld (0e04fh),a		;89cf   ; los disparos que le quedan
quita_el_disparo:
	ld hl,03b10h		;89d2   ; el dibujo del sprite 24
	ld bc,00002h		;89d5
	ld a,0d1h		;89d8   ; fuera de la pantalla
	call rellena_la_VRAM		;89da
	xor a			;89dd
	ld (0e04ah),a		;89de   ; lo que le queda de vuelo al disparo
	ret			;89e1

; ----------------------------------------------------------------------
; ===== LA LUZ =====
; ----------------------------------------------------------------------
mueve_la_luz:
	call pinta_lo_iluminado		;89e2   ; Nueve casillas por nueve, alrededor del ladron
	call apaga_lo_que_queda_atras		;89e5   ; Una columna o una linea
	ret			;89e8
pinta_lo_iluminado:		; Nueve casillas por nueve, alrededor del ladron
	ld bc,(0e000h)		;89e9   ; la linea del ladron, en puntos
	ld a,b			;89ed
	add a,028h		;89ee   ; cinco casillas mas alla
	and 0f8h		;89f0
	ld (0e02dh),a		;89f2   ; hasta que columna llega la luz
	ld a,c			;89f5
	add a,028h		;89f6
	and 0f8h		;89f8
	ld (0e02eh),a		;89fa   ; hasta que linea llega la luz
	ld a,b			;89fd
	call cinco_casillas_antes		;89fe   ; A, en puntos; sin salirse
	ld b,a			;8a01
	ld a,c			;8a02
	call cinco_casillas_antes		;8a03   ; A, en puntos; sin salirse
	ld c,a			;8a06
	call casilla_de_un_sitio		;8a07   ; C, la linea; B, la columna. HL, su casilla en el plano
	ld a,c			;8a0a
otra_linea_de_luz:
	push af			;8a0b
	ld a,b			;8a0c
	push hl			;8a0d
otra_casilla_de_luz:
	push af			;8a0e
	ld a,(hl)			;8a0f
	ld de,05700h		;8a10   ; del plano a la pantalla
	add hl,de			;8a13
	call escribe_en_la_pantalla		;8a14   ; un caracter
	ld de,0a900h		;8a17
	add hl,de			;8a1a
	inc hl			;8a1b
	pop af			;8a1c
	add a,008h		;8a1d
	cp 000h		;8a1f
	jr z,linea_siguiente		;8a21
	push af			;8a23
	ld a,(0e02dh)		;8a24   ; hasta que columna llega la luz
	ld d,a			;8a27
	pop af			;8a28
	cp d			;8a29
	jr nz,otra_casilla_de_luz		;8a2a
linea_siguiente:
	pop hl			;8a2c
	pop af			;8a2d
	ld de,00020h		;8a2e   ; un renglon de la pantalla
	add hl,de			;8a31
	add a,008h		;8a32
	cp 0a8h		;8a34   ; donde empieza el marcador
	jr nc,fin_de_la_luz		;8a36
	push af			;8a38
	ld a,(0e02eh)		;8a39   ; hasta que linea llega la luz
	ld d,a			;8a3c
	pop af			;8a3d
	cp d			;8a3e
	jr nz,otra_linea_de_luz		;8a3f
fin_de_la_luz:
	ret			;8a41
apaga_lo_que_queda_atras:		; Una columna o una linea
	ld a,(0e031h)		;8a42   ; hacia donde ha pasado de casilla: 10 arriba, 20 abajo, 30 derecha, 40 izquierda
	cp 010h		;8a45   ; ¿hacia arriba?
	jr z,borde_de_abajo		;8a47
	cp 020h		;8a49   ; ¿hacia abajo?
	jp z,borde_de_arriba		;8a4b
	cp 030h		;8a4e   ; ¿a la derecha?
	jr z,borde_izquierdo		;8a50
	ld bc,(0e000h)		;8a52   ; la linea del ladron, en puntos
	ld a,b			;8a56
	ld b,006h		;8a57
	and 0f8h		;8a59
busca_el_borde_derecho:
	add a,008h		;8a5b
	cp 000h		;8a5d
	jr z,columna_del_borde		;8a5f
	djnz busca_el_borde_derecho		;8a61
columna_del_borde:
	sub 008h		;8a63
	ld b,a			;8a65
apaga_una_columna:
	ld a,c			;8a66
	call cinco_casillas_antes		;8a67   ; A, en puntos; sin salirse
	ld c,a			;8a6a
	call casilla_de_un_sitio		;8a6b   ; C, la linea; B, la columna. HL, su casilla en el plano
	ld a,c			;8a6e
	ld de,05700h		;8a6f   ; del plano, en E100, a la pantalla
	add hl,de			;8a72
apaga_otra_casilla:
	push af			;8a73
	ld a,00bh		;8a74   ; negro
	call escribe_en_la_pantalla		;8a76   ; un caracter
	ld de,00020h		;8a79   ; un renglon de la pantalla
	add hl,de			;8a7c
	pop af			;8a7d
	add a,008h		;8a7e
	cp 0a8h		;8a80
	jr z,fin_de_la_luz		;8a82
	push af			;8a84
	ld a,(0e02eh)		;8a85   ; hasta que linea llega la luz
	ld d,a			;8a88
	pop af			;8a89
	cp d			;8a8a
	jr nz,apaga_otra_casilla		;8a8b
	ret			;8a8d
borde_izquierdo:
	ld bc,(0e000h)		;8a8e   ; la linea del ladron, en puntos
	ld a,b			;8a92
	ld b,006h		;8a93
	and 0f8h		;8a95
busca_el_borde_izquierdo:
	sub 008h		;8a97
	jr c,columna_izquierda		;8a99
	djnz busca_el_borde_izquierdo		;8a9b
columna_izquierda:
	add a,008h		;8a9d
	ld b,a			;8a9f
	jp apaga_una_columna		;8aa0
borde_de_abajo:
	ld bc,(0e000h)		;8aa3   ; la linea del ladron, en puntos
	ld a,b			;8aa7
	call cinco_casillas_antes		;8aa8   ; A, en puntos; sin salirse
	ld b,a			;8aab
	push bc			;8aac
	ld a,c			;8aad
	ld b,006h		;8aae
	and 0f8h		;8ab0
busca_el_borde_de_abajo:
	add a,008h		;8ab2
	cp 0a8h		;8ab4
	jr z,linea_de_abajo		;8ab6
	djnz busca_el_borde_de_abajo		;8ab8
linea_de_abajo:
	sub 008h		;8aba
	pop bc			;8abc
	ld c,a			;8abd
apaga_una_linea:
	call casilla_de_un_sitio		;8abe   ; C, la linea; B, la columna. HL, su casilla en el plano
	ld a,b			;8ac1
	ld de,05700h		;8ac2   ; del plano, en E100, a la pantalla
	add hl,de			;8ac5
apaga_otra:
	push af			;8ac6
	ld a,00bh		;8ac7
	call escribe_en_la_pantalla		;8ac9   ; un caracter
	inc hl			;8acc
	pop af			;8acd
	add a,008h		;8ace
	cp 000h		;8ad0
	jr z,fin_de_apagar		;8ad2
	push af			;8ad4
	ld a,(0e02dh)		;8ad5   ; hasta que columna llega la luz
	ld d,a			;8ad8
	pop af			;8ad9
	cp d			;8ada
	jr nz,apaga_otra		;8adb
fin_de_apagar:
	ret			;8add
borde_de_arriba:
	ld bc,(0e000h)		;8ade   ; la linea del ladron, en puntos
	ld a,b			;8ae2
	call cinco_casillas_antes		;8ae3   ; A, en puntos; sin salirse
	ld b,a			;8ae6
	push bc			;8ae7
	ld a,c			;8ae8
	ld b,006h		;8ae9
	and 0f8h		;8aeb
busca_el_borde_de_arriba:
	sub 008h		;8aed
	jr c,linea_de_arriba		;8aef
	djnz busca_el_borde_de_arriba		;8af1
linea_de_arriba:
	add a,008h		;8af3
	pop bc			;8af5
	ld c,a			;8af6
	jp apaga_una_linea		;8af7
cinco_casillas_antes:		; A, en puntos; sin salirse
	push bc			;8afa
	and 0f8h		;8afb
	ld b,005h		;8afd
otra_antes:
	sub 008h		;8aff
	jr c,en_el_borde		;8b01
	djnz otra_antes		;8b03
en_el_borde:
	add a,008h		;8b05
	pop bc			;8b07
	ret			;8b08

; ----------------------------------------------------------------------
; ===== LOS TRES GUARDIAS =====
; ----------------------------------------------------------------------
mueve_a_los_guardias:
	ld a,(0e010h)		;8b09   ; lo que falta para mover al primer guardia
	cp 000h		;8b0c   ; ¿ya le toca?
	jr z,primer_guardia		;8b0e
	dec a			;8b10
	ld (0e010h),a		;8b11   ; lo que falta para mover al primer guardia
	jr segundo_guardia		;8b14
primer_guardia:
	ld a,005h		;8b16   ; el mas rapido
	ld (0e010h),a		;8b18   ; lo que falta para mover al primer guardia
	ld a,(0e047h)		;8b1b   ; lo que le queda de aturdido al primer guardia
	cp 000h		;8b1e   ; ¿despierto?
	jr z,persigue_el_primero		;8b20
	dec a			;8b22
	ld (0e047h),a		;8b23   ; lo que le queda de aturdido al primer guardia
	ret			;8b26
persigue_el_primero:
	xor a			;8b27
	ld (0e047h),a		;8b28   ; lo que le queda de aturdido al primer guardia
	ld ix,0e00ah		;8b2b   ; en que casilla esta el primer guardia
	ld iy,0e002h		;8b2f   ; el sitio del primer guardia
	ld hl,03b04h		;8b33   ; el dibujo del sprite 24
	ld (0e02fh),hl		;8b36   ; cual de los sprites se mueve
	ld hl,(0e00ah)		;8b39   ; en que casilla esta el primer guardia
	ld bc,(0e002h)		;8b3c   ; el sitio del primer guardia
	ld a,(0e039h)		;8b40   ; hacia donde iba el primer guardia
	ld (0e03ch),a		;8b43   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	call mueve_a_un_guardia		;8b46
	ld a,(0e03ch)		;8b49   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	ld (0e039h),a		;8b4c   ; hacia donde iba el primer guardia
segundo_guardia:
	ld a,(0e011h)		;8b4f   ; lo que falta para mover al segundo
	cp 000h		;8b52   ; ¿ya le toca?
	jr z,le_toca_al_segundo		;8b54
	dec a			;8b56
	ld (0e011h),a		;8b57   ; lo que falta para mover al segundo
	jr tercer_guardia		;8b5a
le_toca_al_segundo:
	ld a,006h		;8b5c
	ld (0e011h),a		;8b5e   ; lo que falta para mover al segundo
	ld a,(0e048h)		;8b61   ; lo que le queda de aturdido al segundo
	cp 000h		;8b64   ; ¿despierto?
	jr z,persigue_el_segundo		;8b66
	dec a			;8b68
	ld (0e048h),a		;8b69   ; lo que le queda de aturdido al segundo
	ret			;8b6c
persigue_el_segundo:
	xor a			;8b6d
	ld (0e048h),a		;8b6e   ; lo que le queda de aturdido al segundo
	ld ix,0e00ch		;8b71   ; en que casilla esta el segundo
	ld iy,0e004h		;8b75   ; el sitio del segundo guardia
	ld hl,03b08h		;8b79   ; el dibujo del sprite 24
	ld (0e02fh),hl		;8b7c   ; cual de los sprites se mueve
	ld hl,(0e00ch)		;8b7f   ; en que casilla esta el segundo
	ld bc,(0e004h)		;8b82   ; el sitio del segundo guardia
	ld a,(0e03ah)		;8b86   ; hacia donde iba el segundo
	ld (0e03ch),a		;8b89   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	call mueve_a_un_guardia		;8b8c
	ld a,(0e03ch)		;8b8f   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	ld (0e03ah),a		;8b92   ; hacia donde iba el segundo
tercer_guardia:
	ld a,(0e012h)		;8b95   ; lo que falta para mover al tercero
	cp 000h		;8b98   ; ¿ya le toca?
	jr z,le_toca_al_tercero		;8b9a
	dec a			;8b9c
	ld (0e012h),a		;8b9d   ; lo que falta para mover al tercero
	ret			;8ba0
le_toca_al_tercero:
	ld a,007h		;8ba1   ; el mas lento
	ld (0e012h),a		;8ba3   ; lo que falta para mover al tercero
	ld a,(0e049h)		;8ba6   ; lo que le queda de aturdido al tercero
	cp 000h		;8ba9   ; ¿despierto?
	jr z,persigue_el_tercero		;8bab
	dec a			;8bad
	ld (0e049h),a		;8bae   ; lo que le queda de aturdido al tercero
	ret			;8bb1
persigue_el_tercero:
	xor a			;8bb2
	ld (0e049h),a		;8bb3   ; lo que le queda de aturdido al tercero
	ld a,003h		;8bb6
	ld (0e015h),a		;8bb8   ; no lo lee nadie
	ld ix,0e00eh		;8bbb   ; en que casilla esta el tercero
	ld iy,0e006h		;8bbf   ; el sitio del tercer guardia
	ld hl,03b0ch		;8bc3   ; el dibujo del sprite 24
	ld (0e02fh),hl		;8bc6   ; cual de los sprites se mueve
	ld hl,(0e00eh)		;8bc9   ; en que casilla esta el tercero
	ld bc,(0e006h)		;8bcc   ; el sitio del tercer guardia
	ld a,(0e03bh)		;8bd0   ; hacia donde iba el tercero
	ld (0e03ch),a		;8bd3   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	call mueve_a_un_guardia		;8bd6
	ld a,(0e03ch)		;8bd9   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	ld (0e03bh),a		;8bdc   ; hacia donde iba el tercero
	ret			;8bdf
pinta_la_planta:		; El numero, en dos cifras
	ld a,(0e029h)		;8be0   ; la planta: empieza en la 8
	cp 014h		;8be3
	jr nc,veinte_y_pico		;8be5
	cp 00ah		;8be7
	jr nc,diez_y_pico		;8be9
	add a,010h		;8beb
	ld hl,03acdh		;8bed   ; el dibujo del sprite 22
	call escribe_en_la_pantalla		;8bf0   ; un caracter
	ld a,010h		;8bf3
	dec hl			;8bf5
	jp escribe_en_la_pantalla		;8bf6
diez_y_pico:
	sub 00ah		;8bf9
	add a,010h		;8bfb
	ld hl,03acdh		;8bfd   ; el dibujo del sprite 22
	call escribe_en_la_pantalla		;8c00   ; un caracter
	ld a,011h		;8c03
	dec hl			;8c05
	jp escribe_en_la_pantalla		;8c06
veinte_y_pico:
	sub 014h		;8c09
	add a,010h		;8c0b
	ld hl,03acdh		;8c0d   ; el dibujo del sprite 22
	call escribe_en_la_pantalla		;8c10   ; un caracter
	ld a,012h		;8c13
	dec hl			;8c15
	jp escribe_en_la_pantalla		;8c16
pinta_los_hombres:
	ld a,(0e02bh)		;8c19   ; los hombres que quedan
	add a,010h		;8c1c
	ld hl,03ad4h		;8c1e   ; el dibujo del sprite 22
	jp escribe_en_la_pantalla		;8c21
pinta_los_puntos:
	ld hl,(0e01ah)		;8c24   ; los puntos, entre diez
	ld (0e01eh),hl		;8c27   ; el numero que se pinta
	ld hl,03ac1h		;8c2a   ; el dibujo del sprite 22
	ld (0e018h),hl		;8c2d   ; donde se pinta el numero
	call pinta_el_numero		;8c30
	ld a,010h		;8c33   ; el ultimo cero, siempre
	ld hl,03ac6h		;8c35   ; el dibujo del sprite 22
	call escribe_en_la_pantalla		;8c38   ; un caracter
	ret			;8c3b
coloca_a_los_cuatro:		; De los ocho bytes que van detras del plano
	ld b,004h		;8c3c
	ld iy,0e000h		;8c3e   ; la linea del ladron, en puntos
coloca_a_otro:
	push bc			;8c42
	ld b,(ix+000h)		;8c43   ; la columna
	ld c,(ix+001h)		;8c46   ; la linea
	call casilla_de_un_sitio		;8c49   ; C, la linea; B, la columna. HL, su casilla en el plano
	ld (iy+000h),c		;8c4c
	ld (iy+001h),b		;8c4f
	ld (iy+008h),l		;8c52   ; su casilla
	ld (iy+009h),h		;8c55
	inc ix		;8c58
	inc ix		;8c5a
	inc iy		;8c5c
	inc iy		;8c5e
	pop bc			;8c60
	djnz coloca_a_otro		;8c61
	ld (0e025h),ix		;8c63   ; el plano que toca
	call pon_el_marco		;8c67
	ret			;8c6a
copia_el_plano:		; 19 renglones de 30, dentro de un marco
	push ix		;8c6b
	pop hl			;8c6d
	ld a,013h		;8c6e   ; 19
	ld bc,0001eh		;8c70   ; 30
	ld de,0e121h		;8c73   ; la primera casilla, por dentro del marco
otro_renglon_del_plano:
	push af			;8c76
	push bc			;8c77
	push hl			;8c78
	push de			;8c79
	ldir		;8c7a   ; un renglon
	pop de			;8c7c
	ld hl,00020h		;8c7d   ; 32 en el marco
	add hl,de			;8c80   ; 30 en el cartucho
	ex de,hl			;8c81
	pop hl			;8c82
	push de			;8c83
	ld de,0001eh		;8c84
	add hl,de			;8c87
	pop de			;8c88
	pop bc			;8c89
	pop af			;8c8a
	dec a			;8c8b
	cp 000h		;8c8c
	jr nz,otro_renglon_del_plano		;8c8e
	push hl			;8c90
	pop ix		;8c91
	call coloca_a_los_cuatro		;8c93   ; De los ocho bytes que van detras del plano
	ret			;8c96
escribe_en_la_pantalla:
	push af			;8c97
	call 0004dh		;8c98   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;8c9b
	ret			;8c9c
casilla_de_un_sitio:		; C, la linea; B, la columna. HL, su casilla en el plano
	ld a,c			;8c9d
	ld hl,0e0e0h		;8c9e   ; una fila antes del plano
cuenta_lineas:
	ld de,00020h		;8ca1   ; un renglon de la pantalla
	add hl,de			;8ca4
	sub 008h		;8ca5
	jr nc,cuenta_lineas		;8ca7
	ld a,b			;8ca9
	dec hl			;8caa
cuenta_columnas:
	inc hl			;8cab
	sub 008h		;8cac
	jr nc,cuenta_columnas		;8cae
	ret			;8cb0
record_de_salida:
	ld hl,003e8h		;8cb1   ; 10.000 puntos
	ld (0e01ch),hl		;8cb4   ; el record, entre diez
partida_nueva:
	ld hl,00000h		;8cb7
	ld (0e01ah),hl		;8cba   ; los puntos, entre diez
	ld a,008h		;8cbd   ; la octava planta
	ld (0e029h),a		;8cbf   ; la planta: empieza en la 8
	ld a,005h		;8cc2   ; cinco hombres
	ld (0e02bh),a		;8cc4   ; los hombres que quedan
	inc a			;8cc7
	ld (0e017h),a		;8cc8   ; lo que falta para mover al ladron
	inc a			;8ccb
	ld (0e010h),a		;8ccc   ; lo que falta para mover al primer guardia
	inc a			;8ccf
	ld (0e011h),a		;8cd0   ; lo que falta para mover al segundo
	inc a			;8cd3
	ld (0e012h),a		;8cd4   ; lo que falta para mover al tercero
	ld ix,0a303h		;8cd7
	ld (0e025h),ix		;8cdb   ; el plano que toca
	ld (0e027h),ix		;8cdf   ; el plano de esta planta, por si hay que repetirla
	xor a			;8ce3
	ld hl,0e039h		;8ce4   ; hacia donde iba el primer guardia
	ld b,003h		;8ce7
borra_las_direcciones:
	ld (hl),a			;8ce9   ; hacia donde iba el primer guardia
	inc hl			;8cea
	djnz borra_las_direcciones		;8ceb
	ret			;8ced
pon_los_cuatro_sprites:
	ld hl,03b00h		;8cee   ; el dibujo del sprite 24
	ld (0e02fh),hl		;8cf1   ; cual de los sprites se mueve
	ld a,001h		;8cf4
	ld bc,(0e000h)		;8cf6   ; la linea del ladron, en puntos
	call pon_el_sprite		;8cfa   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ld hl,03b04h		;8cfd   ; el dibujo del sprite 24
	ld (0e02fh),hl		;8d00   ; cual de los sprites se mueve
	ld a,001h		;8d03
	ld bc,(0e002h)		;8d05   ; el sitio del primer guardia
	call pon_el_sprite		;8d09   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ld hl,03b08h		;8d0c   ; el dibujo del sprite 24
	ld (0e02fh),hl		;8d0f   ; cual de los sprites se mueve
	ld a,001h		;8d12
	ld bc,(0e004h)		;8d14   ; el sitio del segundo guardia
	call pon_el_sprite		;8d18   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ld hl,03b0ch		;8d1b   ; el dibujo del sprite 24
	ld (0e02fh),hl		;8d1e   ; cual de los sprites se mueve
	ld a,001h		;8d21
	ld bc,(0e006h)		;8d23   ; el sitio del tercer guardia
	call pon_el_sprite		;8d27   ; HL, sus atributos; C, la linea; B, la columna; A, el dibujo
	ret			;8d2a
espera_con_boton:		; Y si se aprieta, a jugar
	push bc			;8d2b
	ld b,090h		;8d2c
otra_espera_con_boton:
	call espera		;8d2e   ; lo que dura una vuelta
	call boton_de_empezar		;8d31
	djnz otra_espera_con_boton		;8d34
	pop bc			;8d36
	ret			;8d37
espera_larga:
	push bc			;8d38
	ld b,050h		;8d39
otra_larga:
	call espera		;8d3b   ; lo que dura una vuelta
	djnz otra_larga		;8d3e
	pop bc			;8d40
	ret			;8d41

; ----------------------------------------------------------------------
; ===== EMPIEZA UNA PLANTA =====
; ----------------------------------------------------------------------
empieza_la_planta:
	call musica_de_la_planta		;8d42
	call borra_la_pantalla		;8d45
	call borra_el_plano		;8d48
	call letrero_de_la_planta		;8d4b
espera_a_la_musica:
	call que_voces_suenan		;8d4e
	or a			;8d51
	jr nz,espera_a_la_musica		;8d52
	call pinta_los_rotulos		;8d54
	call pinta_el_marcador		;8d57
	ld a,006h		;8d5a   ; el ladron, rojo
	ld hl,03b03h		;8d5c   ; el dibujo del sprite 24
	call escribe_en_la_pantalla		;8d5f   ; un caracter
	ld hl,03b07h		;8d62   ; el dibujo del sprite 24
	ld b,003h		;8d65
color_de_los_guardias:
	ld a,003h		;8d67   ; verdes
	call escribe_en_la_pantalla		;8d69   ; un caracter
	ld de,00004h		;8d6c
	add hl,de			;8d6f
	djnz color_de_los_guardias		;8d70
	ld hl,03b13h		;8d72   ; el dibujo del sprite 24
	ld a,00fh		;8d75   ; el disparo, blanco
	call escribe_en_la_pantalla		;8d77   ; un caracter
	ld ix,(0e025h)		;8d7a   ; el plano que toca
	call copia_el_plano		;8d7e   ; 19 renglones de 30, dentro de un marco
	call pon_los_cuatro_sprites		;8d81
	call pinta_la_planta		;8d84   ; El numero, en dos cifras
	call pinta_los_hombres		;8d87
	xor a			;8d8a
	ld (0e045h),a		;8d8b   ; las cosas que lleva: cinco llaves y la caja
	ld hl,(0e01ah)		;8d8e   ; los puntos, entre diez
	ld (0e01eh),hl		;8d91   ; el numero que se pinta
	call pinta_los_puntos		;8d94
	call ensena_la_planta		;8d97   ; En espiral desde la puerta: se ve entera un momento
	call espera_larga		;8d9a
	call cierra_la_cortinilla		;8d9d   ; Por los cuatro lados, hasta dejarlo a oscuras
	call pinta_lo_iluminado		;8da0   ; Nueve casillas por nueve, alrededor del ladron
	xor a			;8da3
	ld (0e04bh),a		;8da4   ; como estaba el boton
	ld (0e04ah),a		;8da7   ; lo que le queda de vuelo al disparo
	ld (0e047h),a		;8daa   ; lo que le queda de aturdido al primer guardia
	ld (0e048h),a		;8dad   ; lo que le queda de aturdido al segundo
	ld (0e049h),a		;8db0   ; lo que le queda de aturdido al tercero
	ld a,004h		;8db3   ; cuatro disparos
	ld (0e04fh),a		;8db5   ; los disparos que le quedan
	call musica_del_juego		;8db8   ; Dos voces
	jp vuelta_del_juego		;8dbb
letrero_de_la_planta:
	ld b,005h		;8dbe
	ld hl,0394dh		;8dc0   ; el dibujo del sprite 10
	ld de,08ef4h		;8dc3   ; letreros del marcador
	call pinta_letras		;8dc6   ; B, cuantas; DE, de donde; HL, a donde
	ld a,(0e029h)		;8dc9   ; la planta: empieza en la 8
	add a,010h		;8dcc
	ld hl,03953h		;8dce   ; el dibujo del sprite 10
	call escribe_en_la_pantalla		;8dd1   ; un caracter
	ret			;8dd4
prepara_el_video:
	ld hl,03b00h		;8dd5   ; el dibujo del sprite 24
	ld bc,00080h		;8dd8
	ld a,0d1h		;8ddb   ; fuera de la pantalla
	call rellena_la_VRAM		;8ddd
	ld c,080h		;8de0
	ld hl,08df4h		;8de2   ; registros del video
otro_registro:
	ld a,(hl)			;8de5
	ld b,a			;8de6
	push bc			;8de7
	call 00047h		;8de8   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;8deb
	inc c			;8dec
	inc hl			;8ded
	ld a,088h		;8dee   ; los ocho
	cp c			;8df0
	ret z			;8df1
	jr otro_registro		;8df2

; ----------------------------------------------------------------------
; DATOS registros_del_video: Los ocho, para SCREEN 2
;   0x8df4..0x8dfc  (8 bytes)
DATA_registros_del_video:
	defb 002h,0e0h,00eh,0ffh,003h,076h,003h,000h	; 8df4  .....v..

; ======================================================================
; CODIGO 0x8dfc..0x8ea1  (165 bytes)
; ======================================================================


cierra_la_cortinilla:		; Por los cuatro lados, hasta dejarlo a oscuras
	ld hl,03800h		;8dfc   ; el dibujo del sprite 0
	ld (0e03dh),hl		;8dff   ; la cortinilla: el renglon de arriba
	ld (0e041h),hl		;8e02   ; la cortinilla: la columna de la izquierda
	ld hl,03a80h		;8e05   ; el dibujo del sprite 20
	ld (0e03fh),hl		;8e08   ; la cortinilla: el de abajo
	ld hl,0381fh		;8e0b   ; el dibujo del sprite 0
	ld (0e043h),hl		;8e0e   ; la cortinilla: la de la derecha
	ld a,006h		;8e11
	ld (0e013h),a		;8e13   ; el dibujo de un paso, o lo que queda de cortinilla
	ld a,00ch		;8e16
	ld (0e014h),a		;8e18   ; el dibujo del otro paso, o lo que queda de cortinilla
un_paso_de_cortinilla:
	ld a,(0e013h)		;8e1b   ; el dibujo de un paso, o lo que queda de cortinilla
	cp 000h		;8e1e   ; ¿queda?
	jr z,y_por_los_lados		;8e20
	dec a			;8e22
	ld (0e013h),a		;8e23   ; el dibujo de un paso, o lo que queda de cortinilla
	ld hl,(0e03dh)		;8e26   ; la cortinilla: el renglon de arriba
	ld bc,00020h		;8e29   ; 32 bytes
	ld a,00bh		;8e2c
	call rellena_la_VRAM		;8e2e
	ld de,00020h		;8e31   ; un renglon de la pantalla
	add hl,de			;8e34
	ld (0e03dh),hl		;8e35   ; la cortinilla: el renglon de arriba
	ld hl,(0e03fh)		;8e38   ; la cortinilla: el de abajo
	ld bc,00020h		;8e3b   ; 32 bytes
	call rellena_la_VRAM		;8e3e
	ld de,0ffe0h		;8e41   ; una casilla hacia arriba
	add hl,de			;8e44
	ld (0e03fh),hl		;8e45   ; la cortinilla: el de abajo
y_por_los_lados:
	ld a,(0e014h)		;8e48   ; el dibujo del otro paso, o lo que queda de cortinilla
	cp 000h		;8e4b   ; ¿queda?
	ret z			;8e4d
	dec a			;8e4e
	ld (0e014h),a		;8e4f   ; el dibujo del otro paso, o lo que queda de cortinilla
	ld hl,(0e041h)		;8e52   ; la cortinilla: la columna de la izquierda
	call borra_una_columna		;8e55
	inc hl			;8e58
	ld (0e041h),hl		;8e59   ; la cortinilla: la columna de la izquierda
	ld hl,(0e043h)		;8e5c   ; la cortinilla: la de la derecha
	call borra_una_columna		;8e5f
	dec hl			;8e62
	ld (0e043h),hl		;8e63   ; la cortinilla: la de la derecha
	ld b,008h		;8e66
espera_de_cortinilla:
	call espera		;8e68   ; lo que dura una vuelta
	djnz espera_de_cortinilla		;8e6b
	jp un_paso_de_cortinilla		;8e6d
rellena_la_VRAM:
	push af			;8e70
	push bc			;8e71
	push hl			;8e72
	call 00056h		;8e73   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;8e76
	pop bc			;8e77
	pop af			;8e78
	ret			;8e79
borra_una_columna:
	push hl			;8e7a
	ld b,015h		;8e7b
borra_otra:
	ld a,00bh		;8e7d
	call escribe_en_la_pantalla		;8e7f   ; un caracter
	ld de,00020h		;8e82   ; un renglon de la pantalla
	add hl,de			;8e85
	djnz borra_otra		;8e86
	pop hl			;8e88
	ret			;8e89
borra_la_pantalla:
	ld hl,03b00h		;8e8a   ; el dibujo del sprite 24
	ld bc,00080h		;8e8d
	ld a,0d1h		;8e90   ; los sprites, fuera
	call rellena_la_VRAM		;8e92
	ld a,00ch		;8e95   ; todo, hueco
	ld hl,03800h		;8e97   ; el dibujo del sprite 0
	ld bc,00300h		;8e9a
	call 00056h		;8e9d   ; BIOS FILVRM - Fills VRAM with value
	ret			;8ea0

; ----------------------------------------------------------------------
; DATOS resto_suelto_1: Borra parte de la pantalla. No se llega nunca
;   0x8ea1..0x8eac  (11 bytes)
DATA_resto_suelto_1:
	defb 021h,000h,038h,001h,0a0h,002h,03eh,00ch,0c3h,056h,000h	; 8ea1  !.8...>..V.

; ======================================================================
; CODIGO 0x8eac..0x8ebc  (16 bytes)
; ======================================================================


borra_el_plano:
	ld hl,0e100h		;8eac   ; el plano de la planta, 32 por 21
	ld bc,002a0h		;8eaf
borra_otra_casilla:
	ld a,00ch		;8eb2
	ld (hl),a			;8eb4   ; hueco
	inc hl			;8eb5
	dec bc			;8eb6
	ld a,c			;8eb7
	or b			;8eb8
	jr nz,borra_otra_casilla		;8eb9
	ret			;8ebb

; ----------------------------------------------------------------------
; DATOS resto_suelto_2: Borra los renglones de abajo. No se llega nunca
;   0x8ebc..0x8ec8  (12 bytes)
DATA_resto_suelto_2:
	defb 03eh,00ch,021h,0a0h,03ah,001h,060h,000h,0cdh,056h,000h,0c9h	; 8ebc  >.!.:.`..V..

; ======================================================================
; CODIGO 0x8ec8..0x8eef  (39 bytes)
; ======================================================================


pinta_los_rotulos:
	ld hl,03aa1h		;8ec8   ; el dibujo del sprite 21
	ld de,08eefh		;8ecb   ; letrero SCORE
	call cinco_letras		;8ece
	ld hl,03aaah		;8ed1   ; el dibujo del sprite 21
	call cinco_letras		;8ed4
	ld hl,03ab2h		;8ed7   ; el dibujo del sprite 21
	call cinco_letras		;8eda
	ld hl,03ab9h		;8edd   ; el dibujo del sprite 21
	call cinco_letras		;8ee0
	ret			;8ee3
cinco_letras:
	ld b,005h		;8ee4
pinta_letras:		; B, cuantas; DE, de donde; HL, a donde
	ld a,(de)			;8ee6
	call 0004dh		;8ee7   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8eea
	inc de			;8eeb
	djnz pinta_letras		;8eec
	ret			;8eee

; ----------------------------------------------------------------------
; DATOS letrero_SCORE
;   0x8eef..0x8ef4  (5 bytes)
DATA_letrero_SCORE:
	defb 02bh,01ch,028h,02ah,01eh	; 8eef

; ----------------------------------------------------------------------
; DATOS letreros_del_marcador: "FLOOR", "MEN", "THING" y "SELECT KEYBOARD OR
;   JOYSTICK", que no sale nunca
;   0x8ef4..0x8f1e  (42 bytes)
DATA_letreros_del_marcador:
	defb 01fh,025h,028h,028h,02ah,026h,01eh,027h,00ch,00ch,02ch,021h,022h,027h,020h,02bh	; 8ef4  .%((*&.'..,!"' +
	defb 01eh,025h,01eh,01ch,02ch,00ch,024h,01eh,031h,01bh,028h,01ah,02ah,01dh,00ch,028h	; 8f04  .%..,.$.1.(.*..(
	defb 02ah,00ch,023h,028h,031h,02bh,02ch,022h,01ch,024h	; 8f14  *.#(1+,".$

; ======================================================================
; CODIGO 0x8f1e..0x92ec  (974 bytes)
; ======================================================================


pon_el_marco:
	ld hl,0e100h		;8f1e   ; arriba
	ld b,020h		;8f21
	ld a,003h		;8f23
	call una_fila_de_pared		;8f25
	ld hl,0e380h		;8f28   ; abajo
	ld b,020h		;8f2b
	ld a,003h		;8f2d
	call una_fila_de_pared		;8f2f
	ld b,017h		;8f32
	ld hl,0e120h		;8f34   ; por la izquierda
	call una_columna_de_pared		;8f37
	ld b,017h		;8f3a
	ld hl,0e13fh		;8f3c   ; por la derecha
	call una_columna_de_pared		;8f3f
	ret			;8f42
pinta_el_marcador:
	ld hl,03aa7h		;8f43   ; el dibujo del sprite 21
	ld b,003h		;8f46
	call tres_hacia_abajo		;8f48
	ld hl,03aa7h		;8f4b   ; el dibujo del sprite 21
	call tres_hacia_abajo		;8f4e
	ld hl,03aa8h		;8f51   ; el dibujo del sprite 21
	call tres_hacia_abajo		;8f54
	ld hl,03aa9h		;8f57   ; el dibujo del sprite 21
	call tres_hacia_abajo		;8f5a
	ld hl,03aafh		;8f5d   ; el dibujo del sprite 21
	call tres_hacia_abajo		;8f60
	ld hl,03ab0h		;8f63   ; el dibujo del sprite 21
	call tres_hacia_abajo		;8f66
	ld hl,03ab6h		;8f69   ; el dibujo del sprite 21
	call tres_hacia_abajo		;8f6c
	ld hl,03ab7h		;8f6f   ; el dibujo del sprite 21
	call tres_hacia_abajo		;8f72
	ld hl,03ab8h		;8f75   ; el dibujo del sprite 21
	call tres_hacia_abajo		;8f78
	ld hl,03ae0h		;8f7b   ; el dibujo del sprite 23
	ld bc,00020h		;8f7e   ; 32 bytes
	ld a,003h		;8f81
	call 00056h		;8f83   ; BIOS FILVRM - Fills VRAM with value
	ret			;8f86
una_fila_de_pared:
	ld (hl),a			;8f87
	inc hl			;8f88
	djnz una_fila_de_pared		;8f89
	ret			;8f8b
una_columna_de_pared:
	ld a,003h		;8f8c
	ld (hl),a			;8f8e
	ld de,00020h		;8f8f   ; un renglon de la pantalla
	add hl,de			;8f92
	djnz una_columna_de_pared		;8f93
	ret			;8f95
tres_hacia_abajo:
	push hl			;8f96
	push bc			;8f97
otro_hacia_abajo:
	ld a,003h		;8f98
	call 0004dh		;8f9a   ; BIOS WRTVRM - Writes data in VRAM
	ld de,00020h		;8f9d   ; un renglon de la pantalla
	add hl,de			;8fa0
	djnz otro_hacia_abajo		;8fa1
	pop bc			;8fa3
	pop hl			;8fa4
	ret			;8fa5
copia_un_tercio:
	ld bc,00800h		;8fa6   ; un tercio de la pantalla
copia_a_la_VRAM:
	push hl			;8fa9
	push de			;8faa
	call 0005ch		;8fab   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;8fae
	pop hl			;8faf
	ret			;8fb0
inicio:		; La pantalla, los dibujos en los tres tercios, los colores y el record
	call prepara_el_video		;8fb1
	call prepara_el_sonido		;8fb4   ; Cuelga la interrupcion y lo calla todo
	ld hl,09b13h		;8fb7   ; dibujos de los caracteres
	ld de,00000h		;8fba
	call copia_un_tercio		;8fbd
	ld de,00800h		;8fc0
	call copia_un_tercio		;8fc3
	ld de,01000h		;8fc6
	call copia_un_tercio		;8fc9
	ld hl,0a163h		;8fcc
	ld bc,00080h		;8fcf
	ld de,02000h		;8fd2
	call copia_a_la_VRAM		;8fd5
	ld de,02800h		;8fd8
	ld bc,00080h		;8fdb
	call copia_a_la_VRAM		;8fde
	ld de,03000h		;8fe1
	ld bc,00080h		;8fe4
	call copia_a_la_VRAM		;8fe7
	ld hl,02080h		;8fea   ; los colores de los caracteres, tercio 1
	ld bc,00780h		;8fed
	ld a,021h		;8ff0
	call rellena_la_VRAM		;8ff2
	ld hl,02880h		;8ff5   ; los colores de los caracteres, tercio 2
	call rellena_la_VRAM		;8ff8
	ld hl,03080h		;8ffb   ; los colores de los caracteres, tercio 3
	call rellena_la_VRAM		;8ffe
	ld hl,02350h		;9001   ; los colores de los caracteres, tercio 1
	ld bc,00110h		;9004
	ld a,0a1h		;9007
	call rellena_la_VRAM		;9009
	ld hl,02b50h		;900c   ; los colores de los caracteres, tercio 2
	call rellena_la_VRAM		;900f
	ld hl,02460h		;9012   ; los colores de los caracteres, tercio 1
	ld bc,00118h		;9015
	ld a,061h		;9018
	call rellena_la_VRAM		;901a
	ld hl,02c60h		;901d   ; los colores de los caracteres, tercio 2
	call rellena_la_VRAM		;9020
	ld hl,02578h		;9023   ; los colores de los caracteres, tercio 1
	ld bc,000d8h		;9026
	ld a,0d1h		;9029   ; fuera de la pantalla
	call rellena_la_VRAM		;902b
	ld hl,02d78h		;902e   ; los colores de los caracteres, tercio 2
	call rellena_la_VRAM		;9031
	ld hl,0a1e3h		;9034
	ld de,01800h		;9037
	ld bc,000a0h		;903a
	call 0005ch		;903d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0a22bh		;9040
	ld de,02198h		;9043
	ld bc,000d8h		;9046
	call 0005ch		;9049   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0a22bh		;904c
	ld de,02998h		;904f
	ld bc,000d8h		;9052
	call 0005ch		;9055   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0a22bh		;9058
	ld de,03198h		;905b
	ld bc,000d8h		;905e
	call 0005ch		;9061   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call record_de_salida		;9064

; ----------------------------------------------------------------------
; ===== LA PORTADA =====
; ----------------------------------------------------------------------
creditos:		; "PRODUCED BY WAYLIMIT. COPYRIGHT 1983 BY M. YAMANA"
	call borra_la_pantalla		;9067
	call partida_nueva		;906a
	ld a,000h		;906d
	ld (0e02ah),a		;906f   ; no lo lee nadie
	call musica_de_la_portada		;9072
	call borra_la_pantalla		;9075
	call marco_de_la_portada		;9078
	ld hl,0392ch		;907b   ; el dibujo del sprite 9
	ld de,092ech		;907e   ; letreros de la portada
	ld b,008h		;9081
	call pinta_letras		;9083   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,0394fh		;9086   ; el dibujo del sprite 10
	ld b,002h		;9089
	call pinta_letras		;908b   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,0398ch		;908e   ; el dibujo del sprite 12
	ld b,008h		;9091
	call pinta_letras		;9093   ; B, cuantas; DE, de donde; HL, a donde
	call espera_con_boton		;9096   ; Y si se aprieta, a jugar
	ld hl,03a03h		;9099   ; el dibujo del sprite 16
	ld b,01ah		;909c
	call pinta_letras		;909e   ; B, cuantas; DE, de donde; HL, a donde
	call espera_con_boton		;90a1   ; Y si se aprieta, a jugar
portada:		; "ASCII PRESENTS", el rotulo y "DESIGNED BY R. TOKUDA"; luego, los puntos y el record
	call borra_la_pantalla		;90a4
	call pinta_el_rotulo		;90a7   ; Caracteres seguidos, del 4Eh en adelante
	call marco_de_la_portada		;90aa
	call espera_con_boton		;90ad   ; Y si se aprieta, a jugar
	ld hl,0384ch		;90b0   ; el dibujo del sprite 2
	ld de,09318h		;90b3
	ld b,008h		;90b6
	call pinta_letras		;90b8   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,039cch		;90bb   ; el dibujo del sprite 14
	ld b,008h		;90be
	call pinta_letras		;90c0   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,03a2ch		;90c3   ; el dibujo del sprite 17
	ld b,008h		;90c6
	call pinta_letras		;90c8   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,039efh		;90cb   ; el dibujo del sprite 15
	ld de,092f4h		;90ce
	ld b,002h		;90d1
	call pinta_letras		;90d3   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,03a83h		;90d6   ; el dibujo del sprite 20
	ld de,092feh		;90d9
	ld b,01ah		;90dc
	call pinta_letras		;90de   ; B, cuantas; DE, de donde; HL, a donde
	call espera_con_boton		;90e1   ; Y si se aprieta, a jugar
	call espera_con_boton		;90e4   ; Y si se aprieta, a jugar
	call borra_la_pantalla		;90e7
	call marco_de_la_portada		;90ea
	call pinta_el_rotulo		;90ed   ; Caracteres seguidos, del 4Eh en adelante
	ld hl,0384bh		;90f0   ; el dibujo del sprite 2
	ld de,09330h		;90f3
	ld b,00ah		;90f6
	call pinta_letras		;90f8   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,039a6h		;90fb   ; el dibujo del sprite 13
	ld b,015h		;90fe
	call pinta_letras		;9100   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,039e6h		;9103   ; el dibujo del sprite 15
	ld b,015h		;9106
	call pinta_letras		;9108   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,03a26h		;910b   ; el dibujo del sprite 17
	ld b,015h		;910e
	call pinta_letras		;9110   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,03a6bh		;9113   ; el dibujo del sprite 19
	ld de,09379h		;9116
	ld b,00ah		;9119
	call pinta_letras		;911b   ; B, cuantas; DE, de donde; HL, a donde
	ld hl,03aadh		;911e   ; el dibujo del sprite 21
	ld (0e018h),hl		;9121   ; donde se pinta el numero
	ld hl,(0e01ch)		;9124   ; el record, entre diez
	ld (0e01eh),hl		;9127   ; el numero que se pinta
	call pinta_el_numero		;912a
	ld hl,03ab2h		;912d   ; el dibujo del sprite 21
	ld a,010h		;9130
	call escribe_en_la_pantalla		;9132   ; un caracter
	call coloca_las_figuras		;9135
	ld de,0001eh		;9138
baila:		; Las cuatro figuras de la portada
	call postura_1		;913b
	call espera_mirando		;913e
	call postura_2		;9141
	call espera_mirando		;9144
	dec de			;9147
	ld a,d			;9148
	or e			;9149
	jr nz,baila		;914a   ; Las cuatro figuras de la portada
	jp portada		;914c   ; "ASCII PRESENTS", el rotulo y "DESIGNED BY R. TOKUDA"; luego, los puntos y el record
boton_de_empezar:
	xor a			;914f
	call 000d8h		;9150   ; BIOS GTTRIG - Returns current trigger status
	cp 0ffh		;9153
	ret nz			;9155
	pop af			;9156
	pop af			;9157
	jp empieza_la_planta		;9158
coloca_las_figuras:
	ld a,060h		;915b
	ld hl,03b00h		;915d   ; el dibujo del sprite 24
	ld b,004h		;9160
su_linea:
	call escribe_en_la_pantalla		;9162   ; un caracter
	inc hl			;9165
	inc hl			;9166
	inc hl			;9167
	inc hl			;9168
	djnz su_linea		;9169
	ld a,070h		;916b
	ld hl,03b01h		;916d   ; el dibujo del sprite 24
	ld b,004h		;9170
su_columna:
	call escribe_en_la_pantalla		;9172   ; un caracter
	add a,008h		;9175
	inc hl			;9177
	inc hl			;9178
	inc hl			;9179
	inc hl			;917a
	djnz su_columna		;917b
	ld a,00dh		;917d
	ld hl,03b03h		;917f   ; el dibujo del sprite 24
	ld b,004h		;9182
su_color:
	call escribe_en_la_pantalla		;9184   ; un caracter
	inc hl			;9187
	inc hl			;9188
	inc hl			;9189
	inc hl			;918a
	djnz su_color		;918b
	ret			;918d
postura_1:
	ld hl,03b02h		;918e   ; el dibujo del sprite 24
	ld a,001h		;9191
	ld b,004h		;9193
	jr su_color		;9195
postura_2:
	ld hl,03b02h		;9197   ; el dibujo del sprite 24
	ld a,002h		;919a
	ld b,004h		;919c
	jr su_color		;919e
espera_mirando:
	ld b,00dh		;91a0
otra_espera_mirando:
	call espera		;91a2   ; lo que dura una vuelta
	call boton_de_empezar		;91a5
	djnz otra_espera_mirando		;91a8
	ret			;91aa
marco_de_la_portada:
	ld hl,03800h		;91ab   ; el dibujo del sprite 0
	ld bc,00020h		;91ae   ; 32 bytes
	ld a,00dh		;91b1
	call rellena_la_VRAM		;91b3
	ld hl,03ae0h		;91b6   ; el dibujo del sprite 23
	call rellena_la_VRAM		;91b9
	ld b,018h		;91bc
	ld hl,03800h		;91be   ; el dibujo del sprite 0
	call columna_del_marco		;91c1
	ld hl,0381fh		;91c4   ; el dibujo del sprite 0
	ld b,018h		;91c7
	call columna_del_marco		;91c9
	ret			;91cc
columna_del_marco:
	ld a,00dh		;91cd
	call escribe_en_la_pantalla		;91cf   ; un caracter
	ld de,00020h		;91d2   ; un renglon de la pantalla
	add hl,de			;91d5
	djnz columna_del_marco		;91d6
	ret			;91d8
pinta_el_rotulo:		; Caracteres seguidos, del 4Eh en adelante
	ld hl,03866h		;91d9   ; el dibujo del sprite 3
	ld a,04eh		;91dc
	ld b,00ah		;91de
rotulo_1:
	call escribe_en_la_pantalla		;91e0   ; un caracter
	inc a			;91e3
	inc hl			;91e4
	djnz rotulo_1		;91e5
	ld hl,03886h		;91e7   ; el dibujo del sprite 4
	ld b,012h		;91ea
rotulo_2:
	call escribe_en_la_pantalla		;91ec   ; un caracter
	inc a			;91ef
	inc hl			;91f0
	djnz rotulo_2		;91f1
	ld hl,038a6h		;91f3   ; el dibujo del sprite 5
	ld b,012h		;91f6
rotulo_3:
	call escribe_en_la_pantalla		;91f8   ; un caracter
	inc a			;91fb
	inc hl			;91fc
	djnz rotulo_3		;91fd
	ld hl,038c6h		;91ff   ; el dibujo del sprite 6
	ld b,010h		;9202
rotulo_4:
	call escribe_en_la_pantalla		;9204   ; un caracter
	inc a			;9207
	inc hl			;9208
	djnz rotulo_4		;9209
	ld hl,038e6h		;920b   ; el dibujo del sprite 7
	ld b,00fh		;920e
rotulo_5:
	call escribe_en_la_pantalla		;9210   ; un caracter
	inc a			;9213
	inc hl			;9214
	djnz rotulo_5		;9215
	ld hl,03906h		;9217   ; el dibujo del sprite 8
	ld b,014h		;921a
rotulo_6:
	call escribe_en_la_pantalla		;921c   ; un caracter
	inc a			;921f
	inc hl			;9220
	djnz rotulo_6		;9221
	ld hl,03926h		;9223   ; el dibujo del sprite 9
	ld b,014h		;9226
rotulo_7:
	call escribe_en_la_pantalla		;9228   ; un caracter
	inc a			;922b
	inc hl			;922c
	djnz rotulo_7		;922d
	ld hl,03956h		;922f   ; el dibujo del sprite 10
	ld b,004h		;9232
rotulo_8:
	call escribe_en_la_pantalla		;9234   ; un caracter
	inc a			;9237
	inc hl			;9238
	djnz rotulo_8		;9239
	ld hl,03976h		;923b   ; el dibujo del sprite 11
	ld b,003h		;923e
rotulo_9:
	call escribe_en_la_pantalla		;9240   ; un caracter
	inc a			;9243
	inc hl			;9244
	djnz rotulo_9		;9245
	ret			;9247

; ----------------------------------------------------------------------
; ===== QUE SUENA =====
; ----------------------------------------------------------------------
musica_del_juego:		; Dos voces
	call prepara_el_sonido		;9248   ; Cuelga la interrupcion y lo calla todo
	ld de,0998eh		;924b   ; musica del juego B
	ld bc,099deh		;924e   ; musica del juego C
	ld (0e430h),de		;9251   ; la musica: voz B
	ld (0e450h),bc		;9255   ; la musica: voz C
	ld de,0e430h		;9259   ; la musica: voz B
	ld bc,0e450h		;925c   ; la musica: voz C
	ld a,006h		;925f   ; las voces B y C
	call toca		;9261   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	ret			;9264
calla_todo:
	call prepara_el_sonido		;9265   ; Cuelga la interrupcion y lo calla todo
	ld a,007h		;9268   ; las tres voces
	jp calla		;926a   ; A, que voces
musica_de_la_portada:
	call prepara_el_sonido		;926d   ; Cuelga la interrupcion y lo calla todo
	ld hl,09a58h		;9270   ; musica de la portada A
	ld de,09a5eh		;9273   ; musica de la portada B
	ld bc,09a64h		;9276   ; musica de la portada C
	ld (0e410h),hl		;9279   ; la musica: voz A
	ld (0e430h),de		;927c   ; la musica: voz B
	ld (0e450h),bc		;9280   ; la musica: voz C
	ld hl,0e410h		;9284   ; la musica: voz A
	ld de,0e430h		;9287   ; la musica: voz B
	ld bc,0e450h		;928a   ; la musica: voz C
	ld a,007h		;928d   ; las tres voces
	call toca		;928f   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	ret			;9292
musica_de_la_planta:
	call prepara_el_sonido		;9293   ; Cuelga la interrupcion y lo calla todo
	ld hl,09a6ah		;9296   ; musica de planta nueva
	ld de,09a6eh		;9299
	ld bc,09a72h		;929c
	ld (0e410h),hl		;929f   ; la musica: voz A
	ld (0e430h),de		;92a2   ; la musica: voz B
	ld (0e450h),bc		;92a6   ; la musica: voz C
	ld hl,0e410h		;92aa   ; la musica: voz A
	ld de,0e430h		;92ad   ; la musica: voz B
	ld bc,0e450h		;92b0   ; la musica: voz C
	ld a,007h		;92b3   ; las tres voces
	call toca		;92b5   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	ret			;92b8
suena_la_llave:
	ld hl,09969h		;92b9   ; ruido de la llave
	ld (0e410h),hl		;92bc   ; la musica: voz A
	ld hl,0e410h		;92bf   ; la musica: voz A
	ld a,001h		;92c2   ; la voz A
	call toca		;92c4   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	ret			;92c7
suena_cogido:
	ld hl,09974h		;92c8   ; musica de caer en manos de un guardia
	ld (0e410h),hl		;92cb   ; la musica: voz A
	ld hl,0e410h		;92ce   ; la musica: voz A
	ld a,001h		;92d1   ; la voz A
	call toca		;92d3   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	ret			;92d6
suena_la_puerta:
	push bc			;92d7
	push hl			;92d8
	push af			;92d9
	ld hl,09986h		;92da   ; ruido de la puerta
	ld (0e410h),hl		;92dd   ; la musica: voz A
	ld hl,0e410h		;92e0   ; la musica: voz A
	ld a,001h		;92e3   ; la voz A
	call toca		;92e5   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	pop af			;92e8
	pop hl			;92e9
	pop bc			;92ea
	ret			;92eb

; ----------------------------------------------------------------------
; DATOS letreros_de_la_portada: Los creditos y los puntos
;   0x92ec..0x9383  (151 bytes)
DATA_letreros_de_la_portada:
	defb 029h,02ah,028h,01dh,02dh,01ch,01eh,01dh,01bh,031h,02fh,01ah,031h,025h,022h,026h	; 92ec  )*(.-....1/.1%"&
	defb 022h,02ch,01ch,028h,029h,031h,02ah,022h,020h,021h,02ch,00ch,011h,019h,018h,013h	; 92fc  ",.()1*" !,.....
	defb 00ch,01bh,031h,00ch,026h,00fh,031h,01ah,026h,01ah,027h,01ah,029h,02ah,01eh,02bh	; 930c  ..1.&.1.&.'.)*.+
	defb 01eh,027h,02ch,02bh,01dh,01eh,02bh,022h,020h,027h,01eh,01dh,02ah,00fh,02ch,028h	; 931c  .',+..+" '..*.,(
	defb 024h,02dh,01dh,01ah,01eh,030h,029h,02ah,01eh,02bh,02bh,022h,028h,027h,020h,01eh	; 932c  $-...0)*.++"(' .
	defb 02ch,00ch,024h,01eh,031h,00ch,00ch,00ch,00ch,00ch,012h,010h,010h,00ch,029h,02ch	; 933c  ,.$.1.........),
	defb 02bh,00ch,00ch,028h,029h,01eh,027h,00ch,024h,022h,027h,024h,028h,00ch,011h,010h	; 934c  +..().'.$"'$(...
	defb 010h,010h,00ch,029h,02ch,02bh,00ch,00ch,028h,029h,01eh,027h,00ch,01dh,028h,028h	; 935c  ...),+..().'..((
	defb 02ah,00ch,01bh,028h,027h,02dh,02bh,00ch,029h,02ch,02bh,00ch,00ch,021h,022h,020h	; 936c  *..('-+.),+..!" 
	defb 021h,00ch,02bh,01ch,028h,02ah,01eh	; 937c

; ======================================================================
; CODIGO 0x9383..0x9539  (438 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ROMBO =====
; ----------------------------------------------------------------------
ensena_la_planta:		; En espiral desde la puerta: se ve entera un momento
	ld a,001h		;9383
	ld (0e03ch),a		;9385   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	ld hl,0e22fh		;9388   ; el centro del plano
otra_vuelta_de_espiral:
	ld a,(0e03ch)		;938b   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	ld b,a			;938e
hacia_la_derecha:
	ld a,(hl)			;938f   ; el centro del plano
	ld de,05700h		;9390   ; del plano, en E100, a la pantalla
	add hl,de			;9393
	call escribe_en_la_pantalla		;9394   ; un caracter
	ld de,0a901h		;9397
	add hl,de			;939a
	djnz hacia_la_derecha		;939b
	ld a,(0e03ch)		;939d   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	ld b,a			;93a0
	inc b			;93a1
hacia_abajo:
	ld a,(hl)			;93a2
	ld de,05700h		;93a3   ; del plano, en E100, a la pantalla
	add hl,de			;93a6
	call escribe_en_la_pantalla		;93a7   ; un caracter
	ld de,0a920h		;93aa
	add hl,de			;93ad
	djnz hacia_abajo		;93ae
	ld a,(0e03ch)		;93b0   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	ld b,a			;93b3
hacia_la_izquierda:
	ld a,(hl)			;93b4
	ld de,05700h		;93b5   ; del plano, en E100, a la pantalla
	add hl,de			;93b8
	call escribe_en_la_pantalla		;93b9   ; un caracter
	ld de,0a8ffh		;93bc
	add hl,de			;93bf
	djnz hacia_la_izquierda		;93c0
	ld a,(0e03ch)		;93c2   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	ld b,a			;93c5
	inc b			;93c6
hacia_arriba:
	ld a,(hl)			;93c7
	ld de,05700h		;93c8   ; del plano, en E100, a la pantalla
	add hl,de			;93cb
	call escribe_en_la_pantalla		;93cc   ; un caracter
	ld de,0a8e0h		;93cf
	add hl,de			;93d2
	djnz hacia_arriba		;93d3
	ld b,005h		;93d5
espera_de_espiral:
	call espera		;93d7   ; lo que dura una vuelta
	djnz espera_de_espiral		;93da
	ld de,0ffdfh		;93dc
	add hl,de			;93df
	ld a,(0e03ch)		;93e0   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	cp 013h		;93e3   ; ¿ya esta entera?
	jr z,lo_que_falta_a_los_lados		;93e5
	inc a			;93e7
	inc a			;93e8
	ld (0e03ch),a		;93e9   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	jp otra_vuelta_de_espiral		;93ec
lo_que_falta_a_los_lados:
	ld hl,0e105h		;93ef   ; la sexta columna del plano
	ld (0e041h),hl		;93f2   ; la cortinilla: la columna de la izquierda
	ld hl,0e11ah		;93f5   ; la columna 26 del plano
	ld (0e043h),hl		;93f8   ; la cortinilla: la de la derecha
	ld a,006h		;93fb
	ld (0e03ch),a		;93fd   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
dos_columnas_mas:
	ld b,015h		;9400
	ld hl,(0e041h)		;9402   ; la cortinilla: la columna de la izquierda
columna_de_la_izquierda:
	ld a,(hl)			;9405
	ld de,05700h		;9406   ; del plano, en E100, a la pantalla
	add hl,de			;9409
	call escribe_en_la_pantalla		;940a   ; un caracter
	ld de,0a920h		;940d
	add hl,de			;9410
	djnz columna_de_la_izquierda		;9411
	ld b,015h		;9413
	ld hl,(0e043h)		;9415   ; la cortinilla: la de la derecha
columna_de_la_derecha:
	ld a,(hl)			;9418
	ld de,05700h		;9419   ; del plano, en E100, a la pantalla
	add hl,de			;941c
	call escribe_en_la_pantalla		;941d   ; un caracter
	ld de,0a920h		;9420
	add hl,de			;9423
	djnz columna_de_la_derecha		;9424
	ld a,(0e03ch)		;9426   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	cp 001h		;9429   ; ¿iba hacia arriba?
	ret z			;942b
	dec a			;942c
	ld (0e03ch),a		;942d   ; hacia donde va este guardia: 1 arriba, 2 derecha, 3 abajo, 4 izquierda; o el tamano del rombo
	ld hl,(0e041h)		;9430   ; la cortinilla: la columna de la izquierda
	dec hl			;9433
	ld (0e041h),hl		;9434   ; la cortinilla: la columna de la izquierda
	ld hl,(0e043h)		;9437   ; la cortinilla: la de la derecha
	inc hl			;943a
	ld (0e043h),hl		;943b   ; la cortinilla: la de la derecha
	jp dos_columnas_mas		;943e

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO =====
; ----------------------------------------------------------------------
prepara_el_sonido:		; Cuelga la interrupcion y lo calla todo
	di			;9441
	call 00090h		;9442   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	di			;9445
	xor a			;9446
	ld (0e408h),a		;9447   ; las voces que suenan, un bit cada una
	ld a,007h		;944a
	call 00096h		;944c   ; BIOS RDPSG - Reads value from PSG-register
	and 0c0h		;944f
	or 038h		;9451
	ld e,a			;9453
	ld a,007h		;9454   ; que voces suenan, y cual lleva ruido
	call 00093h		;9456   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,000h		;9459
	ld a,008h		;945b   ; volumen de la voz A
	call 00093h		;945d   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;9460
	call 00093h		;9461   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;9464
	call 00093h		;9465   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,0fd9fh		;9468   ; el gancho de la interrupcion
	ld de,0966bh		;946b
	ld (hl),0c3h		;946e
	inc hl			;9470
	ld (hl),e			;9471
	inc hl			;9472
	ld (hl),d			;9473
	ei			;9474
	ret			;9475
toca:		; HL, DE y BC, las voces; A, cuales, un bit cada una
	di			;9476
	push ix		;9477
	push bc			;9479
	push de			;947a
	push hl			;947b
	ld c,a			;947c
	ld a,(0e408h)		;947d   ; las voces que suenan, un bit cada una
	or c			;9480
	and 00fh		;9481
	ex af,af'			;9483   ; lo guarda en los de repuesto
	xor a			;9484
	ld (0e408h),a		;9485   ; las voces que suenan, un bit cada una
	ld a,c			;9488
	bit 3,a		;9489   ; ¿el ruido?
	jp nz,sin_ruido		;948b
	and 007h		;948e   ; ¿justo en una casilla?
	rla			;9490
	rla			;9491
	rla			;9492
abre_las_voces:
	ld e,a			;9493
	ld a,007h		;9494
	call 00096h		;9496   ; BIOS RDPSG - Reads value from PSG-register
	or e			;9499
	ld e,a			;949a
	ld a,007h		;949b   ; que voces suenan, y cual lleva ruido
	call 00093h		;949d   ; BIOS WRTPSG - Writes data to PSG-register
	ld b,004h		;94a0
	ld iy,0e400h		;94a2   ; por donde va la voz A
otra_voz:
	pop hl			;94a6
	rr c		;94a7
	call c,empieza_una_voz		;94a9
	inc iy		;94ac
	inc iy		;94ae
	djnz otra_voz		;94b0
	ex af,af'			;94b2   ; y lo recupera
	ld (0e408h),a		;94b3   ; las voces que suenan, un bit cada una
	ei			;94b6
	ret			;94b7
sin_ruido:
	ld a,038h		;94b8
	jr abre_las_voces		;94ba
empieza_una_voz:
	ld (iy+000h),l		;94bc
	ld (iy+001h),h		;94bf
	ld a,004h		;94c2
	sub b			;94c4
	ld d,a			;94c5
	cp 003h		;94c6
	jp z,valores_de_principio		;94c8
	sla a		;94cb
	ld e,000h		;94cd
	call 00093h		;94cf   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;94d2
	call 00093h		;94d3   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,d			;94d6
	add a,008h		;94d7
	ld e,008h		;94d9
	call 00093h		;94db   ; BIOS WRTPSG - Writes data to PSG-register
valores_de_principio:
	push hl			;94de
	pop ix		;94df
	ld de,00008h		;94e1
	add hl,de			;94e4
	ld (ix+002h),l		;94e5   ; la voz: la pila de repeticiones
	ld (ix+003h),h		;94e8   ; la voz: la pila de repeticiones
	ld (ix+004h),001h		;94eb   ; la voz: lo que le queda a la nota
	ld (ix+005h),000h		;94ef   ; la voz: lo que sube o baja el tono
	ld (ix+007h),03ch		;94f3   ; la voz: lo que dura
	ld (ix+008h),000h		;94f7   ; la voz: la forma de la envolvente
	ld a,c			;94fb
	bit 3,a		;94fc   ; ¿el ruido?
	ret nz			;94fe
	ld (ix+006h),001h		;94ff   ; la voz: en cuantas partes
	ret			;9503
calla:		; A, que voces
	di			;9504
	and 00fh		;9505
	ld d,a			;9507
	cpl			;9508   ; las que no estan apretadas, a cero
	ld hl,0e408h		;9509   ; las voces que suenan, un bit cada una
	and (hl)			;950c   ; las voces que suenan, un bit cada una
	ld (hl),a			;950d   ; las voces que suenan, un bit cada una
	ld a,d			;950e
	bit 3,a		;950f   ; ¿el ruido?
	jr nz,calla_el_ruido		;9511
	ld a,008h		;9513
	ld e,000h		;9515
	rr d		;9517
	call c,00093h		;9519   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;951c
	rr d		;951d
	call c,00093h		;951f   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;9522
	rr d		;9523
	call c,00093h		;9525   ; BIOS WRTPSG - Writes data to PSG-register
	ei			;9528
	ret			;9529
calla_el_ruido:
	ld a,007h		;952a
	call 00096h		;952c   ; BIOS RDPSG - Reads value from PSG-register
	or 038h		;952f
	ld e,a			;9531
	ld a,007h		;9532   ; que voces suenan, y cual lleva ruido
	call 00093h		;9534   ; BIOS WRTPSG - Writes data to PSG-register
	ei			;9537
	ret			;9538

; ----------------------------------------------------------------------
; DATOS motor_de_sonido_repetido: Un trozo del motor de musica, otra vez, que
;   no llama nadie
;   0x9539..0x9667  (302 bytes)
DATA_motor_de_sonido_repetido:
	defb 0f3h,0e6h,00fh,0ddh,0e5h,0c5h,0d5h,0e5h,04fh,03ah,008h,0e4h,0b1h,008h,0afh,032h	; 9539  ........O:.....2
	defb 008h,0e4h,006h,004h,0fdh,021h,000h,0e4h,0e1h,0cbh,019h,0dch,063h,095h,0fdh,023h	; 9549  .....!......c..#
	defb 0fdh,023h,010h,0f4h,008h,032h,008h,0e4h,0fbh,0c9h,0fdh,075h,000h,0fdh,074h,001h	; 9559  .#...2.....u..t.
	defb 03eh,004h,090h,057h,0e5h,0ddh,0e1h,0ddh,06eh,002h,0ddh,066h,003h,05eh,03eh,00dh	; 9569  >..W....n..f.^>.
	defb 0cdh,093h,000h,02bh,03dh,05eh,0cdh,093h,000h,02bh,03dh,05eh,0cdh,093h,000h,02bh	; 9579  ...+=^...+=^...+
	defb 07ah,0feh,003h,020h,042h,0c6h,008h,05eh,0cdh,093h,000h,02bh,07ah,0d5h,0b7h,017h	; 9589  z.. B..^...+z...
	defb 017h,017h,02fh,057h,02fh,0a6h,05fh,03eh,007h,0cdh,096h,000h,0a2h,0b3h,05fh,03eh	; 9599  ../W/._>......_>
	defb 007h,0cdh,093h,000h,0d1h,02bh,03dh,05eh,0cdh,093h,000h,07ah,0feh,003h,020h,01dh	; 95a9  .....+=^...z.. .
	defb 02bh,07ah,0cbh,027h,03ch,05eh,0cdh,093h,000h,02bh,03dh,05eh,0cdh,093h,000h,02bh	; 95b9  +z.'<^...+=^...+
	defb 0ddh,075h,002h,0ddh,074h,003h,0c9h,02bh,0d5h,03eh,038h,018h,0c5h,02bh,02bh,018h	; 95c9  .u..t..+.>8..++.
	defb 0eeh,0f3h,0e6h,00fh,04fh,02fh,047h,03ah,008h,0e4h,0a0h,008h,0afh,032h,008h,0e4h	; 95d9  ....O/G:.....2..
	defb 001h,008h,000h,0ddh,02ah,000h,0e4h,0cbh,01ah,0dch,016h,096h,001h,009h,002h,0ddh	; 95e9  ....*...........
	defb 02ah,002h,0e4h,0cbh,01ah,0dch,016h,096h,001h,00ah,004h,0ddh,02ah,004h,0e4h,0cbh	; 95f9  *...........*...
	defb 01ah,0dch,016h,096h,001h,006h,000h,0ddh,02ah,006h,0e4h,0fbh,0c9h,0ddh,06eh,002h	; 9609  ........*.....n.
	defb 0ddh,066h,003h,023h,078h,0cdh,096h,000h,077h,023h,078h,03ch,0cdh,096h,000h,077h	; 9619  .f.#x...w#x<...w
	defb 023h,03eh,006h,0cdh,096h,000h,077h,023h,03eh,007h,0cdh,096h,000h,077h,0f6h,038h	; 9629  #>....w#>....w.8
	defb 05fh,03eh,007h,0cdh,093h,000h,023h,079h,0cdh,096h,000h,077h,01eh,000h,079h,0cdh	; 9639  _>....#y...w..y.
	defb 093h,000h,023h,03eh,00bh,0cdh,096h,000h,077h,023h,03eh,00ch,0cdh,096h,000h,077h	; 9649  ..#>....w#>....w
	defb 023h,03eh,00dh,0cdh,096h,000h,077h,0ddh,075h,002h,0ddh,074h,003h,0c9h	; 9659  #>....w.u..t..

; ======================================================================
; CODIGO 0x9667..0x9931  (714 bytes)
; ======================================================================


que_voces_suenan:
	ld a,(0e408h)		;9667   ; las voces que suenan, un bit cada una
	ret			;966a
interrupcion:		; Las cuatro, una vez por cuadro
	di			;966b
	push af			;966c
	ld bc,00008h		;966d
	ld d,001h		;9670
	ld ix,(0e400h)		;9672   ; por donde va la voz A
	call una_voz		;9676
	ld bc,00209h		;9679
	ld d,002h		;967c
	ld ix,(0e402h)		;967e   ; por donde va la voz B
	call una_voz		;9682
	ld bc,0040ah		;9685
	ld d,004h		;9688
	ld ix,(0e404h)		;968a   ; por donde va la voz C
	call una_voz		;968e
	ld bc,00006h		;9691
	ld d,008h		;9694
	ld ix,(0e406h)		;9696   ; por donde va el ruido
	call una_voz		;969a
	pop af			;969d
	ei			;969e
	ret			;969f
una_voz:
	ld a,(0e408h)		;96a0   ; las voces que suenan, un bit cada una
	and d			;96a3
	ret z			;96a4
	dec (ix+004h)		;96a5   ; la voz: lo que le queda a la nota
	ret nz			;96a8
	inc (ix+004h)		;96a9   ; la voz: lo que le queda a la nota
siguiente_orden:
	ld l,(ix+000h)		;96ac   ; la voz: por donde va
	ld h,(ix+001h)		;96af   ; la voz: por donde va
	push hl			;96b2
	pop iy		;96b3
	ld a,(iy+000h)		;96b5   ; el byte que toca de la musica
	cp 060h		;96b8   ; una nota, con la duracion de siempre
	jp c,nota		;96ba
	cp 0c0h		;96bd   ; una nota, con la suya
	jp c,nota_con_duracion		;96bf
	cp 0d0h		;96c2   ; el volumen
	jp c,volumen		;96c4
	cp 0e0h		;96c7   ; la envolvente
	jp c,forma_de_la_envolvente		;96c9
	jp z,silencio		;96cc   ; E0h, silencio
	cp 0e2h		;96cf   ; E1h, silencio con su duracion
	jp c,silencio_con_duracion		;96d1
	jp z,duracion		;96d4   ; E2h, cuanto dura
	cp 0e4h		;96d7   ; E3h, sube o baja el tono
	jp c,transporte		;96d9
	jp z,periodo_de_la_envolvente		;96dc   ; E4h, el periodo de la envolvente
	cp 0e6h		;96df   ; E5h, un tono suelto
	jp c,tono_suelto		;96e1
	jp z,tono_suelto_con_duracion		;96e4   ; E6h, con su duracion
	cp 0e8h		;96e7   ; E7h, el ruido
	jp c,periodo_del_ruido		;96e9
	jp z,abre_el_ruido		;96ec   ; E8h, abre el ruido
	cp 0eah		;96ef   ; E9h, lo cierra
	jp c,cierra_el_ruido		;96f1
	jp z,en_cuantas_partes		;96f4
	cp 0ech		;96f7
	jp c,empieza_repeticion		;96f9
	jp z,acaba_repeticion		;96fc
	cp 0eeh		;96ff
	jp c,llama_a_un_trozo		;9701   ; La musica tiene sus propias subrutinas
	jp z,vuelve_del_trozo		;9704
	cp 0f0h		;9707
	jp c,se_acabo_la_voz		;9709
	jp nada		;970c
pasa_de_orden:
	inc iy		;970f
apunta_por_donde_va:
	push iy		;9711
	pop hl			;9713
	ld (ix+000h),l		;9714   ; la voz: por donde va
	ld (ix+001h),h		;9717   ; la voz: por donde va
	jp siguiente_orden		;971a
se_acabo_la_voz:
	ld a,c			;971d
	ld e,000h		;971e
	call 00093h		;9720   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,d			;9723
	bit 3,a		;9724   ; ¿el ruido?
	jr nz,quita_el_ruido		;9726
quita_su_bit:
	cpl			;9728   ; las que no estan apretadas, a cero
	ld hl,0e408h		;9729   ; las voces que suenan, un bit cada una
	and (hl)			;972c   ; las voces que suenan, un bit cada una
	ld (hl),a			;972d   ; las voces que suenan, un bit cada una
	ret			;972e
quita_el_ruido:
	ld a,007h		;972f
	call 00096h		;9731   ; BIOS RDPSG - Reads value from PSG-register
	or 038h		;9734
	ld e,a			;9736
	ld a,007h		;9737   ; que voces suenan, y cual lleva ruido
	call 00093h		;9739   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,d			;973c
	jr quita_su_bit		;973d
nota:
	add a,(ix+005h)		;973f   ; la voz: lo que sube o baja el tono
	call tono_de_la_nota		;9742   ; A, de 0 a 95; HL, el tono
	ld e,l			;9745
	ld a,b			;9746
	call 00093h		;9747   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,h			;974a
	inc a			;974b
	call 00093h		;974c   ; BIOS WRTPSG - Writes data to PSG-register
dura_lo_de_siempre:
	ld a,(ix+007h)		;974f   ; la voz: lo que dura
cuanto_dura:
	ld e,(ix+006h)		;9752   ; la voz: en cuantas partes
	ld h,a			;9755
por_las_partes:
	dec e			;9756
	jr z,apunta_lo_que_dura		;9757
	add a,h			;9759
	jr por_las_partes		;975a
apunta_lo_que_dura:
	ld (ix+004h),a		;975c   ; la voz: lo que le queda a la nota
	ld e,(ix+008h)		;975f   ; la voz: la forma de la envolvente
	ld a,00dh		;9762   ; forma de la envolvente
	call 00093h		;9764   ; BIOS WRTPSG - Writes data to PSG-register
	inc iy		;9767
	push iy		;9769
	pop hl			;976b
	ld (ix+000h),l		;976c   ; la voz: por donde va
	ld (ix+001h),h		;976f   ; la voz: por donde va
	ret			;9772
nota_con_duracion:
	sub 060h		;9773
	add a,(ix+005h)		;9775   ; la voz: lo que sube o baja el tono
	call tono_de_la_nota		;9778   ; A, de 0 a 95; HL, el tono
	ld e,l			;977b
	ld a,b			;977c
	call 00093h		;977d   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,h			;9780
	inc a			;9781
	call 00093h		;9782   ; BIOS WRTPSG - Writes data to PSG-register
lee_la_duracion:
	inc iy		;9785
	ld a,(iy+000h)		;9787   ; el byte que toca de la musica
	jp cuanto_dura		;978a
silencio:
	ld a,d			;978d
	bit 3,a		;978e   ; ¿el ruido?
	jp nz,dura_lo_de_siempre		;9790
	ld e,000h		;9793
	ld a,b			;9795
	call 00093h		;9796   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;9799
	call 00093h		;979a   ; BIOS WRTPSG - Writes data to PSG-register
	jp dura_lo_de_siempre		;979d
silencio_con_duracion:
	ld a,d			;97a0
	bit 3,a		;97a1   ; ¿el ruido?
	jp nz,lee_la_duracion		;97a3
	ld e,000h		;97a6
	ld a,b			;97a8
	call 00093h		;97a9   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;97ac
	call 00093h		;97ad   ; BIOS WRTPSG - Writes data to PSG-register
	jp lee_la_duracion		;97b0
volumen:
	sub 0c0h		;97b3
	ld e,a			;97b5
	ld a,c			;97b6
	call 00093h		;97b7   ; BIOS WRTPSG - Writes data to PSG-register
	jp pasa_de_orden		;97ba   ; la orden siguiente
duracion:
	inc iy		;97bd
	ld a,(iy+000h)		;97bf   ; el byte que toca de la musica
	ld (ix+007h),a		;97c2   ; la voz: lo que dura
	jp pasa_de_orden		;97c5   ; la orden siguiente
transporte:
	inc iy		;97c8
	ld a,(iy+000h)		;97ca   ; el byte que toca de la musica
	ld (ix+005h),a		;97cd   ; la voz: lo que sube o baja el tono
	jp pasa_de_orden		;97d0   ; la orden siguiente
periodo_de_la_envolvente:
	inc iy		;97d3
	ld e,(iy+000h)		;97d5
	ld a,00bh		;97d8
	call 00093h		;97da   ; BIOS WRTPSG - Writes data to PSG-register
	inc iy		;97dd
	ld e,(iy+000h)		;97df
	inc a			;97e2
	call 00093h		;97e3   ; BIOS WRTPSG - Writes data to PSG-register
	jp pasa_de_orden		;97e6   ; la orden siguiente
forma_de_la_envolvente:
	sub 0d0h		;97e9
	ld (ix+008h),a		;97eb   ; la voz: la forma de la envolvente
	ld e,a			;97ee
	ld a,00dh		;97ef   ; forma de la envolvente
	call 00093h		;97f1   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,010h		;97f4
	ld a,c			;97f6
	call 00093h		;97f7   ; BIOS WRTPSG - Writes data to PSG-register
	jp pasa_de_orden		;97fa   ; la orden siguiente
tono_suelto:
	inc iy		;97fd
	ld a,b			;97ff
	ld e,(iy+000h)		;9800
	call 00093h		;9803   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;9806
	inc iy		;9807
	ld e,(iy+000h)		;9809
	call 00093h		;980c   ; BIOS WRTPSG - Writes data to PSG-register
	jp dura_lo_de_siempre		;980f
tono_suelto_con_duracion:
	inc iy		;9812
	ld a,b			;9814
	ld e,(iy+000h)		;9815
	call 00093h		;9818   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;981b
	inc iy		;981c
	ld e,(iy+000h)		;981e
	call 00093h		;9821   ; BIOS WRTPSG - Writes data to PSG-register
	jp lee_la_duracion		;9824
periodo_del_ruido:
	inc iy		;9827
	ld e,(iy+000h)		;9829
	ld a,006h		;982c   ; periodo del ruido
	call 00093h		;982e   ; BIOS WRTPSG - Writes data to PSG-register
	jp pasa_de_orden		;9831   ; la orden siguiente
abre_el_ruido:
	ld a,d			;9834
	bit 3,a		;9835   ; ¿el ruido?
	jr nz,mascara_del_ruido		;9837
	cpl			;9839   ; las que no estan apretadas, a cero
	rlca			;983a   ; los bits altos, abajo
	rlca			;983b
	rlca			;983c
mascara_de_abrir:
	ld e,a			;983d
	ld a,007h		;983e
	call 00096h		;9840   ; BIOS RDPSG - Reads value from PSG-register
	and e			;9843
escribe_la_mezcla:
	ld e,a			;9844
	ld a,007h		;9845   ; que voces suenan, y cual lleva ruido
	call 00093h		;9847   ; BIOS WRTPSG - Writes data to PSG-register
	jp pasa_de_orden		;984a   ; la orden siguiente
mascara_del_ruido:
	ld a,0c7h		;984d
	jr mascara_de_abrir		;984f
cierra_el_ruido:
	ld a,d			;9851
	bit 3,a		;9852   ; ¿el ruido?
	jr nz,mascara_del_ruido_2		;9854
	rlca			;9856   ; los bits altos, abajo
	rlca			;9857
	rlca			;9858
mascara_de_cerrar:
	ld e,a			;9859
	ld a,007h		;985a
	call 00096h		;985c   ; BIOS RDPSG - Reads value from PSG-register
	or e			;985f
	jp escribe_la_mezcla		;9860
mascara_del_ruido_2:
	ld a,038h		;9863
	jr mascara_de_cerrar		;9865
en_cuantas_partes:
	inc iy		;9867
	ld a,(iy+000h)		;9869   ; el byte que toca de la musica
	ld (ix+006h),a		;986c   ; la voz: en cuantas partes
	jp pasa_de_orden		;986f   ; la orden siguiente
empieza_repeticion:
	push de			;9872
	inc iy		;9873
	ld a,(iy+000h)		;9875   ; el byte que toca de la musica
	or a			;9878
	jp nz,apunta_la_repeticion		;9879
	dec a			;987c
apunta_la_repeticion:
	ld l,(ix+002h)		;987d   ; la voz: la pila de repeticiones
	ld h,(ix+003h)		;9880   ; la voz: la pila de repeticiones
	inc iy		;9883
	push iy		;9885
	pop de			;9887
	inc hl			;9888
	ld (hl),e			;9889
	inc hl			;988a
	ld (hl),d			;988b
	inc hl			;988c
	ld (hl),a			;988d
	ld (ix+002h),l		;988e   ; la voz: la pila de repeticiones
	ld (ix+003h),h		;9891   ; la voz: la pila de repeticiones
	pop de			;9894
	jp apunta_por_donde_va		;9895
acaba_repeticion:
	ld l,(ix+002h)		;9898   ; la voz: la pila de repeticiones
	ld h,(ix+003h)		;989b   ; la voz: la pila de repeticiones
	ld a,(hl)			;989e
	or a			;989f
	jp z,ya_no_repite		;98a0
	cp 0ffh		;98a3
	jp z,una_vez_mas		;98a5
	dec a			;98a8
una_vez_mas:
	ld (hl),a			;98a9   ; quedan menos
	dec hl			;98aa
	ld a,(hl)			;98ab
	dec hl			;98ac
	ld l,(hl)			;98ad   ; y vuelve al principio
	ld h,a			;98ae
	push hl			;98af
	pop iy		;98b0
	jp apunta_por_donde_va		;98b2
ya_no_repite:
	dec hl			;98b5
	dec hl			;98b6
	dec hl			;98b7
	ld (ix+002h),l		;98b8   ; la voz: la pila de repeticiones
	ld (ix+003h),h		;98bb   ; la voz: la pila de repeticiones
	jp pasa_de_orden		;98be   ; la orden siguiente
llama_a_un_trozo:		; La musica tiene sus propias subrutinas
	push de			;98c1
	ld l,(ix+002h)		;98c2   ; la voz: la pila de repeticiones
	ld h,(ix+003h)		;98c5   ; la voz: la pila de repeticiones
	push iy		;98c8
	pop de			;98ca
	inc de			;98cb
	inc de			;98cc
	inc de			;98cd
	inc hl			;98ce
	ld (hl),e			;98cf
	inc hl			;98d0
	ld (hl),d			;98d1
	ld (ix+002h),l		;98d2   ; la voz: la pila de repeticiones
	ld (ix+003h),h		;98d5   ; la voz: la pila de repeticiones
	ld l,(iy+001h)		;98d8
	ld h,(iy+002h)		;98db
	push hl			;98de
	pop iy		;98df
	pop de			;98e1
	jp apunta_por_donde_va		;98e2
vuelve_del_trozo:
	push de			;98e5
	ld l,(ix+002h)		;98e6   ; la voz: la pila de repeticiones
	ld h,(ix+003h)		;98e9   ; la voz: la pila de repeticiones
	ld d,(hl)			;98ec
	dec hl			;98ed
	ld e,(hl)			;98ee
	dec hl			;98ef
	ld (ix+002h),l		;98f0   ; la voz: la pila de repeticiones
	ld (ix+003h),h		;98f3   ; la voz: la pila de repeticiones
	push de			;98f6
	pop iy		;98f7
	pop de			;98f9
	jp apunta_por_donde_va		;98fa
nada:
	jp pasa_de_orden		;98fd   ; la orden siguiente
tono_de_la_nota:		; A, de 0 a 95; HL, el tono
	push bc			;9900
	ld bc,0000ch		;9901
quita_octavas:
	cp c			;9904
	jp c,mira_la_tabla		;9905
	sub c			;9908
	inc b			;9909
	jr quita_octavas		;990a
mira_la_tabla:
	ld hl,09951h		;990c   ; los tonos
	sla a		;990f   ; dos bytes cada uno
	add a,l			;9911
	ld l,a			;9912
	ld a,000h		;9913
	adc a,h			;9915
	ld h,a			;9916
	ld a,(hl)			;9917
	inc hl			;9918
	ld h,(hl)			;9919
	ld l,a			;991a
	ld a,b			;991b
	ld c,000h		;991c
por_cada_octava:
	or a			;991e
	jr z,redondea		;991f
	rr h		;9921   ; la mitad
	rr l		;9923
	rr c		;9925
	dec a			;9927
	jr por_cada_octava		;9928
redondea:
	bit 7,c		;992a
	jr z,fin_del_tono		;992c
	inc hl			;992e
fin_del_tono:
	pop bc			;992f
	ret			;9930

; ----------------------------------------------------------------------
; DATOS resto_suelto_3: Dos rutinas del motor que no llama nadie
;   0x9931..0x9951  (32 bytes)
DATA_resto_suelto_3:
	defb 008h,03eh,007h,0cdh,096h,000h,0b2h,05fh,03eh,007h,0cdh,093h,000h,008h,008h,07ah	; 9931  .>....._>......z
	defb 02fh,05fh,03eh,007h,0cdh,096h,000h,0a3h,05fh,03eh,007h,0cdh,093h,000h,008h,0c9h	; 9941  /_>....._>......

; ----------------------------------------------------------------------
; DATOS tonos: Doce notas; las octavas, dividiendo por dos
;   0x9951..0x9969  (24 bytes)
DATA_tonos:
	defb 05dh,00dh,09ch,00ch,0e7h,00bh,03ch,00bh,09bh,00ah,002h,00ah,073h,009h,0ebh,008h	; 9951  ].....<.....s...
	defb 06bh,008h,0f2h,007h,080h,007h,014h,007h	; 9961  k.......

; ----------------------------------------------------------------------
; DATOS ruido_de_la_llave
;   0x9969..0x9974  (11 bytes)
DATA_ruido_de_la_llave:
	defb 0eah,003h,0cfh,0e2h,001h,048h,03ch,048h,043h,048h,0efh	; 9969  .....H<HCH.

; ----------------------------------------------------------------------
; DATOS musica_de_caer_en_manos_de_un_guardia
;   0x9974..0x9986  (18 bytes)
DATA_musica_de_caer_en_manos_de_un_guardia:
	defb 0eah,003h,0cfh,0e2h,001h,027h,02ch,031h,036h,03bh,040h,045h,04ah,04fh,054h,059h	; 9974  .....',16;@EJOTY
	defb 05eh,0efh	; 9984

; ----------------------------------------------------------------------
; DATOS ruido_de_la_puerta
;   0x9986..0x998e  (8 bytes)
DATA_ruido_de_la_puerta:
	defb 0eah,003h,0cfh,0e2h,002h,045h,04ah,0efh	; 9986  .....EJ.

; ----------------------------------------------------------------------
; DATOS musica_del_juego_B
;   0x998e..0x99de  (80 bytes)
DATA_musica_del_juego_B:
	defb 0eah,003h,0cdh,0ebh,000h,0ebh,001h,0e2h,004h,019h,0e2h,008h,01bh,01ch,01eh,0e2h	; 998e  ................
	defb 004h,020h,0ech,0ebh,001h,0e2h,008h,020h,0e2h,004h,022h,0e2h,008h,023h,025h,0e2h	; 999e  . ..... .."..#%.
	defb 004h,027h,0ech,0ebh,001h,0e2h,004h,019h,0e2h,008h,01bh,01ch,01eh,0e2h,004h,020h	; 99ae  .'............. 
	defb 0ech,0e2h,008h,020h,0e2h,004h,022h,0e2h,008h,023h,025h,0e2h,004h,027h,0e2h,004h	; 99be  ... .."..#%..'..
	defb 014h,0e1h,002h,014h,0e1h,002h,014h,0e1h,002h,012h,0e1h,002h,0e1h,008h,0ech,0efh	; 99ce  ................

; ----------------------------------------------------------------------
; DATOS musica_del_juego_C
;   0x99de..0x9a58  (122 bytes)
DATA_musica_del_juego_C:
	defb 0eah,003h,0cfh,0d0h,0e4h,088h,013h,0ebh,000h,0e2h,010h,025h,0e2h,004h,031h,0e2h	; 99de  ...........%..1.
	defb 008h,022h,0e2h,004h,02fh,0e2h,010h,020h,0e2h,004h,02ch,0e2h,004h,020h,0e2h,002h	; 99ee  ."../.. ..,.. ..
	defb 02ch,0e2h,004h,01eh,0e2h,002h,02ah,0e2h,010h,027h,0e2h,004h,033h,0e2h,008h,023h	; 99fe  ,.....*..'..3..#
	defb 0e2h,004h,02eh,0e2h,004h,027h,0e2h,010h,02ch,0e2h,004h,020h,0e2h,002h,02ch,0e2h	; 9a0e  .....'..,.. ..,.
	defb 002h,01eh,0e1h,002h,02ah,0e2h,010h,025h,0e2h,004h,031h,0e2h,008h,022h,0e2h,004h	; 9a1e  ....*..%..1.."..
	defb 02fh,0e2h,010h,020h,0e2h,004h,020h,0e2h,004h,020h,0e2h,002h,020h,0e2h,004h,01eh	; 9a2e  /.. .. .. .. ...
	defb 0e2h,002h,01eh,0e2h,010h,038h,0e2h,004h,02ch,022h,023h,031h,0e2h,010h,033h,0e2h	; 9a3e  .....8..,"#1..3.
	defb 004h,027h,0e2h,008h,031h,0e2h,004h,02fh,0ech,0efh	; 9a4e  .'..1../..

; ----------------------------------------------------------------------
; DATOS musica_de_la_portada_A
;   0x9a58..0x9a5e  (6 bytes)
DATA_musica_de_la_portada_A:
	defb 0ebh,000h,0edh,076h,09ah,0ech	; 9a58

; ----------------------------------------------------------------------
; DATOS musica_de_la_portada_B
;   0x9a5e..0x9a64  (6 bytes)
DATA_musica_de_la_portada_B:
	defb 0ebh,000h,0edh,097h,09ah,0ech	; 9a5e

; ----------------------------------------------------------------------
; DATOS musica_de_la_portada_C
;   0x9a64..0x9a6a  (6 bytes)
DATA_musica_de_la_portada_C:
	defb 0ebh,000h,0edh,0ddh,09ah,0ech	; 9a64

; ----------------------------------------------------------------------
; DATOS musica_de_planta_nueva: Tres voces, de cuatro bytes: llaman a los
;   trozos de detras
;   0x9a6a..0x9a76  (12 bytes)
DATA_musica_de_planta_nueva:
	defb 0edh,076h,09ah,0efh,0edh,097h,09ah,0efh,0edh,0ddh,09ah,0efh	; 9a6a  .v..........

; ----------------------------------------------------------------------
; DATOS trozos_de_musica: Tres, uno por voz
;   0x9a76..0x9b13  (157 bytes)
DATA_trozos_de_musica:
	defb 0eah,007h,0ceh,0e2h,004h,030h,0cch,037h,034h,037h,0ceh,0e2h,004h,030h,0cch,037h	; 9a76  .....0.747...0.7
	defb 034h,037h,0e2h,004h,02eh,035h,032h,035h,0ceh,0e2h,004h,030h,0cch,037h,034h,037h	; 9a86  47...525...0.747
	defb 0eeh,0eah,007h,0ceh,0e2h,004h,018h,0e2h,002h,024h,0e2h,001h,024h,0e1h,001h,0e2h	; 9a96  .........$..$...
	defb 004h,024h,024h,0e2h,004h,018h,0e2h,002h,024h,0e2h,001h,018h,0e1h,001h,0e1h,002h	; 9aa6  .$$.....$.......
	defb 0e2h,002h,018h,024h,018h,0e2h,004h,016h,0e2h,002h,022h,0e2h,001h,016h,0e1h,001h	; 9ab6  ...$......".....
	defb 0e2h,004h,016h,022h,0e2h,004h,018h,0e2h,002h,024h,0e2h,001h,018h,0e1h,001h,0e1h	; 9ac6  ...".....$......
	defb 002h,0e2h,002h,018h,024h,018h,0eeh,0eah,007h,0d0h,0e4h,098h,03ah,0e2h,004h,028h	; 9ad6  ....$.......:..(
	defb 0e2h,001h,028h,0e1h,001h,0e2h,002h,028h,0e2h,004h,028h,0e2h,002h,028h,029h,0e2h	; 9ae6  ..(....(..(..().
	defb 008h,02bh,0e1h,004h,0e2h,002h,02bh,02dh,0e2h,001h,02eh,02dh,0e2h,008h,02eh,0e2h	; 9af6  .+....+-...-....
	defb 002h,02eh,0e2h,001h,02eh,02dh,02bh,029h,0e2h,008h,02bh,02bh,0eeh	; 9b06  .....-+)..++.

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_caracteres: Paredes, llaves, la caja, la puerta, las
;   letras y el rotulo
;   0x9b13..0xa163  (1616 bytes)
DATA_dibujos_de_los_caracteres:
	defb 001h,001h,001h,001h,001h,001h,001h,001h,000h,001h,001h,001h,001h,001h,001h,001h	; 9b13  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 9b33  ................
	defb 0ffh,0ffh,0ffh,0ffh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 9b43  ................
	defb 0feh,0feh,0fch,0f8h,000h,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h	; 9b53  ................
	defb 000h,003h,007h,00fh,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h	; 9b63  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0aah,055h,0aah,055h,0aah,055h,0aah,055h	; 9b73  .........U.U.U.U
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,060h,000h	; 9b83  .............``.
	defb 000h,03eh,041h,041h,000h,041h,041h,03eh,000h,008h,008h,008h,000h,008h,008h,008h	; 9b93  .>AA.AA>........
	defb 000h,03eh,001h,001h,03eh,040h,040h,03eh,000h,03eh,001h,001h,03eh,001h,001h,03eh	; 9ba3  .>..>@@>.>..>..>
	defb 000h,041h,041h,041h,03eh,001h,001h,001h,000h,03eh,040h,040h,03eh,001h,001h,03eh	; 9bb3  .AAA>....>@@>..>
	defb 000h,03eh,040h,040h,03eh,041h,041h,03eh,000h,03eh,001h,001h,000h,001h,001h,001h	; 9bc3  .>@@>AA>.>......
	defb 000h,03eh,041h,041h,03eh,041h,041h,03eh,000h,03eh,041h,041h,03eh,001h,001h,03eh	; 9bd3  .>AA>AA>.>AA>..>
	defb 000h,03eh,041h,041h,041h,07fh,041h,041h,000h,07eh,041h,041h,07eh,041h,041h,07eh	; 9be3  .>AAA.AA.~AA~AA~
	defb 000h,03eh,041h,040h,040h,040h,041h,03eh,000h,07eh,041h,041h,041h,041h,041h,07eh	; 9bf3  .>A@@@A>.~AAAAA~
	defb 000h,07fh,040h,040h,07fh,040h,040h,07fh,000h,07fh,040h,040h,07eh,040h,040h,040h	; 9c03  ..@@.@@...@@~@@@
	defb 000h,03eh,041h,040h,040h,04fh,041h,03eh,000h,041h,041h,041h,07fh,041h,041h,041h	; 9c13  .>A@@OA>.AAA.AAA
	defb 000h,01ch,008h,008h,008h,008h,008h,01ch,000h,001h,001h,001h,001h,041h,041h,03eh	; 9c23  .............AA>
	defb 000h,041h,046h,058h,060h,058h,046h,041h,000h,040h,040h,040h,040h,040h,040h,07fh	; 9c33  .AFX`XFA.@@@@@@.
	defb 000h,063h,063h,055h,049h,041h,041h,041h,000h,061h,051h,051h,049h,045h,045h,043h	; 9c43  .ccUIAAA.aQQIEEC
	defb 000h,03eh,041h,041h,041h,041h,041h,03eh,000h,07eh,041h,041h,07eh,040h,040h,040h	; 9c53  .>AAAAA>.~AA~@@@
	defb 000h,07eh,041h,041h,07eh,041h,041h,041h,000h,03eh,041h,040h,03eh,001h,041h,03eh	; 9c63  .~AA~AAA.>A@>.A>
	defb 000h,07fh,008h,008h,008h,008h,008h,008h,000h,041h,041h,041h,041h,041h,041h,03eh	; 9c73  .........AAAAAA>
	defb 000h,041h,041h,022h,022h,014h,014h,008h,000h,041h,041h,049h,049h,049h,049h,036h	; 9c83  .AA""....AAIIII6
	defb 000h,041h,022h,014h,008h,014h,022h,041h,000h,041h,022h,014h,008h,008h,008h,008h	; 9c93  .A"..."A.A".....
	defb 000h,07fh,002h,004h,008h,010h,020h,07fh,030h,07ch,038h,010h,018h,010h,018h,010h	; 9ca3  ...... .0|8.....
	defb 030h,07ch,038h,010h,018h,010h,018h,010h,030h,07ch,038h,010h,018h,010h,018h,010h	; 9cb3  0|8.....0|8.....
	defb 030h,07ch,038h,010h,018h,010h,018h,010h,030h,07ch,038h,010h,018h,010h,018h,010h	; 9cc3  0|8.....0|8.....
	defb 030h,07ch,038h,010h,018h,010h,018h,010h,030h,07ch,038h,010h,018h,010h,018h,010h	; 9cd3  0|8.....0|8.....
	defb 0c0h,0deh,0d6h,0dah,0deh,0c0h,0c0h,0ceh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 9ce3  ................
	defb 0ceh,0ceh,0c4h,0c4h,0c0h,0c0h,0ffh,0feh,07fh,07fh,07fh,07fh,07fh,07fh,0ffh,0ffh	; 9cf3  ................
	defb 077h,0ddh,080h,0c0h,0e0h,0f0h,0f8h,0fch,077h,0ddh,001h,003h,007h,00fh,01fh,03fh	; 9d03  w.......w......?
	defb 0feh,001h,003h,003h,001h,001h,001h,0feh,07fh,080h,0c0h,0c0h,080h,080h,080h,07fh	; 9d13  ................
	defb 0fch,0f8h,0f0h,0e0h,0c0h,080h,0eeh,0bbh,03fh,01fh,00fh,007h,003h,001h,0eeh,0bbh	; 9d23  ........?.......
	defb 0c0h,0deh,0dah,0d6h,0deh,0c0h,0c0h,0ceh,0ffh,0feh,0feh,0fch,0ffh,0ffh,0ffh,0ffh	; 9d33  ................
	defb 0ceh,0ceh,0c4h,0c4h,0c0h,0c0h,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0fch,0ffh	; 9d43  ................
	defb 070h,0d0h,010h,030h,070h,0f0h,00fh,00fh,001h,003h,003h,007h,007h,00fh,0f8h,0f8h	; 9d53  p..0p...........
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 9d63  ................
	defb 00fh,00fh,0f0h,070h,030h,010h,0f0h,0b0h,0f8h,0f8h,00fh,007h,007h,003h,003h,001h	; 9d73  ...p0...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01fh,011h,011h,013h,012h,012h	; 9d83  ................
	defb 003h,002h,006h,00ch,009h,0f8h,008h,009h,080h,080h,0c3h,062h,03ah,02ah,02ah,02ah	; 9d93  ...........b:***
	defb 000h,000h,0f8h,008h,00bh,00ah,07eh,042h,000h,000h,000h,000h,0c0h,040h,040h,040h	; 9da3  ......~B.....@@@
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9db3  ................
	defb 000h,003h,007h,009h,012h,024h,048h,088h,0c0h,083h,006h,00ch,014h,028h,068h,0c8h	; 9dc3  .....$H......(h.
	defb 000h,000h,000h,007h,004h,004h,004h,004h,0ffh,081h,0a9h,0a9h,091h,091h,095h,095h	; 9dd3  ................
	defb 008h,008h,009h,03ch,03ch,024h,034h,024h,02ah,02ah,02ah,0ffh,081h,0bdh,081h,081h	; 9de3  ...<<$4$***.....
	defb 06eh,042h,06eh,042h,042h,067h,042h,06eh,0f0h,090h,090h,090h,090h,090h,090h,090h	; 9df3  nBnBBgBn........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,006h,004h,00ch,018h,010h,024h	; 9e03  ...............$
	defb 010h,011h,021h,023h,042h,046h,084h,084h,090h,0a0h,020h,040h,040h,040h,080h,080h	; 9e13  ..!#BF.... @@@..
	defb 000h,000h,000h,000h,002h,03ch,030h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 9e23  .....<0.........
	defb 020h,020h,040h,040h,080h,080h,080h,006h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e33    @@............
	defb 000h,000h,000h,000h,008h,0f0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e43  ................
	defb 018h,028h,048h,050h,050h,0b0h,0e0h,080h,000h,000h,000h,000h,000h,004h,00ch,009h	; 9e53  .(HPP...........
	defb 004h,004h,004h,004h,01fh,01fh,000h,000h,081h,081h,081h,081h,0ffh,0ffh,000h,000h	; 9e63  ................
	defb 02ch,02ah,034h,024h,0ffh,0ffh,000h,000h,0bdh,081h,0bdh,081h,0ffh,0ffh,000h,000h	; 9e73  ,*4$............
	defb 042h,042h,06eh,042h,0ffh,0ffh,000h,000h,090h,090h,090h,090h,0fch,0fch,000h,000h	; 9e83  BBnB............
	defb 000h,01ch,012h,026h,020h,021h,013h,00eh,021h,041h,041h,0c1h,081h,081h,001h,004h	; 9e93  ...& !..!AA.....
	defb 088h,009h,011h,011h,021h,041h,0c0h,000h,080h,080h,000h,000h,000h,081h,086h,078h	; 9ea3  ....!A.........x
	defb 010h,020h,041h,042h,0c2h,046h,03ah,001h,07dh,082h,002h,002h,003h,005h,009h,0f0h	; 9eb3  . AB.F:.}.......
	defb 00ah,00bh,012h,014h,024h,028h,048h,080h,0f0h,010h,011h,012h,026h,02ah,031h,000h	; 9ec3  ....$(H.....&*1.
	defb 047h,088h,008h,010h,020h,020h,0e0h,01fh,0e1h,011h,011h,026h,02ah,05ch,0a4h,0c8h	; 9ed3  G...  .....&*\..
	defb 0f0h,088h,008h,010h,011h,022h,024h,038h,0feh,020h,060h,0a0h,042h,044h,04ch,038h	; 9ee3  ....."$8. `.BDL8
	defb 000h,000h,000h,001h,003h,002h,006h,004h,003h,01ch,060h,080h,000h,000h,001h,006h	; 9ef3  ..........`.....
	defb 0fch,003h,000h,000h,041h,082h,006h,00ch,00fh,090h,060h,0a0h,010h,008h,008h,004h	; 9f03  ....A.....`.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f13  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,004h,004h,008h,018h,010h	; 9f33  ................
	defb 0e0h,090h,010h,010h,001h,030h,030h,020h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f43  .....00 ........
	defb 000h,001h,003h,006h,004h,00ch,018h,018h,0c0h,020h,021h,046h,044h,0c4h,082h,081h	; 9f53  ......... !FD...
	defb 000h,01dh,0e1h,002h,006h,008h,010h,0e0h,080h,000h,000h,000h,000h,000h,000h,000h	; 9f63  ................
	defb 008h,004h,003h,000h,000h,000h,000h,000h,008h,070h,080h,000h,001h,001h,003h,003h	; 9f73  .........p......
	defb 018h,030h,060h,0e0h,0c0h,080h,0c0h,030h,004h,004h,004h,00ch,008h,018h,038h,034h	; 9f83  .0`....0......84
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f93  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00fh,00ch,000h,000h	; 9fa3  ................
	defb 000h,000h,000h,080h,000h,001h,001h,003h,030h,060h,060h,0c0h,0c0h,081h,001h,003h	; 9fb3  ........0``.....
	defb 060h,060h,040h,0c0h,0c0h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fc3  ``@.............
	defb 031h,033h,022h,066h,064h,0cch,088h,098h,000h,000h,000h,000h,003h,003h,000h,000h	; 9fd3  13"fd...........
	defb 000h,000h,000h,020h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fe3  ... ............
	defb 007h,006h,00eh,01ch,01ch,038h,030h,070h,00fh,006h,002h,001h,001h,001h,001h,001h	; 9ff3  .....80p........
	defb 0c0h,001h,000h,000h,000h,000h,000h,000h,0e0h,030h,010h,020h,060h,040h,0c0h,080h	; a003  .........0. `@..
	defb 000h,001h,001h,002h,002h,004h,004h,008h,000h,080h,000h,000h,000h,000h,000h,000h	; a013  ................
	defb 000h,00ch,008h,018h,030h,030h,060h,060h,002h,002h,006h,004h,004h,00ch,00ch,008h	; a023  ....00``........
	defb 003h,007h,006h,00ch,018h,018h,030h,020h,000h,001h,007h,00eh,018h,018h,030h,030h	; a033  ......0 ......00
	defb 03dh,0c3h,001h,000h,000h,000h,000h,001h,0d0h,0f0h,0e0h,0c0h,0c0h,0c0h,080h,080h	; a043  =...............
	defb 000h,003h,003h,002h,006h,006h,00ch,01ch,000h,000h,000h,000h,000h,001h,001h,002h	; a053  ................
	defb 007h,01bh,020h,041h,081h,003h,003h,002h,007h,098h,0a0h,0c0h,080h,000h,000h,000h	; a063  .. A............
	defb 0c0h,0e0h,020h,020h,061h,061h,0c3h,0c3h,007h,01eh,030h,0e0h,0c0h,080h,080h,000h	; a073  ..  aa....0.....
	defb 0f0h,008h,004h,002h,002h,002h,007h,007h,000h,000h,000h,0c1h,0c3h,086h,04ch,038h	; a083  ..............L8
	defb 060h,0c8h,0d0h,0a0h,020h,020h,018h,007h,001h,002h,002h,004h,008h,010h,060h,080h	; a093  `...  ........`.
	defb 001h,001h,003h,003h,003h,001h,000h,000h,080h,080h,000h,000h,080h,081h,082h,07ch	; a0a3  ...............|
	defb 018h,018h,030h,070h,070h,0b0h,038h,01fh,000h,001h,002h,004h,008h,018h,060h,080h	; a0b3  ..0pp.8.......`.
	defb 0e0h,040h,040h,040h,040h,020h,020h,01fh,008h,008h,005h,006h,00ch,032h,0c1h,000h	; a0c3  .@@@@  ......2..
	defb 060h,0c0h,080h,000h,000h,000h,081h,07eh,060h,060h,060h,040h,040h,0e0h,030h,01fh	; a0d3  `......~```@@.0.
	defb 001h,001h,001h,003h,005h,019h,030h,0e0h,080h,080h,000h,001h,083h,086h,0c8h,070h	; a0e3  ......0........p
	defb 03ch,06ch,0c8h,088h,008h,004h,004h,003h,002h,004h,004h,008h,010h,020h,060h,0c0h	; a0f3  <l........... `.
	defb 006h,004h,00ch,008h,010h,030h,020h,060h,001h,001h,001h,003h,002h,002h,002h,001h	; a103  .....0 `........
	defb 083h,002h,002h,003h,003h,005h,008h,0f0h,000h,000h,000h,000h,000h,080h,0c0h,070h	; a113  ...............p
	defb 006h,006h,00ch,018h,018h,030h,060h,0c2h,000h,000h,000h,000h,000h,001h,007h,00eh	; a123  .....0`.........
	defb 000h,000h,003h,01ch,060h,080h,000h,000h,000h,007h,0f9h,003h,006h,00ch,008h,018h	; a133  ....`...........
	defb 0cch,0f0h,000h,000h,000h,000h,000h,000h,00ch,018h,018h,010h,010h,018h,00ch,00fh	; a143  ................
	defb 000h,000h,000h,001h,002h,00ch,078h,0e0h,020h,060h,040h,080h,000h,000h,000h,000h	; a153  ......x. `@.....

; ----------------------------------------------------------------------
; DATOS colores_de_los_caracteres: Los dieciseis primeros
;   0xa163..0xa1e3  (128 bytes)
DATA_colores_de_los_caracteres:
	defb 0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0ffh,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h	; a163  ................
	defb 0ffh,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h	; a173  .555555555555555
	defb 044h,044h,044h,044h,044h,044h,044h,044h,004h,004h,004h,004h,004h,004h,004h,004h	; a183  DDDDDDDD........
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; a193  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; a1a3  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,020h,020h,020h,020h,020h,020h,020h,020h	; a1b3  ........        
	defb 020h,020h,020h,020h,020h,020h,020h,020h,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah	; a1c3          ********
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; a1d3                  

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_sprites: De 8 x 8: el ladron, los guardias y el disparo
;   0xa1e3..0xa22b  (72 bytes)
DATA_dibujos_de_los_sprites:
	defb 010h,03ch,05ah,01ah,018h,010h,010h,010h,008h,03ch,05ah,058h,018h,008h,008h,008h	; a1e3  .<Z......<ZX....
	defb 008h,09eh,079h,00ah,038h,048h,046h,081h,010h,018h,03ch,00ch,018h,028h,018h,00ch	; a1f3  ..y.8HF...<..(..
	defb 010h,079h,09eh,050h,01ch,012h,062h,081h,008h,018h,03ch,030h,018h,014h,018h,030h	; a203  .y.P..b...<0...0
	defb 018h,018h,018h,018h,018h,018h,018h,018h,000h,000h,000h,018h,018h,000h,000h,000h	; a213  ................
	defb 000h,002h,0c4h,028h,029h,026h,01eh,000h	; a223  ...()&..

; ----------------------------------------------------------------------
; DATOS colores_de_las_cosas: Llaves, caja y puerta
;   0xa22b..0xa303  (216 bytes)
DATA_colores_de_las_cosas:
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; a22b  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; a23b  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; a24b  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,049h,019h,018h,019h,018h,018h,018h,018h	; a25b  ........I.......
	defb 04bh,04bh,04bh,04bh,04bh,04bh,04bh,04bh,018h,018h,016h,018h,016h,016h,010h,014h	; a26b  KKKKKKKK........
	defb 04bh,04bh,04bh,04bh,04bh,04bh,04bh,04bh,0f8h,0f8h,0abh,0abh,0abh,0abh,0abh,0abh	; a27b  KKKKKKKK........
	defb 0f8h,0f8h,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0abh,01ah,01ah,01ah,01ah,01ah,01ah,0a3h	; a28b  ................
	defb 0fbh,01fh,01fh,01fh,01fh,01fh,01fh,0f3h,0a3h,0a3h,0a3h,0a3h,0a3h,0a3h,0f8h,0f8h	; a29b  ................
	defb 0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f8h,0f8h,049h,019h,018h,019h,018h,018h,018h,018h	; a2ab  ........I.......
	defb 040h,0b4h,014h,014h,040h,040h,040h,040h,018h,018h,016h,018h,016h,016h,010h,014h	; a2bb  @...@@@@........
	defb 040h,040h,040h,040h,0b4h,014h,014h,040h,0fah,0fah,0fah,0fah,0fah,0fah,01fh,01fh	; a2cb  @@@@...@........
	defb 03ah,03ah,03ah,03ah,03ah,03ah,013h,013h,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; a2db  ::::::..........
	defb 013h,013h,013h,013h,013h,013h,013h,013h,01fh,01fh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh	; a2eb  ................
	defb 013h,013h,03bh,03bh,03bh,03bh,03bh,03bh	; a2fb  ..;;;;;;

; ----------------------------------------------------------------------
; DATOS plantas: Las ocho: 30 por 19 caracteres y donde empieza cada uno
;   0xa303..0xb513  (4624 bytes)
DATA_plantas:
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,006h,003h	; a303  ................
	defb 003h,003h,003h,003h,003h,003h,003h,000h,03ah,03bh,005h,006h,000h,006h,00ah,002h	; a313  ........:;......
	defb 002h,002h,002h,001h,00ah,002h,002h,002h,002h,002h,002h,001h,009h,005h,005h,005h	; a323  ................
	defb 005h,005h,005h,005h,006h,000h,03ch,03dh,004h,007h,000h,007h,009h,005h,005h,005h	; a333  ......<=........
	defb 005h,008h,009h,006h,003h,003h,003h,003h,003h,003h,002h,002h,002h,001h,00ah,002h	; a343  ................
	defb 002h,001h,007h,003h,002h,002h,001h,007h,000h,007h,001h,00ah,002h,002h,002h,002h	; a353  ................
	defb 001h,007h,000h,005h,005h,005h,005h,005h,005h,005h,005h,008h,009h,005h,006h,000h	; a363  ................
	defb 009h,005h,005h,005h,008h,007h,000h,007h,000h,009h,005h,005h,005h,005h,008h,007h	; a373  ................
	defb 000h,00ah,002h,002h,002h,001h,004h,00ah,002h,002h,002h,001h,007h,000h,002h,001h	; a383  ................
	defb 00ah,002h,001h,007h,000h,007h,003h,002h,002h,002h,002h,001h,004h,007h,000h,007h	; a393  ................
	defb 000h,005h,005h,008h,004h,009h,005h,005h,006h,000h,007h,000h,007h,000h,007h,003h	; a3a3  ................
	defb 000h,007h,000h,007h,000h,005h,005h,034h,005h,008h,004h,007h,000h,007h,000h,00ah	; a3b3  .......4........
	defb 002h,001h,004h,00ah,002h,001h,007h,000h,007h,000h,007h,000h,007h,003h,000h,007h	; a3c3  ................
	defb 000h,007h,000h,00ah,002h,002h,002h,002h,001h,007h,000h,007h,000h,007h,000h,008h	; a3d3  ................
	defb 004h,009h,006h,000h,007h,000h,007h,000h,036h,000h,007h,003h,000h,007h,000h,007h	; a3e3  ........6.......
	defb 000h,009h,005h,005h,005h,006h,000h,007h,000h,007h,000h,007h,000h,004h,03eh,03fh	; a3f3  ..............>?
	defb 007h,000h,007h,000h,007h,000h,007h,000h,007h,003h,000h,007h,000h,007h,003h,002h	; a403  ................
	defb 001h,00ah,002h,002h,000h,007h,000h,009h,008h,009h,008h,004h,040h,041h,009h,008h	; a413  ............@A..
	defb 009h,005h,007h,000h,007h,000h,007h,003h,000h,007h,000h,007h,000h,005h,008h,009h	; a423  ................
	defb 005h,006h,000h,007h,000h,00ah,000h,00ah,001h,004h,042h,043h,00ah,001h,00ah,001h	; a433  ..........BC....
	defb 007h,000h,007h,000h,009h,005h,008h,007h,000h,007h,003h,001h,00ah,002h,002h,002h	; a443  ................
	defb 000h,007h,000h,007h,000h,007h,000h,004h,004h,004h,007h,000h,007h,000h,007h,000h	; a453  ................
	defb 007h,000h,00ah,002h,001h,007h,000h,007h,000h,005h,038h,005h,005h,006h,000h,009h	; a463  ..........8.....
	defb 008h,007h,000h,007h,003h,002h,004h,00ah,002h,000h,007h,000h,007h,000h,009h,008h	; a473  ................
	defb 007h,003h,000h,009h,037h,007h,003h,002h,002h,002h,001h,007h,003h,002h,001h,007h	; a483  ....7...........
	defb 000h,009h,005h,008h,004h,009h,005h,008h,007h,000h,007h,000h,00ah,001h,007h,003h	; a493  ................
	defb 000h,00ah,001h,007h,000h,005h,005h,005h,008h,009h,006h,003h,000h,007h,003h,002h	; a4a3  ................
	defb 002h,001h,004h,00ah,002h,002h,002h,000h,007h,000h,007h,000h,007h,003h,000h,007h	; a4b3  ................
	defb 000h,007h,000h,00ah,002h,002h,002h,001h,007h,003h,000h,009h,005h,005h,005h,008h	; a4c3  ................
	defb 004h,009h,005h,005h,005h,008h,007h,000h,007h,000h,007h,003h,000h,007h,000h,007h	; a4d3  ................
	defb 000h,007h,003h,003h,003h,000h,007h,003h,003h,001h,00ah,002h,002h,002h,002h,002h	; a4e3  ................
	defb 002h,002h,002h,002h,002h,000h,007h,000h,007h,003h,000h,007h,000h,007h,000h,007h	; a4f3  ................
	defb 003h,003h,003h,000h,007h,003h,003h,000h,007h,003h,003h,003h,003h,003h,003h,003h	; a503  ................
	defb 003h,003h,003h,000h,007h,000h,007h,003h,000h,007h,000h,007h,000h,009h,005h,005h	; a513  ................
	defb 006h,000h,009h,005h,005h,008h,009h,005h,005h,005h,034h,005h,005h,005h,005h,005h	; a523  ..........4.....
	defb 005h,008h,007h,000h,009h,005h,008h,007h,000h,007h,080h,050h,038h,010h,098h,018h	; a533  ...........P8...
	defb 0f0h,008h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; a543  ................
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,006h	; a553  ................
	defb 00ah,001h,00ah,001h,00ah,001h,004h,00ah,002h,002h,001h,004h,00ah,001h,004h,004h	; a563  ................
	defb 00ah,001h,00ah,002h,002h,002h,002h,002h,002h,002h,002h,002h,001h,007h,007h,000h	; a573  ................
	defb 007h,000h,007h,000h,00ah,001h,005h,005h,006h,001h,007h,000h,004h,004h,007h,000h	; a583  ................
	defb 007h,000h,005h,005h,005h,005h,005h,005h,005h,005h,008h,007h,007h,000h,007h,000h	; a593  ................
	defb 007h,000h,007h,000h,004h,033h,007h,000h,009h,006h,001h,00ah,001h,008h,007h,000h	; a5a3  .....3..........
	defb 004h,004h,00ah,002h,002h,002h,002h,002h,002h,002h,007h,000h,007h,000h,007h,000h	; a5b3  ................
	defb 007h,000h,00ah,002h,002h,000h,004h,009h,006h,001h,008h,00ah,002h,003h,002h,002h	; a5c3  ................
	defb 002h,000h,005h,005h,005h,005h,005h,006h,007h,000h,007h,000h,007h,000h,007h,000h	; a5d3  ................
	defb 009h,005h,006h,000h,004h,004h,007h,000h,004h,009h,005h,005h,006h,000h,006h,000h	; a5e3  ................
	defb 00ah,002h,002h,002h,001h,007h,009h,006h,001h,006h,001h,008h,007h,000h,004h,004h	; a5f3  ................
	defb 007h,000h,004h,004h,007h,000h,00ah,002h,002h,001h,007h,000h,007h,000h,007h,000h	; a603  ................
	defb 005h,005h,008h,007h,004h,009h,008h,009h,008h,004h,009h,008h,004h,004h,009h,008h	; a613  ................
	defb 004h,004h,009h,008h,009h,005h,005h,008h,007h,000h,007h,000h,007h,000h,00ah,002h	; a623  ................
	defb 002h,002h,00ah,002h,002h,002h,002h,002h,002h,001h,00ah,002h,002h,002h,002h,001h	; a633  ................
	defb 03eh,03fh,002h,002h,002h,001h,007h,000h,007h,000h,007h,000h,007h,000h,005h,006h	; a643  >?..............
	defb 009h,005h,005h,034h,005h,005h,005h,008h,009h,005h,005h,005h,005h,008h,040h,041h	; a653  ...4..........@A
	defb 005h,005h,005h,008h,009h,008h,007h,000h,007h,000h,007h,000h,004h,007h,00ah,002h	; a663  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,001h,042h,043h,00ah,002h	; a673  ............BC..
	defb 002h,002h,002h,002h,002h,000h,007h,000h,007h,000h,004h,007h,009h,005h,006h,000h	; a683  ................
	defb 006h,000h,005h,005h,005h,005h,005h,005h,005h,008h,004h,004h,009h,005h,005h,005h	; a693  ................
	defb 005h,005h,005h,008h,007h,000h,007h,000h,004h,007h,00ah,001h,007h,000h,007h,000h	; a6a3  ................
	defb 00ah,002h,002h,001h,00ah,001h,004h,004h,00ah,001h,00ah,002h,002h,001h,00ah,002h	; a6b3  ................
	defb 002h,002h,002h,000h,007h,000h,004h,007h,007h,000h,007h,000h,007h,000h,009h,006h	; a6c3  ................
	defb 000h,008h,007h,003h,001h,00ah,001h,000h,009h,006h,000h,008h,009h,005h,006h,000h	; a6d3  ................
	defb 005h,008h,007h,000h,004h,007h,007h,000h,007h,000h,007h,000h,004h,007h,000h,004h	; a6e3  ................
	defb 007h,000h,006h,001h,006h,000h,004h,007h,000h,004h,004h,004h,007h,000h,00ah,002h	; a6f3  ................
	defb 002h,000h,004h,007h,007h,000h,007h,000h,007h,000h,004h,007h,000h,004h,036h,000h	; a703  ..............6.
	defb 009h,008h,007h,000h,004h,007h,000h,03ah,03bh,004h,007h,000h,009h,005h,005h,008h	; a713  .......:;.......
	defb 004h,007h,007h,000h,009h,008h,009h,008h,004h,007h,000h,004h,007h,000h,004h,004h	; a723  ................
	defb 007h,000h,033h,007h,000h,03ch,03dh,004h,007h,003h,002h,002h,001h,00ah,002h,002h	; a733  ..3..<=.........
	defb 007h,003h,002h,002h,002h,001h,00ah,002h,003h,001h,007h,000h,004h,004h,007h,000h	; a743  ................
	defb 00ah,002h,003h,001h,004h,004h,007h,000h,005h,006h,000h,009h,005h,006h,009h,005h	; a753  ................
	defb 005h,005h,005h,008h,009h,005h,005h,008h,009h,008h,004h,004h,009h,008h,009h,005h	; a763  ................
	defb 005h,008h,004h,004h,009h,008h,004h,007h,000h,004h,033h,007h,080h,050h,030h,050h	; a773  ..........3..P0P
	defb 0b0h,050h,078h,098h,003h,003h,003h,003h,003h,003h,003h,003h,003h,005h,005h,005h	; a783  .Px.............
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; a793  ................
	defb 005h,006h,000h,034h,005h,005h,005h,005h,005h,006h,000h,00ah,001h,00ah,002h,002h	; a7a3  ...4............
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,001h,007h	; a7b3  ................
	defb 003h,002h,002h,002h,002h,002h,001h,007h,000h,007h,000h,007h,000h,005h,005h,005h	; a7c3  ................
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,006h,000h,007h,035h,000h	; a7d3  ..............5.
	defb 005h,005h,005h,006h,000h,007h,000h,007h,000h,007h,000h,00ah,002h,002h,002h,002h	; a7e3  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,007h,007h,000h,004h,00ah	; a7f3  ................
	defb 001h,007h,000h,007h,000h,007h,000h,007h,000h,007h,000h,005h,005h,005h,005h,006h	; a803  ................
	defb 000h,005h,005h,005h,005h,005h,005h,006h,000h,007h,009h,008h,004h,007h,000h,007h	; a813  ................
	defb 000h,007h,003h,002h,000h,007h,000h,007h,000h,004h,004h,00ah,002h,002h,000h,00ah	; a823  ................
	defb 002h,001h,00ah,001h,00ah,002h,000h,007h,002h,002h,002h,002h,000h,007h,000h,009h	; a833  ................
	defb 005h,005h,008h,007h,000h,007h,000h,00ah,002h,002h,000h,006h,000h,007h,003h,000h	; a843  ................
	defb 007h,000h,007h,000h,008h,007h,000h,005h,005h,006h,000h,007h,003h,002h,002h,002h	; a853  ................
	defb 001h,007h,003h,002h,000h,007h,000h,005h,008h,007h,000h,007h,003h,000h,007h,000h	; a863  ................
	defb 007h,000h,004h,007h,000h,00ah,001h,007h,000h,009h,005h,005h,005h,006h,000h,009h	; a873  ................
	defb 005h,005h,03eh,03fh,000h,00ah,001h,007h,000h,007h,003h,000h,007h,000h,007h,000h	; a883  ..>?............
	defb 004h,007h,000h,007h,000h,007h,000h,00ah,002h,002h,001h,007h,003h,002h,002h,002h	; a893  ................
	defb 040h,041h,000h,007h,000h,009h,008h,007h,003h,000h,007h,000h,007h,000h,004h,007h	; a8a3  @A..............
	defb 000h,007h,000h,007h,000h,009h,005h,006h,000h,009h,005h,005h,005h,008h,042h,043h	; a8b3  ..............BC
	defb 004h,007h,003h,002h,002h,002h,003h,000h,007h,000h,007h,000h,004h,007h,000h,007h	; a8c3  ................
	defb 000h,007h,003h,002h,001h,007h,000h,00ah,002h,002h,002h,002h,002h,002h,002h,002h	; a8d3  ................
	defb 000h,005h,005h,005h,005h,008h,007h,000h,007h,000h,033h,007h,000h,007h,000h,007h	; a8e3  ..........3.....
	defb 000h,005h,008h,007h,000h,007h,000h,005h,005h,005h,005h,005h,005h,005h,008h,00ah	; a8f3  ................
	defb 002h,002h,002h,001h,007h,003h,002h,003h,002h,002h,000h,007h,000h,007h,000h,00ah	; a903  ................
	defb 002h,002h,000h,007h,000h,00ah,002h,002h,002h,002h,002h,002h,002h,002h,000h,005h	; a913  ................
	defb 006h,000h,009h,005h,005h,005h,005h,006h,000h,036h,000h,007h,000h,009h,005h,006h	; a923  .........6......
	defb 000h,007h,000h,007h,003h,003h,003h,003h,003h,003h,000h,005h,008h,004h,007h,003h	; a933  ................
	defb 002h,002h,002h,002h,002h,007h,000h,007h,000h,007h,003h,002h,001h,007h,000h,007h	; a943  ................
	defb 000h,009h,005h,005h,005h,005h,005h,005h,008h,00ah,002h,002h,002h,000h,005h,005h	; a953  ................
	defb 005h,005h,008h,007h,000h,007h,000h,007h,000h,005h,008h,007h,000h,007h,000h,00ah	; a963  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,000h,035h,003h,000h,004h,004h,004h,004h	; a973  .........5......
	defb 004h,007h,003h,002h,000h,007h,003h,002h,002h,002h,000h,007h,003h,002h,003h,003h	; a983  ................
	defb 003h,003h,003h,003h,003h,003h,000h,007h,000h,03ah,03bh,004h,004h,004h,004h,007h	; a993  .........:;.....
	defb 005h,005h,008h,009h,005h,005h,005h,005h,008h,009h,005h,005h,005h,005h,005h,005h	; a9a3  ................
	defb 005h,005h,005h,005h,008h,007h,000h,03ch,03dh,004h,004h,004h,004h,007h,080h,050h	; a9b3  .......<=......P
	defb 0f0h,008h,010h,088h,030h,088h,006h,003h,003h,000h,005h,005h,005h,005h,005h,005h	; a9c3  ....0...........
	defb 005h,005h,005h,005h,034h,006h,003h,003h,003h,003h,003h,000h,005h,005h,005h,005h	; a9d3  ....4...........
	defb 005h,005h,005h,006h,007h,003h,003h,000h,00ah,002h,002h,002h,001h,00ah,002h,002h	; a9e3  ................
	defb 002h,002h,001h,007h,003h,003h,003h,003h,003h,000h,00ah,002h,002h,002h,002h,002h	; a9f3  ................
	defb 001h,007h,007h,003h,003h,000h,007h,003h,003h,003h,000h,007h,003h,003h,003h,003h	; aa03  ................
	defb 000h,009h,005h,005h,005h,005h,005h,037h,009h,005h,005h,005h,005h,005h,008h,007h	; aa13  .......7........
	defb 007h,003h,003h,000h,009h,005h,005h,005h,008h,007h,003h,003h,003h,003h,000h,00ah	; aa23  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,001h,007h,007h,003h	; aa33  ................
	defb 003h,000h,00ah,002h,002h,002h,002h,002h,003h,003h,003h,003h,000h,007h,003h,003h	; aa43  ................
	defb 003h,003h,000h,005h,005h,005h,005h,005h,005h,005h,008h,007h,007h,003h,003h,000h	; aa53  ................
	defb 007h,003h,003h,003h,003h,003h,003h,003h,003h,003h,000h,007h,003h,003h,003h,003h	; aa63  ................
	defb 000h,00ah,002h,002h,002h,002h,002h,001h,00ah,001h,007h,003h,003h,000h,007h,003h	; aa73  ................
	defb 003h,003h,000h,005h,005h,005h,005h,005h,008h,007h,003h,003h,003h,003h,000h,007h	; aa83  ................
	defb 003h,003h,003h,003h,003h,000h,007h,000h,007h,003h,003h,000h,007h,003h,003h,003h	; aa93  ................
	defb 000h,00ah,002h,002h,002h,002h,001h,007h,003h,000h,005h,005h,008h,007h,003h,003h	; aaa3  ................
	defb 003h,003h,003h,000h,007h,000h,007h,003h,003h,000h,007h,003h,003h,003h,000h,009h	; aab3  ................
	defb 005h,005h,005h,005h,03eh,03fh,003h,003h,002h,002h,002h,002h,003h,003h,000h,005h	; aac3  ....>?..........
	defb 005h,008h,038h,006h,007h,003h,003h,000h,007h,003h,003h,003h,003h,002h,002h,002h	; aad3  ..8.............
	defb 002h,001h,040h,041h,005h,005h,005h,005h,005h,005h,005h,005h,008h,00ah,002h,002h	; aae3  ..@A............
	defb 001h,007h,007h,003h,003h,000h,007h,003h,003h,003h,003h,003h,003h,003h,003h,000h	; aaf3  ................
	defb 042h,043h,002h,002h,002h,002h,002h,002h,002h,002h,001h,007h,003h,000h,008h,007h	; ab03  BC..............
	defb 007h,003h,003h,000h,009h,005h,005h,005h,005h,005h,005h,005h,005h,006h,001h,007h	; ab13  ................
	defb 003h,003h,003h,003h,003h,003h,003h,003h,000h,007h,003h,000h,00ah,001h,002h,003h	; ab23  ................
	defb 003h,000h,00ah,002h,002h,002h,002h,002h,001h,00ah,001h,007h,000h,007h,003h,003h	; ab33  ................
	defb 003h,003h,003h,003h,003h,003h,000h,007h,003h,000h,007h,000h,035h,003h,003h,000h	; ab43  ............5...
	defb 007h,003h,003h,003h,003h,003h,000h,007h,000h,007h,000h,007h,003h,003h,003h,003h	; ab53  ................
	defb 003h,003h,003h,003h,000h,007h,003h,000h,007h,000h,007h,003h,003h,000h,007h,003h	; ab63  ................
	defb 003h,003h,003h,003h,000h,007h,000h,007h,000h,007h,003h,003h,003h,003h,003h,003h	; ab73  ................
	defb 003h,003h,000h,009h,005h,008h,007h,000h,007h,003h,003h,000h,007h,003h,003h,003h	; ab83  ................
	defb 003h,003h,000h,007h,000h,007h,000h,007h,003h,003h,003h,003h,003h,003h,003h,003h	; ab93  ................
	defb 000h,00ah,002h,001h,007h,000h,007h,003h,003h,000h,007h,003h,003h,003h,003h,003h	; aba3  ................
	defb 000h,007h,000h,007h,000h,009h,005h,005h,005h,005h,005h,005h,005h,005h,008h,007h	; abb3  ................
	defb 003h,000h,009h,006h,007h,003h,003h,003h,002h,003h,003h,003h,003h,003h,000h,007h	; abc3  ................
	defb 000h,007h,003h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,003h,000h	; abd3  ................
	defb 03ah,03bh,009h,005h,005h,005h,005h,005h,005h,005h,005h,005h,008h,007h,000h,009h	; abe3  :;..............
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,034h,005h,005h,008h,03ch,03dh	; abf3  ..........4...<=
	defb 080h,050h,028h,028h,0b0h,050h,0e8h,078h,005h,005h,005h,005h,005h,005h,005h,005h	; ac03  .P((.P.x........
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,006h,000h	; ac13  ................
	defb 005h,005h,005h,005h,005h,006h,00ah,002h,002h,001h,00ah,001h,00ah,002h,002h,002h	; ac23  ................
	defb 002h,002h,002h,002h,001h,00ah,002h,002h,002h,002h,002h,002h,002h,000h,00ah,002h	; ac33  ................
	defb 002h,002h,001h,007h,038h,005h,005h,008h,007h,000h,007h,000h,005h,005h,005h,005h	; ac43  ....8...........
	defb 005h,006h,000h,007h,000h,005h,005h,005h,005h,005h,005h,008h,007h,000h,005h,006h	; ac53  ................
	defb 000h,007h,002h,002h,002h,002h,002h,000h,007h,000h,00ah,001h,00ah,002h,001h,007h	; ac63  ................
	defb 000h,007h,003h,002h,002h,002h,001h,00ah,001h,00ah,002h,000h,00ah,002h,000h,007h	; ac73  ................
	defb 000h,005h,005h,005h,005h,008h,007h,000h,007h,000h,007h,003h,000h,007h,000h,009h	; ac83  ................
	defb 005h,005h,005h,005h,008h,007h,000h,007h,000h,008h,009h,006h,000h,007h,000h,00ah	; ac93  ................
	defb 002h,002h,002h,002h,002h,000h,007h,000h,007h,003h,000h,007h,003h,002h,002h,002h	; aca3  ................
	defb 002h,002h,002h,002h,000h,007h,003h,001h,00ah,003h,008h,007h,000h,007h,000h,005h	; acb3  ................
	defb 005h,005h,005h,008h,007h,000h,007h,003h,000h,009h,005h,005h,005h,005h,005h,005h	; acc3  ................
	defb 005h,005h,008h,007h,003h,000h,007h,000h,033h,007h,000h,007h,000h,00ah,002h,002h	; acd3  ........3.......
	defb 002h,002h,002h,000h,007h,003h,003h,002h,002h,002h,001h,00ah,002h,002h,002h,002h	; ace3  ................
	defb 002h,002h,003h,000h,007h,003h,002h,002h,000h,009h,008h,007h,000h,005h,005h,005h	; acf3  ................
	defb 005h,008h,007h,003h,003h,000h,03eh,03fh,000h,007h,000h,006h,000h,005h,005h,005h	; ad03  ......>?........
	defb 005h,008h,009h,005h,006h,003h,000h,00ah,002h,002h,000h,00ah,002h,001h,00ah,001h	; ad13  ................
	defb 009h,005h,005h,008h,040h,041h,008h,009h,008h,007h,000h,00ah,002h,002h,002h,002h	; ad23  ....@A..........
	defb 002h,001h,007h,003h,008h,009h,005h,005h,008h,007h,003h,000h,007h,003h,002h,002h	; ad33  ................
	defb 002h,001h,042h,043h,002h,002h,001h,007h,000h,009h,005h,005h,005h,005h,006h,000h	; ad43  ..BC............
	defb 009h,006h,001h,00ah,002h,002h,001h,007h,003h,000h,009h,006h,000h,005h,005h,008h	; ad53  ................
	defb 004h,009h,005h,005h,008h,007h,000h,00ah,002h,001h,00ah,002h,002h,000h,004h,007h	; ad63  ................
	defb 008h,009h,005h,006h,000h,007h,003h,003h,001h,007h,003h,002h,002h,002h,001h,00ah	; ad73  ................
	defb 002h,002h,001h,007h,000h,007h,003h,000h,007h,000h,005h,006h,001h,007h,00ah,002h	; ad83  ................
	defb 002h,002h,000h,009h,005h,005h,008h,007h,000h,034h,005h,006h,000h,007h,000h,006h	; ad93  .........4......
	defb 000h,009h,008h,007h,003h,000h,007h,000h,00ah,002h,000h,007h,009h,005h,005h,006h	; ada3  ................
	defb 003h,002h,002h,002h,001h,007h,003h,002h,001h,007h,000h,007h,000h,007h,003h,002h	; adb3  ................
	defb 002h,002h,003h,000h,007h,000h,007h,003h,000h,007h,002h,002h,001h,007h,000h,006h	; adc3  ................
	defb 000h,005h,008h,007h,000h,005h,008h,007h,000h,007h,000h,009h,005h,005h,005h,005h	; add3  ................
	defb 005h,008h,009h,008h,009h,006h,000h,007h,000h,034h,008h,009h,008h,007h,000h,00ah	; ade3  .........4......
	defb 002h,002h,000h,00ah,002h,002h,000h,007h,000h,00ah,002h,002h,001h,00ah,002h,001h	; adf3  ................
	defb 00ah,002h,001h,007h,000h,007h,000h,004h,004h,00ah,001h,007h,003h,002h,000h,005h	; ae03  ................
	defb 008h,007h,000h,005h,008h,009h,008h,007h,000h,03ah,03bh,007h,000h,008h,007h,000h	; ae13  .........:;.....
	defb 008h,007h,000h,007h,003h,002h,002h,002h,000h,009h,005h,005h,008h,00ah,002h,002h	; ae23  ................
	defb 000h,004h,00ah,002h,002h,002h,000h,03ch,03dh,002h,000h,004h,007h,000h,033h,007h	; ae33  .......<=.....3.
	defb 000h,007h,080h,050h,038h,008h,0d0h,008h,058h,018h,005h,006h,003h,003h,003h,003h	; ae43  ...P8...X.......
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,000h,006h,003h,003h,003h	; ae53  ................
	defb 003h,003h,003h,003h,003h,003h,003h,003h,004h,007h,000h,005h,005h,005h,005h,005h	; ae63  ................
	defb 005h,005h,005h,005h,005h,005h,005h,005h,006h,000h,007h,000h,005h,034h,005h,005h	; ae73  .............4..
	defb 005h,005h,005h,005h,006h,003h,004h,007h,000h,039h,002h,002h,002h,002h,001h,00ah	; ae83  .........9......
	defb 002h,002h,002h,002h,002h,001h,007h,000h,007h,003h,002h,002h,002h,002h,002h,002h	; ae93  ................
	defb 002h,001h,007h,003h,004h,007h,000h,007h,003h,000h,005h,005h,008h,007h,003h,003h	; aea3  ................
	defb 003h,003h,003h,000h,007h,000h,009h,005h,005h,005h,005h,005h,005h,005h,006h,000h	; aeb3  ................
	defb 007h,003h,004h,007h,000h,007h,003h,000h,00ah,002h,001h,007h,003h,003h,000h,005h	; aec3  ................
	defb 005h,008h,007h,000h,00ah,002h,002h,001h,00ah,002h,001h,00ah,002h,000h,007h,003h	; aed3  ................
	defb 004h,007h,000h,009h,005h,008h,009h,005h,008h,007h,003h,003h,000h,00ah,002h,002h	; aee3  ................
	defb 002h,003h,002h,003h,003h,000h,007h,003h,000h,007h,003h,000h,007h,003h,004h,007h	; aef3  ................
	defb 003h,002h,002h,001h,00ah,002h,002h,002h,003h,003h,000h,009h,005h,005h,005h,006h	; af03  ................
	defb 003h,003h,003h,000h,007h,003h,000h,007h,003h,000h,007h,003h,004h,009h,005h,005h	; af13  ................
	defb 005h,008h,009h,005h,006h,003h,003h,003h,000h,00ah,002h,002h,001h,007h,003h,003h	; af23  ................
	defb 003h,000h,007h,000h,008h,009h,006h,000h,007h,003h,00ah,002h,002h,007h,002h,001h	; af33  ................
	defb 00ah,001h,007h,003h,003h,003h,000h,004h,03eh,03fh,000h,007h,003h,003h,003h,000h	; af43  ........>?......
	defb 007h,000h,00ah,001h,007h,000h,007h,003h,007h,003h,003h,003h,003h,000h,036h,000h	; af53  ..............6.
	defb 007h,003h,003h,003h,000h,004h,040h,041h,008h,009h,005h,005h,005h,008h,007h,000h	; af63  ......@A........
	defb 007h,000h,036h,000h,007h,003h,007h,003h,003h,003h,003h,000h,007h,000h,007h,003h	; af73  ..6.............
	defb 003h,003h,000h,004h,042h,043h,002h,002h,002h,002h,001h,00ah,002h,000h,007h,003h	; af83  ....BC..........
	defb 002h,000h,007h,003h,007h,003h,003h,003h,003h,000h,009h,008h,007h,003h,003h,003h	; af93  ................
	defb 000h,00ah,002h,002h,003h,003h,003h,003h,000h,007h,003h,000h,007h,003h,003h,000h	; afa3  ................
	defb 007h,003h,007h,000h,005h,005h,005h,008h,004h,004h,009h,005h,006h,003h,000h,007h	; afb3  ................
	defb 003h,003h,003h,003h,003h,003h,000h,007h,003h,000h,007h,003h,003h,000h,007h,003h	; afc3  ................
	defb 007h,003h,002h,002h,002h,002h,002h,002h,002h,001h,007h,003h,000h,007h,003h,003h	; afd3  ................
	defb 003h,003h,003h,003h,003h,002h,003h,000h,007h,000h,005h,008h,009h,006h,009h,005h	; afe3  ................
	defb 005h,006h,003h,003h,003h,003h,003h,000h,007h,003h,000h,009h,005h,006h,003h,003h	; aff3  ................
	defb 003h,003h,003h,003h,003h,000h,007h,000h,00ah,002h,001h,007h,002h,002h,001h,036h	; b003  ...............6
	defb 003h,003h,003h,003h,003h,000h,007h,003h,000h,00ah,001h,007h,003h,003h,003h,003h	; b013  ................
	defb 003h,003h,003h,003h,002h,000h,007h,003h,000h,007h,003h,003h,003h,002h,003h,003h	; b023  ................
	defb 003h,003h,003h,000h,007h,003h,000h,007h,000h,007h,000h,005h,005h,005h,005h,005h	; b033  ................
	defb 005h,005h,006h,000h,007h,003h,000h,007h,003h,003h,003h,003h,003h,003h,003h,003h	; b043  ................
	defb 003h,000h,009h,005h,008h,007h,000h,007h,003h,002h,002h,002h,000h,00ah,001h,03ah	; b053  ...............:
	defb 03bh,003h,002h,003h,000h,007h,005h,005h,005h,005h,005h,005h,005h,005h,005h,008h	; b063  ;...............
	defb 00ah,002h,002h,002h,000h,009h,005h,005h,005h,005h,008h,007h,000h,03ch,03dh,005h	; b073  .............<=.
	defb 005h,005h,008h,007h,080h,050h,098h,018h,038h,028h,0c8h,078h,005h,005h,005h,005h	; b083  .....P..8(.x....
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,006h,003h,003h,003h,000h,005h	; b093  ................
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,006h,00ah,002h,002h,002h,002h,002h	; b0a3  ................
	defb 002h,002h,002h,002h,002h,002h,002h,001h,007h,003h,003h,003h,000h,00ah,002h,002h	; b0b3  ................
	defb 002h,002h,002h,002h,002h,002h,001h,007h,007h,000h,005h,006h,000h,005h,005h,006h	; b0c3  ................
	defb 003h,003h,003h,003h,003h,000h,007h,003h,003h,003h,000h,007h,000h,035h,003h,003h	; b0d3  .............5..
	defb 000h,005h,005h,006h,000h,007h,007h,003h,001h,007h,000h,00ah,001h,007h,003h,003h	; b0e3  ................
	defb 003h,003h,003h,000h,007h,003h,003h,003h,000h,007h,000h,007h,003h,003h,000h,00ah	; b0f3  ................
	defb 000h,007h,000h,007h,009h,005h,008h,009h,008h,007h,000h,009h,005h,005h,006h,003h	; b103  ................
	defb 003h,000h,007h,003h,003h,003h,000h,007h,000h,007h,003h,003h,000h,007h,000h,007h	; b113  ................
	defb 000h,007h,00ah,002h,002h,002h,001h,007h,000h,004h,004h,004h,007h,003h,003h,000h	; b123  ................
	defb 007h,003h,003h,003h,000h,007h,000h,007h,003h,000h,008h,036h,000h,007h,000h,007h	; b133  ...........6....
	defb 009h,005h,005h,005h,006h,002h,000h,004h,004h,004h,007h,003h,003h,000h,007h,003h	; b143  ................
	defb 003h,003h,000h,007h,000h,007h,003h,000h,00ah,002h,000h,007h,000h,007h,00ah,002h	; b153  ................
	defb 002h,002h,002h,003h,003h,002h,002h,001h,007h,003h,003h,000h,007h,003h,003h,003h	; b163  ................
	defb 000h,007h,000h,007h,003h,000h,007h,003h,000h,007h,000h,007h,009h,005h,005h,005h	; b173  ................
	defb 006h,000h,034h,005h,005h,008h,007h,003h,003h,000h,03eh,03fh,005h,005h,008h,007h	; b183  ..4.......>?....
	defb 000h,007h,003h,000h,007h,003h,000h,007h,000h,007h,002h,002h,002h,002h,002h,003h	; b193  ................
	defb 002h,002h,002h,002h,002h,003h,003h,000h,040h,041h,002h,002h,002h,002h,000h,007h	; b1a3  ........@A......
	defb 003h,000h,007h,003h,000h,007h,000h,007h,005h,005h,005h,005h,005h,005h,005h,005h	; b1b3  ................
	defb 005h,005h,005h,006h,003h,000h,042h,043h,000h,005h,005h,006h,000h,009h,006h,000h	; b1c3  ......BC........
	defb 007h,003h,000h,007h,000h,007h,00ah,002h,002h,002h,002h,002h,002h,002h,002h,002h	; b1d3  ................
	defb 001h,007h,000h,006h,001h,007h,000h,039h,001h,007h,003h,002h,009h,008h,009h,005h	; b1e3  .......9........
	defb 008h,007h,000h,007h,007h,000h,035h,000h,006h,003h,000h,03ah,03bh,003h,000h,007h	; b1f3  ......5....:;...
	defb 000h,007h,000h,007h,000h,002h,000h,007h,003h,003h,00ah,002h,002h,002h,001h,007h	; b203  ................
	defb 000h,007h,007h,000h,007h,000h,007h,000h,008h,03ch,03dh,003h,000h,007h,000h,007h	; b213  .........<=.....
	defb 000h,007h,000h,005h,008h,007h,003h,003h,007h,003h,000h,006h,000h,007h,000h,007h	; b223  ................
	defb 007h,000h,007h,000h,007h,000h,00ah,002h,001h,006h,000h,007h,000h,007h,000h,007h	; b233  ................
	defb 000h,00ah,002h,001h,005h,008h,007h,003h,000h,007h,000h,007h,000h,007h,007h,000h	; b243  ................
	defb 007h,003h,002h,000h,007h,003h,000h,007h,000h,007h,000h,007h,000h,007h,000h,007h	; b253  ................
	defb 003h,000h,00ah,002h,002h,003h,000h,007h,000h,007h,000h,007h,007h,000h,009h,005h	; b263  ................
	defb 006h,000h,009h,005h,008h,009h,008h,007h,000h,007h,000h,007h,000h,007h,003h,000h	; b273  ................
	defb 007h,000h,005h,005h,008h,007h,000h,007h,000h,007h,007h,003h,002h,001h,007h,003h	; b283  ................
	defb 002h,002h,002h,002h,002h,002h,000h,007h,000h,007h,000h,007h,003h,000h,007h,000h	; b293  ................
	defb 00ah,002h,002h,002h,003h,002h,000h,007h,009h,005h,005h,008h,009h,005h,005h,005h	; b2a3  ................
	defb 005h,005h,005h,005h,008h,009h,008h,007h,000h,009h,005h,008h,009h,008h,009h,005h	; b2b3  ................
	defb 005h,005h,005h,005h,008h,007h,080h,050h,018h,018h,038h,088h,0d0h,070h,005h,005h	; b2c3  .......P..8..p..
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,006h,003h	; b2d3  ................
	defb 000h,005h,005h,005h,005h,006h,003h,003h,003h,003h,003h,003h,00ah,002h,002h,002h	; b2e3  ................
	defb 002h,002h,002h,002h,002h,001h,00ah,002h,002h,002h,002h,001h,007h,003h,000h,00ah	; b2f3  ................
	defb 002h,002h,001h,007h,003h,003h,003h,003h,003h,003h,007h,003h,003h,003h,003h,003h	; b303  ................
	defb 003h,003h,003h,000h,007h,003h,003h,003h,003h,000h,007h,003h,000h,007h,000h,005h	; b313  ................
	defb 008h,007h,003h,003h,003h,003h,000h,006h,007h,003h,003h,003h,003h,003h,003h,003h	; b323  ................
	defb 003h,000h,007h,003h,000h,034h,005h,008h,007h,003h,000h,007h,000h,00ah,002h,002h	; b333  .....4..........
	defb 003h,003h,003h,003h,000h,007h,007h,003h,003h,003h,003h,003h,003h,003h,003h,000h	; b343  ................
	defb 007h,003h,003h,002h,002h,002h,002h,003h,000h,007h,000h,009h,005h,006h,003h,003h	; b353  ................
	defb 003h,003h,000h,007h,009h,005h,005h,005h,005h,035h,003h,003h,003h,000h,009h,005h	; b363  .........5......
	defb 005h,005h,005h,005h,005h,005h,008h,007h,000h,004h,004h,009h,005h,005h,005h,006h	; b373  ................
	defb 000h,007h,00ah,002h,002h,002h,002h,002h,003h,003h,003h,000h,00ah,002h,002h,002h	; b383  ................
	defb 002h,002h,002h,002h,001h,007h,000h,004h,004h,00ah,001h,00ah,001h,007h,000h,007h	; b393  ................
	defb 007h,003h,003h,003h,003h,003h,003h,003h,003h,000h,007h,003h,003h,003h,003h,003h	; b3a3  ................
	defb 003h,003h,000h,007h,003h,002h,001h,007h,000h,007h,000h,007h,000h,007h,007h,003h	; b3b3  ................
	defb 003h,003h,003h,003h,003h,003h,003h,000h,007h,003h,003h,000h,03eh,03fh,003h,003h	; b3c3  ............>?..
	defb 000h,007h,000h,005h,008h,007h,000h,007h,000h,007h,000h,007h,009h,005h,005h,006h	; b3d3  ................
	defb 003h,003h,000h,005h,005h,008h,007h,003h,003h,000h,040h,041h,005h,005h,008h,007h	; b3e3  ..........@A....
	defb 000h,00ah,002h,002h,003h,002h,000h,007h,000h,007h,00ah,002h,002h,002h,003h,003h	; b3f3  ................
	defb 003h,002h,002h,001h,007h,003h,003h,000h,042h,043h,002h,002h,001h,007h,000h,007h	; b403  ........BC......
	defb 000h,006h,003h,003h,000h,007h,000h,007h,007h,003h,003h,003h,003h,003h,003h,003h	; b413  ................
	defb 003h,000h,036h,003h,003h,003h,002h,002h,003h,003h,000h,007h,000h,007h,000h,007h	; b423  ..6.............
	defb 003h,003h,000h,007h,000h,007h,007h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; b433  ................
	defb 002h,003h,003h,003h,003h,003h,003h,003h,000h,007h,000h,009h,008h,007h,003h,003h	; b443  ................
	defb 000h,009h,008h,007h,007h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; b453  ................
	defb 003h,003h,003h,003h,003h,003h,003h,002h,003h,002h,001h,007h,003h,003h,003h,002h	; b463  ................
	defb 001h,007h,007h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; b473  ................
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,002h,003h,003h,003h,003h,000h,007h	; b483  ................
	defb 007h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; b493  ................
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,000h,007h,007h,003h	; b4a3  ................
	defb 003h,003h,000h,035h,003h,003h,003h,003h,000h,03ah,03bh,003h,003h,003h,003h,003h	; b4b3  ...5.....:;.....
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,000h,007h,007h,003h,003h,003h	; b4c3  ................
	defb 000h,007h,003h,003h,003h,003h,000h,03ch,03dh,003h,003h,003h,003h,003h,003h,003h	; b4d3  .......<=.......
	defb 003h,003h,003h,003h,003h,003h,003h,003h,000h,007h,009h,005h,005h,005h,008h,009h	; b4e3  ................
	defb 006h,003h,003h,003h,000h,004h,009h,005h,005h,005h,034h,005h,005h,005h,005h,005h	; b4f3  ..........4.....
	defb 005h,005h,005h,005h,005h,005h,008h,007h,080h,050h,090h,030h,058h,060h,0a0h,068h	; b503  .........P.0X`.h

; ----------------------------------------------------------------------
; DATOS relleno: Lo que trae la memoria vacia: ceros y FFh
;   0xb513..0xc000  (2797 bytes)
DATA_relleno:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b513  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b523  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b533  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b543  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b553  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b563  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b573  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b583  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b593  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b5a3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b5b3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f7h,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b5c3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b5d3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b5e3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b5f3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b603  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b613  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b623  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0f7h,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b633  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b643  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b653  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b663  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b673  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b683  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b693  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b6a3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,010h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b6b3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0dfh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b6c3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b6d3  ................
	defb 0ffh,000h,0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b6e3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b6f3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b703  ................
	defb 000h,0ffh,000h,0f7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b713  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b723  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b733  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b743  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b753  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b763  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b773  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b783  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b793  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b7a3  ................
	defb 000h,0ffh,000h,0dfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b7b3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b7c3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b7d3  ................
	defb 0ffh,000h,0ffh,080h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b7e3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b7f3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b803  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b813  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b823  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b833  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b843  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b853  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b863  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b873  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b883  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b893  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b8a3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b8b3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b8c3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b8d3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b8e3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b8f3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b903  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b913  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b923  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b933  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b943  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b953  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b963  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b973  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b983  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b993  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b9a3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b9b3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b9c3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,008h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b9d3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b9e3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b9f3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; ba03  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; ba13  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; ba23  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; ba33  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; ba43  ................
	defb 000h,0fdh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; ba53  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; ba63  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; ba73  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; ba83  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; ba93  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; baa3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bab3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bac3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bad3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bae3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; baf3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bb03  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bb13  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bb23  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bb33  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bb43  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bb53  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bb63  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bb73  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,010h,0ffh	; bb83  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bb93  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bba3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bbb3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bbc3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bbd3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bbe3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bbf3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bc03  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bc13  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bc23  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bc33  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bc43  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bc53  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bc63  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bc73  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bc83  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bc93  ................
	defb 0ffh,000h,0ffh,010h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,008h,0ffh	; bca3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bcb3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bcc3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,020h	; bcd3  ............... 
	defb 0ffh,000h,0ffh,000h,0ffh,010h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bce3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bcf3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bd03  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bd13  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bd23  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bd33  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0fbh	; bd43  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bd53  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bd63  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bd73  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bd83  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bd93  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bda3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bdb3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bdc3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bdd3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bde3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bdf3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; be03  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; be13  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; be23  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; be33  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; be43  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; be53  ................
	defb 0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; be63  ................
	defb 000h,0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; be73  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; be83  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; be93  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bea3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; beb3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bec3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bed3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bee3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,000h,000h	; bef3  ................
	defb 07fh,075h,0f9h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bf03  .u..............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bf13  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bf23  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bf33  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bf43  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bf53  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bf63  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bf73  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bf83  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bf93  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,080h,0ffh,0ffh,000h,0ffh	; bfa3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bfb3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bfc3  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; bfd3  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; bfe3  ................
	defb 000h,0ffh,008h,0ffh,020h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bff3  .... ........
