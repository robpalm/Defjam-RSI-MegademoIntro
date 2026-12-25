; Symbolic reconstruction of the original starfield, sprite multiplexer and palette sequence.
InitEffects:
	LEA	Screen1,A0
ClearWorkspace:
	CLR.L	(A0)+
	CMPA.L	#WorkspaceEnd,A0
	BNE.S	ClearWorkspace
	BSR.W	InitStars
	CLR.L	D0
	CLR.B	MusicBank+$5b4
	JSR	MusicInit
	LEA	CopperTemplate(PC),A0
	LEA	CopperProgram,A1
CopyCopper:
	MOVE.L	(A0),(A1)+
	CMPI.L	#$fffffffe,(A0)+
	BNE.S	CopyCopper
	LEA	SpriteData,A1
	MOVE.W	#$0007,D1
InitSpriteChannel:
	MOVE.W	#$0003,D0
InitSpriteSegment:
	LEA	SpriteBall,A0
CopySpriteImage:
	MOVE.L	(A0)+,(A1)+
	CMPI.L	#$ffffffff,(A0)
	BNE.S	CopySpriteImage
	DBF	D0,InitSpriteSegment
	CLR.L	(A1)+
	DBF	D1,InitSpriteChannel
        lea Picture1,a0
        lea Screen1,a1
        bsr.w CopyPicture
        lea Picture2,a0
        lea Screen2,a1
        bsr.w CopyPicture
        lea Picture3,a0
        lea Screen3,a1
        bsr.w CopyPicture
	MOVE.W	#$001e,D7
WarmStars:
	BSR.W	ProjectStars
	DBF	D7,WarmStars
	RTS
EffectLoop:
	BSR.W	EraseStars
	BSR.W	DrawStars
	BSR.W	ProjectStars
	JSR	MusicTick
	BSR.W	UpdateFades
	BSR.W	AdvanceOrbit
	BSR.W	SortSprites
	BSR.W	WaitRaster
	BSR.W	UpdateSpriteControls
	BTST	#6,CIAA_PRA
	BNE.W	EffectLoop
	RTS
CopperTemplate:
	DC.L	$01200000,$01220000,$01240000,$01260000
	DC.L	$01280000,$012a0000,$012c0000,$012e0000
	DC.L	$01300000,$01320000,$01340000,$01360000
	DC.L	$01380000,$013a0000,$013c0000,$013e0000
	DC.L	$01a20000,$01a40000,$01a60000,$01aa0000
	DC.L	$01ac0000,$01ae0000,$01b20000,$01b40000
	DC.L	$01b60000,$01ba0000,$01bc0000,$01be0000
	DC.L	$01800000,$01820000,$01840000,$01860000
	DC.L	$01880000,$018a0000,$018c0000,$018e0000
	DC.L	$01005600,$01020000,$00e00000,$00e20000
	DC.L	$00e80000,$00ea0000,$00f00000,$00f20000
	DC.L	$00e40000,$00e60000,$00ec0000,$00ee0000
	DC.L	$01920000,$01940000,$01960000,$01040044
	DC.L	$01080000,$010a0000,$008e2881,$009028c1
	DC.L	$00920038,$009400d0,$fffffffe
WaitRaster:
	CMPI.B	#$18,VHPOSR
	BNE.S	WaitRaster
	BTST	#1,VPOSR+1
	BNE.S	WaitRaster
	RTS
SetPicturePointers:
        lea CopperProgram+$9a,a0
        moveq #2,d2
.plane:
        move.l d0,d1
        swap d1
        move.w d1,(a0)
        move.w d0,4(a0)
        addi.l #$2800,d0
        addq.l #8,a0
        dbra d2,.plane
        rts
CopyPicture:
        move.w #$7800/4-1,d0
.copy:
        move.l (a0)+,(a1)+
        dbra d0,.copy
        rts
OldCopperUnused:
	DS.L	1
InitStars:
	LEA	StarXYZ,A2
	LEA	StarColor,A3
	MOVE.W	#$0046,D0
InitStarLoop:
	BSR.S	ResetStar
	ADDQ.L	#6,A2
	SUBQ.W	#1,D0
	BNE.S	InitStarLoop
	RTS
ResetStar:
	MOVEM.L	D0-D1/A0-A1/A3,-(A7)
	MOVEA.L	RandomXCursor(PC),A0
	MOVEA.L	RandomYCursor(PC),A1
	CLR.L	D0
	CLR.L	D1
	MOVE.B	(A0)+,D0
	BNE.S	RandomXReady
	LEA	RandomXTable(PC),A0
RandomXReady:
	MOVE.B	(A1)+,D1
	BNE.S	RandomYReady
	LEA	RandomYTable(PC),A1
RandomYReady:
	SUBI.W	#$0080,D0
	SUBI.W	#$0080,D1
	MOVE.W	D0,(A2)
	MOVE.W	D1,2(A2)
	MOVE.W	#$36b0,4(A2)
	MOVE.W	#$0001,(A3)
	MOVE.L	A0,RandomXCursor
	MOVE.L	A1,RandomYCursor
	MOVEM.L	(A7)+,D0-D1/A0-A1/A3
	RTS
ProjectStars:
	MOVE.W	#$0046,D4
	LEA	StarXY,A1
	LEA	StarXYZ,A2
	LEA	StarColor,A3
ProjectStarLoop:
	CMPI.W	#$ffff,(A3)
	BNE.S	AdvanceDepth
	BSR.S	ResetStar
AdvanceDepth:
	MOVE.W	#$0082,D3
	SUB.W	D3,4(A2)
	BEQ.S	ClampDepth
	BPL.S	ChooseStarColor
ClampDepth:
	MOVE.W	#$0002,4(A2)
ChooseStarColor:
	CMPI.W	#$2710,4(A2)
	BHI.S	ProjectStarXY
	MOVE.W	#$0002,(A3)
	CMPI.W	#$1388,4(A2)
	BHI.S	ProjectStarXY
	MOVE.W	#$0003,(A3)
ProjectStarXY:
	MOVE.W	(A2)+,D0
	MULS	#$36b0,D0
	DIVS	2(A2),D0
	MOVE.W	D0,(A1)+
	MOVE.W	(A2)+,D1
	MULS	#$36b0,D1
	DIVS	(A2)+,D1
	MOVE.W	D1,(A1)+
	LEA	2(A3),A3
	SUBQ.W	#1,D4
	BNE.S	ProjectStarLoop
	RTS
EraseStars:
	MOVE.W	#$0046,D4
	LEA	StarOldPixels,A2
EraseStarLoop:
	MOVEA.L	#StarPlane1,A0
	MOVE.W	(A2)+,D1
	MOVE.W	(A2)+,D2
	BCLR	D2,0(A0,D1.W)
	ADDA.L	#$00002800,A0
	BCLR	D2,0(A0,D1.W)
	SUBQ.W	#1,D4
	BNE.S	EraseStarLoop
	RTS
DrawStars:
	MOVE.W	#$0046,D4
	LEA	StarXY,A1
	LEA	StarOldPixels,A2
	LEA	StarColor,A3
DrawStarLoop:
	MOVEA.L	#StarPlane1,A0
	MOVE.W	(A3)+,D3
	MOVE.W	(A1)+,D0
	MOVE.W	(A1)+,D1
	ADDI.W	#$009b,D0
	ADDI.W	#$0080,D1
	BSR.S	PlotStar
	SUBQ.W	#1,D4
	BNE.S	DrawStarLoop
	RTS
PlotStar:
	CMP.W	#$0140,D0
	BCC.S	StarOffscreen
	CMP.W	#$0100,D1
	BCC.S	StarOffscreen
	MOVE.W	D0,D2
	LSR.W	#3,D0
	ANDI.W	#$0007,D2
	MULU	#$0028,D1
	ADD.W	D0,D1
	EORI.W	#$00ff,D2
	MOVE.W	D1,(A2)+
	MOVE.W	D2,(A2)+
	BTST	#0,D3
	BEQ.S	PlotStarPlane2
	BSET	D2,0(A0,D1.W)
PlotStarPlane2:
	ADDA.L	#$00002800,A0
	BTST	#1,D3
	BEQ.S	PlotDone
	BSET	D2,0(A0,D1.W)
PlotDone:
	RTS
StarOffscreen:
	MOVE.W	#$ffff,-2(A3)
	RTS
RandomXCursor:
	DC.L	RandomXTable
RandomYCursor:
	DC.L	RandomYTable
RandomXTable:
	DC.L	$54e04e98,$6438697c,$af246fe8,$39db106d
	DC.L	$1e6ac5fb,$d9974f6b,$983b9cb1,$efbf166b
	DC.L	$153cfa84,$73d402cd,$a1389e58
	DC.W	$ac09
	DS.B	1
RandomYTable:
	DC.B	$90
	DC.L	$dcd67e6d,$c9624098,$ce11e152,$687a188f
	DC.L	$53763bf1,$378f5cad,$dea82a78,$b746893c
	DC.L	$f6ec4ddd,$d5448718,$5f09ab18,$d6160000
SortSprites:
	LEA	SpriteSorted,A1
	MOVE.W	#$001f,D7
ResetSorted:
	MOVE.W	#$ffff,(A1)+
	DBF	D7,ResetSorted
	LEA	SpriteUnsorted,A0
	MOVE.W	#$001f,D7
SortNext:
	LEA	SpriteSorted,A1
	MOVE.W	(A0)+,D0
FindSortedSlot:
	CMPI.W	#$ffff,(A1)
	BEQ.S	InsertSorted
	CMP.W	(A1)+,D0
	BHI.S	FindSortedSlot
	LEA	SpriteSorted+64,A2
	LEA	SpriteSorted+66,A3
ShiftSorted:
	MOVE.W	-(A2),-(A3)
	CMPA.L	A3,A1
	BNE.S	ShiftSorted
	MOVE.W	D0,(A2)
	DBF	D7,SortNext
	RTS
InsertSorted:
	MOVE.W	D0,(A1)
	DBF	D7,SortNext
	RTS
UpdateSpriteControls:
	LEA	SpriteSorted,A0
	LEA	SpriteSegmentPointers,A1
	CLR.W	D1
	MOVE.W	#$001f,D7
SpriteControlLoop:
	MOVEA.L	(A1)+,A2
	MOVE.B	(A0)+,D0
	MOVE.B	D0,(A2)+
	; VSTOP is nine bits: the ball at raster $f0 ends at $100.
	; Preserve that carry in SPRxCTL bit 1, or DMA reads past the image.
	MOVEQ	#0,D2
	ADDI.B	#$10,D0
	SCS	D2
	ANDI.W	#2,D2
	LSL.W	#8,D0
	OR.W	D2,D0
	MOVE.B	(A0)+,D1
	ADDI.W	#$0085,D1
	LSR.W	#1,D1
	BCC.S	SpriteXReady
	BSET	#0,D0
SpriteXReady:
	MOVE.B	D1,(A2)+
	MOVE.W	D0,(A2)+
	DBF	D7,SpriteControlLoop
	RTS
SpriteSegmentPointers:
        dc.l SpriteData+$0
        dc.l SpriteData+$114
        dc.l SpriteData+$228
        dc.l SpriteData+$33c
        dc.l SpriteData+$450
        dc.l SpriteData+$564
        dc.l SpriteData+$678
        dc.l SpriteData+$78c
        dc.l SpriteData+$44
        dc.l SpriteData+$158
        dc.l SpriteData+$26c
        dc.l SpriteData+$380
        dc.l SpriteData+$494
        dc.l SpriteData+$5a8
        dc.l SpriteData+$6bc
        dc.l SpriteData+$7d0
        dc.l SpriteData+$88
        dc.l SpriteData+$19c
        dc.l SpriteData+$2b0
        dc.l SpriteData+$3c4
        dc.l SpriteData+$4d8
        dc.l SpriteData+$5ec
        dc.l SpriteData+$700
        dc.l SpriteData+$814
        dc.l SpriteData+$cc
        dc.l SpriteData+$1e0
        dc.l SpriteData+$2f4
        dc.l SpriteData+$408
        dc.l SpriteData+$51c
        dc.l SpriteData+$630
        dc.l SpriteData+$744
        dc.l SpriteData+$858
SpriteBall:
	DC.L	$00500000,$07e007e0,$1a081ff8,$34943ffc
	DC.L	$58027ffe,$72227fde,$e875ff8f,$f4a1ffdf
	DC.L	$e801ffff,$d50bffff,$ea51ffff,$f50bffff
	DC.L	$7aa67ffe,$7d567ffe,$3f7c3ffc,$1ff81ff8
	DC.L	$07e007e0,$ffffffff
AdvanceOrbit:
	LEA	SpriteUnsorted,A1
	LEA	OrbitPhaseX,A0
	LEA	OrbitPhaseY,A4
	LEA	OrbitTableX,A2
	LEA	OrbitTableY,A3
	MOVE.W	#$001f,D7
OrbitLoop:
	ADDQ.B	#1,0(A0,D7.W)
	SUBQ.B	#1,0(A4,D7.W)
	MOVE.B	0(A0,D7.W),D0
	ANDI.W	#$00ff,D0
	MOVE.B	0(A2,D0.W),(A1)+
	MOVE.B	0(A4,D7.W),D0
	ANDI.W	#$00ff,D0
	MOVE.B	0(A3,D0.W),(A1)+
	DBF	D7,OrbitLoop
	RTS
OrbitPhaseX:
	DC.L	$00081018,$20283038,$40485058,$60687078
	DC.L	$80889098,$a0a8b0b8,$c0c8d0d8,$e0e8f0f8
OrbitPhaseY:
	DC.L	$00081018,$20283038,$40485058,$60687078
	DC.L	$80889098,$a0a8b0b8,$c0c8d0d8,$e0e8f0f8
UpdateFades:
	BTST	#1,FadeFlags
	BEQ.W	CheckSpriteFade
	BSR.W	FadeStars
CheckSpriteFade:
	BTST	#2,FadeFlags
	BEQ.W	CheckPictureFade
	BSR.W	FadeSprites
CheckPictureFade:
	BTST	#3,FadeFlags
	BEQ.W	FadeDone
	BSR.W	CyclePictures
FadeDone:
	RTS
FadeFlags:
	DC.W	$0200
FadeStars:
	LEA	CopperProgram+$c2,A0
	LEA	StarPalette,A1
	MOVE.W	#$0002,D7
	MOVE.W	#$0028,D6
	BSR.W	FadeInPalette
	BTST	#0,FadeFlags
	BEQ.W	FadeStarsDone
	BCLR	#0,FadeFlags
	BCLR	#1,FadeFlags
	BSET	#2,FadeFlags
FadeStarsDone:
	RTS
StarPalette:
	DC.L	$03330666
	DC.W	$0aaa
FadeSprites:
	LEA	CopperProgram+$42,A0
	LEA	SpritePalette,A1
	MOVE.W	#$000b,D7
	MOVE.W	#$0028,D6
	BSR.W	FadeInPalette
	CMPI.W	#$0002,FadeStep
	BNE.S	SpriteFadeCheck
	MOVE.W	#$0064,CopperProgram+$ce
SpriteFadeCheck:
	BTST	#0,FadeFlags
	BEQ.W	FadeSpritesDone
	BCLR	#0,FadeFlags
	BCLR	#2,FadeFlags
	BSET	#3,FadeFlags
FadeSpritesDone:
	RTS
SpritePalette:
	DC.L	$0fff0007,$000e0fff,$0007000e,$0fff0007
	DC.L	$000e0fff,$0007000e
CyclePictures:
	LEA	CopperProgram+$72,A0
	LEA	PicturePalette,A1
	MOVE.W	#$0007,D7
	ADDQ.W	#1,PictureFrame
	CMPI.W	#$013f,PictureFrame
	BHI.S	Stage_0041
	CMPI.W	#$0001,PictureFrame
	BNE.W	Stage_0040
	BCLR	#0,FadeFlags
	MOVE.L	#Screen1,D0
	BSR.W	SetPicturePointers
Stage_0040:
	BTST	#0,FadeFlags
	BNE.W	Stage_004C
	BSR.W	Stage_004D
	RTS
Stage_0041:
	CMPI.W	#$027f,PictureFrame
	BHI.S	Stage_0043
	CMPI.W	#$0140,PictureFrame
	BNE.W	Stage_0042
	BCLR	#0,FadeFlags
Stage_0042:
	BTST	#0,FadeFlags
	BNE.W	Stage_004C
	BSR.W	Stage_004F
	RTS
Stage_0043:
	CMPI.W	#$03bf,PictureFrame
	BHI.S	Stage_0045
	CMPI.W	#$0280,PictureFrame
	BNE.W	Stage_0044
	BCLR	#0,FadeFlags
	MOVE.L	#Screen2,D0
	BSR.W	SetPicturePointers
Stage_0044:
	BTST	#0,FadeFlags
	BNE.W	Stage_004C
	BSR.W	Stage_004D
	RTS
Stage_0045:
	CMPI.W	#$04ff,PictureFrame
	BHI.S	Stage_0047
	CMPI.W	#$03c0,PictureFrame
	BNE.W	Stage_0046
	BCLR	#0,FadeFlags
Stage_0046:
	BTST	#0,FadeFlags
	BNE.S	Stage_004C
	BSR.W	Stage_004F
	RTS
Stage_0047:
	CMPI.W	#$063f,PictureFrame
	BHI.S	Stage_0049
	CMPI.W	#$0500,PictureFrame
	BNE.W	Stage_0048
	BCLR	#0,FadeFlags
	MOVE.L	#Screen3,D0
	BSR.W	SetPicturePointers
Stage_0048:
	BTST	#0,FadeFlags
	BNE.S	Stage_004C
	BSR.S	Stage_004D
	RTS
Stage_0049:
	CMPI.W	#$077f,PictureFrame
	BHI.S	Stage_004B
	CMPI.W	#$0640,PictureFrame
	BNE.W	Stage_004A
	BCLR	#0,FadeFlags
Stage_004A:
	BTST	#0,FadeFlags
	BNE.S	Stage_004C
	BSR.S	Stage_004F
	RTS
Stage_004B:
	BCLR	#0,FadeFlags
	CLR.W	PictureFrame
Stage_004C:
	RTS
Stage_004D:
	MOVE.W	#$000a,D6
	BSR.S	FadeInPalette
	CMPI.W	#$0002,FadeStep
	BNE.S	Stage_004E
	MOVE.W	#$0020,CopperProgram+$ce
Stage_004E:
	RTS
Stage_004F:
	MOVE.W	#$0006,D6
	BSR.W	FadeOutPalette
	CMPI.W	#$000c,FadeStep
	BNE.S	Stage_004E
	MOVE.W	#$0064,CopperProgram+$ce
	RTS
PictureFrame:
	DS.W	1
PicturePalette:
	DC.W	$000,$324,$535,$756,$977,$b99,$dba,$fec ; image palette
FadeInPalette:
	SUBQ.W	#1,FadeDelay
	BNE.W	Stage_0056
	MOVE.W	D6,FadeDelay
Stage_0053:
	MOVE.W	#$0001,D3
	MOVE.W	#$0002,D2
	MOVE.W	(A0),D0
	MOVE.W	(A1),D4
Stage_0054:
	MOVE.W	D0,D1
	MOVE.W	D4,D5
	ANDI.W	#$000f,D1
	ANDI.W	#$000f,D5
	CMP.W	D1,D5
	BEQ.S	Stage_0055
	ADD.W	D3,(A0)
Stage_0055:
	LSR.W	#4,D0
	LSR.W	#4,D4
	LSL.W	#4,D3
	DBF	D2,Stage_0054
	LEA	2(A1),A1
	LEA	4(A0),A0
	DBF	D7,Stage_0053
	ADDQ.W	#1,FadeStep
	CMPI.W	#$0010,FadeStep
	BNE.S	Stage_0056
	CLR.W	FadeStep
	BSET	#0,FadeFlags
Stage_0056:
	RTS
FadeStep:
	DS.W	1
FadeDelay:
	DC.W	$0001
FadeOutPalette:
	SUBQ.W	#1,FadeDelay
	BNE.W	Stage_0056
	MOVE.W	D6,FadeDelay
Stage_005A:
	MOVE.W	#$0001,D3
	MOVE.W	#$0002,D2
	MOVE.W	(A0),D0
Stage_005B:
	MOVE.W	D0,D1
	ANDI.W	#$000f,D1
	BEQ.S	Stage_005C
	SUB.W	D3,(A0)
Stage_005C:
	LSR.W	#4,D0
	LSR.W	#4,D4
	LSL.W	#4,D3
	DBF	D2,Stage_005B
	LEA	4(A0),A0
	DBF	D7,Stage_005A
	ADDQ.W	#1,FadeStep
	CMPI.W	#$0010,FadeStep
	BNE.S	Stage_005D
	CLR.W	FadeStep
	BSET	#0,FadeFlags
Stage_005D:
	RTS
