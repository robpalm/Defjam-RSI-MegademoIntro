        include "src/hardware.i"
        section IntroCode,code
        xdef Start
Start:
        movem.l d2-d7/a2-a6,-(sp)
        move.l ExecBase.w,a6
        lea GraphicsName(pc),a1
        moveq #0,d0
        jsr OpenLibrary(a6)
        move.l d0,GraphicsBase
        beq.w NoGraphics
        bsr.w ReservePaula
        tst.l d0
        bne.w AudioBusy
        bsr.w TakePaulaRegisters
        move.b CIAA_PRA,d0
        andi.b #2,d0
        move.b d0,SavedFilter
        move.l GraphicsBase,a6
        jsr OwnBlitter(a6)
        jsr WaitBlit(a6)
        move.w DMACONR,d0
        andi.w #$07ff,d0
        move.w d0,SavedDMA
        move.l GfxView(a6),SavedView
        move.l GfxLOF(a6),SavedLOF
        suba.l a1,a1
        jsr LoadView(a6)
        jsr WaitTOF(a6)
        jsr WaitTOF(a6)
        move.l ExecBase.w,a6
        jsr Forbid(a6)
        move.w #$01e0,DMACON
        bsr.w InitEffects
        bsr.w InitCopperPointers
        move.l GraphicsBase,a6
        move.l #CopperProgram,GfxLOF(a6)
        move.l #CopperProgram,COP1LC
        clr.w COPJMP1
        move.w #$83a0,DMACON
        bsr.w EffectLoop
        jsr MusicStop
        move.w #$01ef,DMACON
        btst #1,SavedFilter
        beq.s .filterOn
        bset #1,CIAA_PRA
        bra.s .restore
.filterOn:
        bclr #1,CIAA_PRA
.restore:
        bsr.w RestorePaulaRegisters
        move.l GraphicsBase,a6
        move.l SavedLOF,GfxLOF(a6)
        move.l SavedView,a1
        jsr LoadView(a6)
        move.l GfxCopInit(a6),COP1LC
        move.l GfxCopInit(a6),COP2LC
        clr.w COPJMP1
        move.w #$07ff,DMACON
        move.w SavedDMA,d0
        ori.w #$8000,d0
        move.w d0,DMACON
        move.l ExecBase.w,a6
        jsr Permit(a6)
        move.l GraphicsBase,a6
        jsr WaitTOF(a6)
        jsr WaitTOF(a6)
        jsr DisownBlitter(a6)
        bsr.w ReleasePaula
        moveq #0,d7
        bra.s Finish
AudioBusy:
        moveq #24,d7
Finish:
        move.l GraphicsBase,a1
        move.l ExecBase.w,a6
        jsr CloseLibrary(a6)
        move.l d7,d0
        bra.s ReturnDOS
NoGraphics:
        moveq #20,d0
ReturnDOS:
        movem.l (sp)+,d2-d7/a2-a6
        rts

InitCopperPointers:
        lea CopperProgram+2,a0
        move.l #SpriteData,d0
        moveq #7,d2
.sprite:
        move.l d0,d1
        swap d1
        move.w d1,(a0)
        move.w d0,4(a0)
        addi.l #$114,d0
        addq.l #8,a0
        dbra d2,.sprite
        move.l #Screen1,d0
        bsr.w SetPicturePointers
        move.l #StarPlane1,d0
        lea CopperProgram+$b2,a0
        move.l d0,d1
        swap d1
        move.w d1,(a0)
        move.w d0,4(a0)
        addi.l #$2800,d0
        move.l d0,d1
        swap d1
        move.w d1,8(a0)
        move.w d0,12(a0)
        rts

GraphicsName: dc.b "graphics.library",0
        even
        include "src/effects.s"
        include "src/audio-device.s"
        include "src/music.s"

        section IntroAssets,data
Picture1: incbin "assets/display/picture-1.planes"
Picture2: incbin "assets/display/picture-2.planes"
Picture3: incbin "assets/display/picture-3.planes"
OrbitTableX: incbin "assets/display/orbit-x.bin"
OrbitTableY: incbin "assets/display/orbit-y.bin"

        section IntroWorkspace,bss_c
Screen1: ds.b $8000
Screen2: ds.b $8000
Screen3: ds.b $8000
StarXYZ: ds.b $1a4
StarXY: ds.b $118
StarOldPixels: ds.b $118
StarColor: ds.b $c2c
StarPlane1: ds.b $2800
StarPlane2: ds.b $2800
WorkspaceEnd:
SpriteData: ds.b $8a0
SpriteUnsorted: ds.b $80
SpriteSorted: ds.b $82
CopperProgram: ds.b $100

        section IntroState,bss
GraphicsBase: ds.l 1
SavedView: ds.l 1
SavedLOF: ds.l 1
SavedDMA: ds.w 1
SavedPaulaIRQ: ds.w 1
SavedModulation: ds.w 1
SavedFilter: ds.b 1
        even
AudioPort: ds.b 34
AudioIO: ds.b 68
