
;----------------------------------------------------------------------------------------
;	lea	(Max_speed).w,a4


        tst.w	Debug_placement_mode.w	; is debug mode being used?
	beq.w	Obj01_Normal
	move.l  mappings(a0),-(sp)
	move.l  #MapRUnc_Sonic,SonicDPlcSetsAddresses.w
	tst.l   (sp)
	beq.s   .Return
        tst.b   Debug_Out.w
        beq.s   .BranchToDebugOnFirstTime	; if not, branch
	move.l  #SonicTestingSprites,(a0)
	move.w #1,UpdateDPLCFlags.w
        clr.b   DPLCFlagResett.w
        clr.w   mapping_frame(a0)
        clr.w  CharactersAnimBuffer.w
        lea      CharactersAnimBuffer.w,a1
        clr.w    V_SonicanimFrame(a1)
	bsr.s   DisplaySonicAndHisPLC
	move.l  (sp)+,mappings(a0)

	subq.w  #4,sp
 .Return:
        addq.w  #4,sp
	rts
; how this works :
; Enter debug mode
; enter it again
; you will enter sprite cycle mode
;  if you press C you will go to debug mode and then normal sonic mode if you enter   again you will be back to sprite cycle mode
; press A for fast cycle
; press B ForCycling back
; ;Press A and B to Cycle back and fast
; do nothing it will cycle along and slowly
 .BranchToDebugOnFirstTime:
        addq.w  #4,sp
	jmp	DebugMode.l
SonicSpriteListLength = (UncFileAddresses_End-UncFileAddresses)-$E
SonicSpriteSizeTable = $E ; $E persprite
SpriteLastEntry = SonicSpriteListLength/SonicSpriteSizeTable
SonicTestingSprites:
          btst	#button_A,Ctrl_1_Held.w	; is button A held ?
	  beq.s	+
	  ; for faster animation
	  subq.b  #1,anim_frame_timer(a0)
	  bpl.s   DisplaySonicAndHisPLC
	  move.b  #$F0,anim_frame_timer(a0)
	  move.w #1,UpdateDPLCFlags.w
          clr.b   DPLCFlagResett.w
          clr.w   mapping_frame(a0)
	  bra.s   AnimateSonicAndCheckDebug

+
	  subq.w  #1,anim_frame_timer(a0)
	  bpl.s   DisplaySonicAndHisPLC
	  move.w  #$F0,anim_frame_timer(a0)
          move.w #1,UpdateDPLCFlags.w
          clr.b   DPLCFlagResett.w
          clr.w   mapping_frame(a0)
AnimateSonicAndCheckDebug:
	  lea      CharactersAnimBuffer.w,a1
	  cmpi.w  #SonicSpriteSizeTable*SpriteLastEntry,(a1)
	  beq.s   SonicReSetDMA
	  bhs.s   SonicReSetDMA

          btst	#button_B,Ctrl_1_Held.w	; is button B held ?
	  beq.s	+     ; if it isnt held keep adding
	  subi.w  #SonicSpriteSizeTable,(a1)  ; cycle back
	  beq.s   +    ; if we reach 0 or negative then dont let player cycle back
          bra.s  DisplaySonicAndHisPLC
+
	  addi.w  #SonicSpriteSizeTable,(a1)

 DisplaySonicAndHisPLC:

          btst	#button_C,Ctrl_1_Press.w	; is button C pressed?
	  beq.s	+
	  clr.b  Debug_Out.w      ; clear being out and go to debug mode
	  clr.w  CharactersAnimBuffer.w
	  move.w #1,UpdateDPLCFlags.w
          clr.b   DPLCFlagResett.w
          clr.w   mapping_frame(a0)
	  move.l #Obj01,(a0) ; return into being a sonic object :>
+          		           	; if not, branch

          jmp	Sonic_Load_PLC.l
          
SonicReSetDMA:
          move.w  #$0,(a1)
          bra.s  DisplaySonicAndHisPLC
; ---------------------------------------------------------------------------
; loc_19F5C:
Obj01_Normal:
  ;  jsr     RoutineGradualShade 
	moveq	#0,d0
	move.b	routine(a0),d0
	move.w	Obj01_Index(pc,d0.w),d0
	jmp  	Obj01_Index(pc,d0.w)
    
	

; ===========================================================================
; off_19F6A: Obj01_States:
Obj01_Index:	offsetTable
		offsetTableEntry.w Obj01_Init		;  0
		offsetTableEntry.w Obj01_Control	;  2
		offsetTableEntry.w Obj01_Hurt		;  4
		offsetTableEntry.w Obj01_Dead		;  6
		offsetTableEntry.w Obj01_Gone		;  8
		offsetTableEntry.w Obj01_Respawning	; $A
; ===========================================================================
; loc_19F76: Obj_01_Sub_0: Obj01_Main:
Obj01_Init:


        ;move.b  #1,SonicRetainAniDataFlag(a0) ; dont retain data

	addq.b	#2,routine(a0)	; => Obj01_Control
	move.b	#$13,y_radius(a0) ; this sets Sonic's collision height (2*pixels)
	move.b	#9,x_radius(a0)
	move.b	#$13,default_y_radius(a0)
	move.b	#9,default_x_radius(a0)
	clr.b   status(a0)
	clr.b   DPLCFlagResett.w
	         ; blue     ; green    ; red , color id 
	move.w  #($100*$8)+($10*$6)+$E,Normal_palette+$A.w ; change eye color to desiered one 
	 
	movem.w Normal_palette+$4.w,d0-d3 ; memorize 6 bytes  start pallete from shade light blue in pal line 1
	
	movem.w d0-d3,SonicOriginalPallete.w
	
	;tst.w   ObjPosEditorMode.w
	;beq.s   .NotInGameEditor
	;move.l  #PlayerObjPlacer,(a0)
	;move.w  #$14,Obj_placement_routine.w
; .NotInGameEditor:
        move.l  #MapRUnc_Sonic,SonicDPlcSetsAddresses.w
        move.l  #ArtUnc_Sonic,SonicDplcSetsArtAddr.w
        clr.b   (Debug_Out).w
        move.l	#Mapunc_Sonic,mappings(a0) ; trs2 style mappings
;	tst.w	(Play_Style).w	; is the flag set to  'trs2 '?
;	beq.s	+			; if not, branch
;	move.l	#Mapunc_Sonic2,mappings(a0) ; extension
;+
	;move.w	#$100,priority(a0)

        MacroSetDisplayOb $4,$100 ; player draw format



	move.w	#$18,Pwdith_pixels(a0)
	move.w	#($18*$2),Pheight_pixels(a0)  ;(224) = e0 in hex
	move.b	#4,render_flags(a0)
	move.b	#0,character_id(a0)
	move.w	#$700,(Sonic_top_speed).w	; set Sonic's top speed
	move.w	#$C,(Sonic_acceleration).w	; set Sonic's acceleration
	move.w	#$80,(Sonic_deceleration).w	; set Sonic's deceleration
	move.w   #1,UpdateDPLCFlags.w  ; init DMA trigger

	tst.b	(Last_star_pole_hit).w
	bne.s	Obj01_Init_Continued
	; only happens when not starting at a checkpoint:
	move.w	#make_art_tile(ArtTile_ArtUnc_Sonic,0,0),art_tile(a0)
	jsr	Adjust2PArtPointer
	move.b	#$C,top_solid_bit(a0)
	move.b	#$D,lrb_solid_bit(a0)
	move.w	x_pos(a0),(Saved_x_pos).w
	move.w	y_pos(a0),(Saved_y_pos).w
	move.w	art_tile(a0),(Saved_art_tile).w
	move.w	top_solid_bit(a0),(Saved_Solid_bits).w
	tst.b   (Debug_Out).w
	bne.s   Give_Spring
	bra.w   Obj01_Init_Continued
Give_Spring:
	jsr	SingleObjLoad
	bne.s	Obj01_Init_Continued
        move.l	#Obj_Spring_Moto_child,(a1)
        move.b  #2,subtype(a1)    ;turn yellow if no subtyoe then it will be red
	move.w	x_pos(a0),x_pos(a1)
	move.w	y_pos(a0),y_pos(a1)
	move.b  status(a0), status(a1)
	move.w	a0,parent2(a1)

Obj01_Init_Continued:
	move.b	#0,flips_remaining(a0)
	move.b	#4,flip_speed(a0)
	move.b	#0,(Super_Sonic_flag).w
	move.b	#$1E,air_left(a0)
	subi.w	#$20,x_pos(a0)
	addi.w	#4,y_pos(a0)
	move.w	#0,(Sonic_Pos_Record_Index).w

	move.w	#$3F,d2
-	bsr.w	Sonic_RecordPos
	subq.w	#4,a1
	move.l	#0,(a1)
	dbf	d2,-

	addi.w	#$20,x_pos(a0)
	subi.w	#4,y_pos(a0)

; ---------------------------------------------------------------------------
; Normal state for Sonic
; ---------------------------------------------------------------------------
; loc_1A030: Obj_01_Sub_2:
Obj01_Control:
	tst.w	(Debug_mode_flag).w	; is debug cheat enabled?
	beq.s	+			; if not, branch
	btst	#button_B,(Ctrl_1_Press).w	; is button B pressed?
	beq.s	+			; if not, branch
	move.w	#1,(Debug_placement_mode).w	; change Sonic into a ring/item
	clr.b	(Control_Locked).w		; unlock control
	rts
; -----------------------------------------------------------------------
+	tst.b	(Control_Locked).w	; are controls locked?
	bne.s	+			; if yes, branch
	move.w	(Ctrl_1).w,(Ctrl_1_Logical).w	; copy new held buttons, to enable joypad control
+
	btst	#0,obj_control(a0)	; is Sonic interacting with another object that holds him in place or controls his movement somehow?
	bne.s	+			; if yes, branch to skip Sonic's control
	moveq	#0,d0
	move.b	status(a0),d0
	andi.w	#6,d0	; %0000 %0110
	move.w	Obj01_Modes(pc,d0.w),d1
	jsr	Obj01_Modes(pc,d1.w)	; run Sonic's movement control code
+
	cmpi.w	#-$100,(Camera_Min_Y_pos).w	; is vertical wrapping enabled?
	bne.s	+				; if not, branch
	move.w	(Screen_Y_wrap_value).w,d0
	and.w	d0,y_pos(a0)			; perform wrapping of Sonic's y position
+

;	bsr.w	Sonic_Super
	bsr.w	Sonic_RecordPos
	bsr.w	Sonic_Water
;	bsr.w Release
	move.b	(Primary_Angle).w,next_tilt(a0)
	move.b	(Secondary_Angle).w,tilt(a0)
	tst.b	(WindTunnel_flag).w
	beq.s	+
	tst.b	anim(a0)
	bne.s	+
	move.b	next_anim(a0),anim(a0)
+
	tst.b	obj_control(a0)
	bmi.s	+


	jsr	(TouchResponse).l

+
			; if not, branch


    
	bra.s	Sonic_Display

; ===========================================================================
; secondary states under state Obj01_Control
; off_1A0BE:
Obj01_Modes:	offsetTable
		offsetTableEntry.w Obj01_MdNormal	; 0 - not airborne or rolling
		offsetTableEntry.w Obj01_MdAir			; 2 - airborne
		offsetTableEntry.w Obj01_MdRoll			; 4 - rolling
		offsetTableEntry.w Obj01_MdJump			; 6 - jumping
; ===========================================================================

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1A0C6:
Sonic_Display:
    


	move.b	invulnerable_time(a0),d0
	beq.s	Obj01_Display
	subq.b	#1,invulnerable_time(a0)
	lsr.w	#3,d0
	bcc.s	Obj01_ChkInvin
; loc_1A0D4:
Obj01_Display:

        tst.b   SonicNoDisplay.w ;this should resolve the bug temporarly
        bne.s   Obj01_ChkInvin
        moveq   #0,d0

	bsr.w	Sonic_Animate
	bsr.w	Sonic_Load_PLC

; loc_1A0DA:
Obj01_ChkInvin:		; Checks if invincibility has expired and disables it if it has.
	btst	#status_sec_isInvincible,status_secondary(a0)
	beq.s	Obj01_ChkShoes
	tst.b	invincibility_timer(a0)
	beq.s	Obj01_ChkShoes	; If there wasn't any time left, that means we're in Super/Hyper mode
	move.b	(Timer_frames+1).w,d0
	andi.b	#7,d0
	bne.s	Obj01_ChkShoes
	subq.b	#1,invincibility_time(a0)
	bne.s	Obj01_ChkShoes
	tst.b	(Current_Boss_ID).w	; Don't change music if in a boss fight
	bne.s	Obj01_RmvInvin
	cmpi.b	#$C,air_left(a0)	; Don't change music if drowning
	blo.s	Obj01_RmvInvin

	;move.w	(Level_Music).w,d0
;	jsr	(PlayMusic).l
    jsr     PlayGameMusic
;loc_1A106:
Obj01_RmvInvin:
	bclr	#status_sec_isInvincible,status_secondary(a0)
; loc_1A10C:
Obj01_ChkShoes:		; Checks if Speed Shoes have expired and disables them if they have.
	btst	#status_sec_hasSpeedShoes,status_secondary(a0)	; does Sonic have speed shoes?
	beq.s	Obj01_ChkHighJump				; if so, branch
	tst.b	speed_shoes_timer(a0)
	beq.s	Obj01_ChkHighJump
	move.b	(Timer_frames+1).w,d0
	andi.b	#7,d0
	bne.s	Obj01_ChkHighJump
	subq.b	#1,speedshoes_time(a0)
	bne.s	Obj01_ChkHighJump
	move.w	#$700,(Sonic_top_speed).w	; set Sonic's top speed
	move.w	#$C,(Sonic_acceleration).w	; set Sonic's acceleration
	move.w	#$80,(Sonic_deceleration).w	; set Sonic's deceleration
	tst.b   invincibility_time(a0) 
	bne.s   .DoNotOverride
	jsr     PlayGameMusic
 .DoNotOverride:	
	
	tst.b	(Super_Sonic_flag).w
	beq.s	Obj01_RmvSpeed
	move.w	#$A00,(Sonic_top_speed).w
	move.w	#$30,(Sonic_acceleration).w
	move.w	#$100,(Sonic_deceleration).w
; loc_1A14A:
Obj01_RmvSpeed:
	bclr	#status_sec_hasSpeedShoes,status_secondary(a0)
	rts
;	move.w	#MusID_SlowDown,d0	; Slow down tempo
;	jmp	(PlayMusic).l
; ---------------------------------------------------------------------------

Obj01_ChkHighJump:	; Checks if High Jump has expired and diasbles it if it has.
        btst    #3,status_secondary(a0)
        beq.s	Obj01_ExitChk
	tst.w	high_jump(a0)
	beq.s	Obj01_ExitChk
	subq.w	#1,high_jump(a0)
	bne.s	Obj01_ExitChk
	move.w  #$680,d2
	tst.b   (Super_Sonic_flag).w
	beq.s   Obj01_RmvHiJump
	move.w  #$800,d2
        rts
Obj01_RmvHiJump:
	bclr    #3,status_secondary(a0)
; ---------------------------------------------------------------------------
; return_1A15A:
Obj01_ExitChk:
	rts
; End of subroutine Sonic_Display

; ---------------------------------------------------------------------------
; Subroutine to record Sonic's previous positions for invincibility stars
; and input/status flags for Tails' AI to follow
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1A15C:
Sonic_RecordPos:
	move.w	(Sonic_Pos_Record_Index).w,d0
	lea	(Sonic_Pos_Record_Buf).w,a1
	lea	(a1,d0.w),a1
	move.w	x_pos(a0),(a1)+
	move.w	y_pos(a0),(a1)+
	addq.b	#4,(Sonic_Pos_Record_Index+1).w
	lea	(Sonic_Stat_Record_Buf).w,a1
	lea	(a1,d0.w),a1
	move.w	(Ctrl_1_Logical).w,(a1)+
	move.w	status(a0),(a1)+

	rts
; End of subroutine Sonic_RecordPos

; ---------------------------------------------------------------------------
; Subroutine for Sonic when he's underwater
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1A186:
Sonic_Water:
	tst.b	(Water_flag).w	; does level have water?
	bne.s	Obj01_InWater	; if yes, branch

return_1A18C:
	rts
; ---------------------------------------------------------------------------
; loc_1A18E:
Obj01_InWater:
	move.w	(Water_Level_1).w,d0
	cmp.w	y_pos(a0),d0	; is Sonic above the water?
	bge.w	Obj01_OutWater	; if yes, branch
    
	bset	#6,status(a0)	; set underwater flag
	bne.s	return_1A18C	; if already underwater, branch
    clr.b   FlagOriYm2612.w ; saves ym 
	movea.l	a0,a1
	jsr	ResumeMusic
	



    move.L	#Obj0A,(Sonic_BreathingBubbles).w ; load Obj0A (tail's breathing bubbles) at $FFFFD0C0
	move.b	#$81,(Sonic_BreathingBubbles+subtype).w
	move.l	a0,(Sonic_BreathingBubbles+$40).w ; set its parent to be this (obj0A uses $3C instead of $3E for some reason)


	move.w	#$580,(Sonic_top_speed).w
	move.w	#$8,(Sonic_acceleration).w
	move.w	#$80,(Sonic_deceleration).w

    tst.b	object_control(a0)
	bne.s	return_1A18C
	asr.w	x_vel(a0)
	asr.w	y_vel(a0)	; memory operands can only be shifted one bit at a time
	asr.w	y_vel(a0)
	beq.s	return_1A18C
	move.w	#$100,(Sonic_Dust+anim).w	; splash animation
	PlaySfxSpecial  sfx_Splash

	rts
; ---------------------------------------------------------------------------
; loc_1A1FE:
Obj01_OutWater:
    
	bclr	#6,status(a0) ; unset underwater flag
	beq.w	return_1A18C ; if already above water, branch
    

    move.b  #-$1,FlagOriYm2612.w 
	
	movea.l	a0,a1
	jsr	ResumeMusic
	;command	Mus_OutWater
        move.w	#$700,(Sonic_top_speed).w
	move.w	#$C,(Sonic_acceleration).w
	move.w	#$80,(Sonic_deceleration).w
;	tst.b	(Super_Sonic_flag).w
;	beq.s	+
;	move.w	#$A00,(Sonic_top_speed).w
;	move.w	#$30,(Sonic_acceleration).w
;	move.w	#$100,(Sonic_deceleration).w
+
	cmpi.b	#4,routine(a0)	; is Sonic falling back from getting hurt?
	beq.s	+		; if yes, branch
	tst.b	object_control(a0)
	bne.s	+
	move.w	y_vel(a0),d0
	cmpi.w	#-$400,d0
	blt.s	+
	asl	y_vel(a0)
+
       	cmpi.b	#$1C,anim(a0)	; is Sonic in his 'blank' animation
	beq.w	return_1A18C	; if so, branch
	tst.w	y_vel(a0)
	beq.w	return_1A18C
	move.w	#$100,(Sonic_Dust+anim).w	; splash animation
	movea.l	a0,a1
	jsr	ResumeMusic
	cmpi.w	#-$1000,y_vel(a0)
	bgt.s	+
	move.w	#-$1000,y_vel(a0)	; limit upward y velocity exiting the water
+
	PlaySfxSpecial  sfx_Splash
	
	rts
; End of subroutine Sonic_Water

; ===========================================================================
; ---------------------------------------------------------------------------
; Start of subroutine Obj01_MdNormal
; Called if Sonic is neither airborne nor rolling this frame
; ---------------------------------------------------------------------------
; loc_1A26E:

; ---------------------------------------------------------------------------
; loc_1A2B8:
Obj01_MdNormal:
	bsr.w	Sonic_CheckSpindash
	;bsr.w	Sonic_SuperPeelout
	bsr.w	Sonic_Jump
	bsr.w	Sonic_SlopeResist
	bsr.w	Sonic_Move
	bsr.w	Sonic_Roll
	bsr.w	Sonic_LevelBound
;	bsr.w   Sonic_DropDash
	;bsr.w Release

	jsr	(ObjectMove).l
	jsr	AnglePos
	bsr.w	Sonic_SlopeRepel

return_1A2DE:
	rts
; End of subroutine Obj01_MdNormal
; ===========================================================================
; Start of subroutine Obj01_MdAir
; Called if Sonic is airborne, but not in a ball (thus, probably not jumping)
; loc_1A2E0: Obj01_MdJump
Obj01_MdAir:
      ;  bsr.w   Sonic_AirRoll
        ;bsr.w   SonicDropDash
	bsr.w	Sonic_JumpHeight
	;bsr.w   Sonic_DropDash
	;bsr.w Release
	bsr.w	Sonic_ChgJumpDir
	bsr.w	Sonic_LevelBound
	jsr	(ObjectMoveAndFall).l
	btst	#6,status(a0)	; is Sonic underwater?
	beq.s	+		; if not, branch
	subi.w	#$28,y_vel(a0)	; reduce gravity by $28 ($38-$28=$10)
+
	bsr.w	Sonic_JumpAngle
	bsr.w	Sonic_DoLevelCollision

	rts
; End of subroutine Obj01_MdAir
; ===========================================================================
; Start of subroutine Obj01_MdRoll
; Called if Sonic is in a ball, but not airborne (thus, probably rolling)
; loc_1A30A:
Obj01_MdRoll:
	tst.b	pinball_mode(a0)
	bne.s	+
	bsr.w	Sonic_Jump
+
	bsr.w	Sonic_RollRepel
	bsr.w	Sonic_RollSpeed
	bsr.w	Sonic_LevelBound
	jsr	(ObjectMove).l
	jsr	AnglePos
	bsr.w	Sonic_SlopeRepel

	rts
; End of subroutine Obj01_MdRoll
; ===========================================================================
; Start of subroutine Obj01_MdJump
; Called if Sonic is in a ball and airborne (he could be jumping but not necessarily)
; Notes: This is identical to Obj01_MdAir, at least at this outer level.
;        Why they gave it a separate copy of the code, I don't know.
; loc_1A330: Obj01_MdJump2:
Obj01_MdJump:
	bsr.w	Sonic_JumpHeight
	bsr.w	Sonic_ChgJumpDir
	bsr.w	Sonic_LevelBound
	jsr	(ObjectMoveAndFall).l
	btst	#6,status(a0)	; is Sonic underwater?
	beq.s	+		; if not, branch
	subi.w	#$28,y_vel(a0)	; reduce gravity by $28 ($38-$28=$10)
+
	bsr.w	Sonic_JumpAngle
	bsr.w	Sonic_DoLevelCollision
	rts
; End of subroutine Obj01_MdJump

; ---------------------------------------------------------------------------
; Subroutine to make Sonic walk/run
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1A35A:
Sonic_Move:
       	move.w	(Sonic_top_speed).w,d6
	move.w	(Sonic_acceleration).w,d5
	move.w	(Sonic_deceleration).w,d4
Object_test_slope_resist:
     	tst.b	status_secondary(a0)	; is bit 7 set? (Infinite inertia)
		bmi.w	loc_11332		; if so, branch
		tst.b	move_lock(a0)
		bne.w	loc_112EA
		btst	#button_left,(Ctrl_1_logical).w	; is left being pressed?
		beq.s	Sonic_NotLeft			; if not, branch
		bsr.w	sub_113F6

Sonic_NotLeft:
		btst	#button_right,(Ctrl_1_logical).w	; is right being pressed?
		beq.s	Sonic_NotRight				; if not, branch
		bsr.w	sub_11482

Sonic_NotRight:
		move.b	angle(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0		; is Sonic on a slope?
		bne.w	loc_112EA	; if yes, branch
		tst.w	ground_vel(a0)	; is Sonic moving?
		bne.w	loc_112EA	; if yes, branch
		bclr	#Status_Push,status(a0)
		move.b	#5,anim(a0)	; use standing animation
		btst	#Status_OnObj,status(a0)
		beq.w	Sonic_Balance
		movea.w	interact(a0),a1	; load interacting object's RAM space
		tst.b	status(a1)	; is status bit 7 set? (unused?)
		bmi.w	loc_11276	; if so, branch

		; Calculations to determine where on the object Sonic is, and make him balance accordingly
		moveq	#0,d1			; Clear d1
		move.b	width_pixels(a1),d1	; Load interacting object's width into d1
		move.w	d1,d2			; Move to d2 for seperate calculations
		add.w	d2,d2			; Double object width, converting it to X pos' units of measurement
		subq.w	#2,d2			; Subtract 2: This is the margin for 'on edge'
		add.w	x_pos(a0),d1		; Add Sonic's X position to object width
		sub.w	x_pos(a1),d1		; Subtract object's X position from width+Sonic's X pos, giving you Sonic's distance from left edge of object
		tst.b	(Super_Sonic_flag).w	; is Sonic Super/Hyper?
		bne.w	SuperSonic_Balance		; if so, branch
		cmpi.w	#2,d1		; is Sonic within two units of object's left edge?
		blt.s	Sonic_BalanceOnObjLeft	; if so, branch
		cmp.w	d2,d1
		bge.s	Sonic_BalanceOnObjRight	; if Sonic is within two units of object's right edge, branch (Realistically, it checks this, and BEYOND the right edge of the object)
		bra.w	loc_11276	; if Sonic is more than 2 units from both edges, branch
; ---------------------------------------------------------------------------

SuperSonic_Balance:
		cmpi.w	#2,d1		; is Sonic within two units of object's left edge?
		blt.w	loc_11268	; if so, branch
		cmp.w	d2,d1
		bge.w	loc_11258	; if Sonic is within two units of object's right edge, branch (Realistically, it checks this, and BEYOND the right edge of the object)
		bra.w	loc_11276	; if Sonic is more than 2 units from both edges, branch
; ---------------------------------------------------------------------------
; balancing checks for when you're on the right edge of an object

Sonic_BalanceOnObjRight:
		btst	#Status_Facing,status(a0)	; is Sonic facing right?
		bne.s	loc_11128			; if so, branch
		move.b	#6,anim(a0)	; Balance animation 1
		addq.w	#6,d2		; extend balance range
		cmp.w	d2,d1		; is Sonic within (two units before and) four units past the right edge?
		blt.w	loc_112EA	; if so branch
		move.b	#$C,anim(a0)	; if REALLY close to the edge, use different animation (Balance animation 2)
		bra.w	loc_112EA

loc_11128:
		; Somewhat dummied out/redundant code from Sonic 2
		; Originally, Sonic displayed different animations for each direction faced
		; But now, Sonic uses only the one set of animations no matter what, making the check pointless, and the code redundant
		bclr	#Status_Facing,status(a0)
		move.b	#6,anim(a0)	; Balance animation 1
		addq.w	#6,d2		; extend balance range
		cmp.w	d2,d1		; is Sonic within (two units before and) four units past the right edge?
		blt.w	loc_112EA	; if so branch
		move.b	#$C,anim(a0)	; if REALLY close to the edge, use different animation (Balance animation 2)
		bra.w	loc_112EA
; ---------------------------------------------------------------------------

Sonic_BalanceOnObjLeft:
		btst	#Status_Facing,status(a0)	; is Sonic facing right?
		beq.s	loc_11166
		move.b	#6,anim(a0)	; Balance animation 1
		cmpi.w	#-4,d1		; is Sonic within (two units before and) four units past the left edge?
		bge.w	loc_112EA	; if so branch (instruction signed to match)
		move.b	#$C,anim(a0)	; if REALLY close to the edge, use different animation (Balance animation 2)
		bra.w	loc_112EA

loc_11166:
		; Somewhat dummied out/redundant code from Sonic 2
		; Originally, Sonic displayed different animations for each direction faced
		; But now, Sonic uses only the one set of animations no matter what, making the check pointless, and the code redundant
		bset	#Status_Facing,status(a0)	; is Sonic facing right?
		move.b	#6,anim(a0)	; Balance animation 1
		cmpi.w	#-4,d1		; is Sonic within (two units before and) four units past the left edge?
		bge.w	loc_112EA	; if so branch (instruction signed to match)
		move.b	#$C,anim(a0)	; if REALLY close to the edge, use different animation (Balance animation 2)
		bra.w	loc_112EA
; ---------------------------------------------------------------------------
; balancing checks for when you're on the edge of part of the level

Sonic_Balance:
		move.w	x_pos(a0),d3
		jsr	ChooseChkFloorEdge
		cmpi.w	#$C,d1
		blt.w	loc_11276
		tst.b	(Super_Sonic_flag).w	; is Sonic Super/Hyper?
		bne.w	loc_11250			; if so, branch
		cmpi.b	#3,next_tilt(a0)
		bne.s	loc_111F6
		btst	#Status_Facing,status(a0)
		bne.s	loc_111CE
		move.b	#6,anim(a0)
		move.w	x_pos(a0),d3
		subq.w	#6,d3
		jsr	ChooseChkFloorEdge
		cmpi.w	#$C,d1
		blt.w	loc_112EA
		move.b	#$C,anim(a0)
		bra.w	loc_112EA
		; on right edge but facing left:

loc_111CE:
		; Somewhat dummied out/redundant code from Sonic 2
		; Originally, Sonic displayed different animations for each direction faced
		; But now, Sonic uses only the one set of animations no matter what, making the check pointless, and the code redundant
		bclr	#Status_Facing,status(a0)
		move.b	#6,anim(a0)
		move.w	x_pos(a0),d3
		subq.w	#6,d3
		jsr	ChooseChkFloorEdge
		cmpi.w	#$C,d1
		blt.w	loc_112EA
		move.b	#$C,anim(a0)
		bra.w	loc_112EA
; ---------------------------------------------------------------------------

loc_111F6:
		cmpi.b	#3,tilt(a0)
		bne.s	loc_11276
		btst	#Status_Facing,status(a0)
		beq.s	loc_11228
		move.b	#6,anim(a0)
		move.w	x_pos(a0),d3
		addq.w	#6,d3
		jsr	ChooseChkFloorEdge
		cmpi.w	#$C,d1
		blt.w	loc_112EA
		move.b	#$C,anim(a0)
		bra.w	loc_112EA
; ---------------------------------------------------------------------------

loc_11228:
		bset	#0,status(a0)
		move.b	#6,anim(a0)
		move.w	x_pos(a0),d3
		addq.w	#6,d3
		jsr	ChooseChkFloorEdge
		cmpi.w	#$C,d1
		blt.w	loc_112EA
		move.b	#$C,anim(a0)
		bra.w	loc_112EA
; ---------------------------------------------------------------------------

loc_11250:
		cmpi.b	#3,next_tilt(a0)
		bne.s	loc_11260

loc_11258:
		bclr	#0,status(a0)
		bra.s	loc_1126E
; ---------------------------------------------------------------------------

loc_11260:
		cmpi.b	#3,tilt(a0)
		bne.s	loc_11276

loc_11268:
		bset	#0,status(a0)

loc_1126E:
		move.b	#6,anim(a0)
		bra.w	loc_112EA
; ---------------------------------------------------------------------------

loc_11276:
		btst	#1,(Ctrl_1_logical).w
		beq.s	loc_112B0
		move.b	#8,anim(a0)
		addq.b	#1,scroll_delay_counter(a0)
		cmpi.b	#$78,scroll_delay_counter(a0)
		blo.s	loc_112F0
		move.b	#$78,scroll_delay_counter(a0)
	;	tst.b	(Reverse_gravity_flag).w
	;	bne.s	loc_112A6
		cmpi.w	#8,(Camera_Y_pos_bias).w
		beq.s	loc_112FC
		subq.w	#2,(Camera_Y_pos_bias).w
		bra.s	loc_112FC
; ---------------------------------------------------------------------------

;loc_112A6:
;		cmpi.w	#$D8,(Camera_Y_pos_bias).w
;		beq.s	loc_112FC
;		addq.w	#2,(Camera_Y_pos_bias).w
;		bra.s	loc_112FC
; ---------------------------------------------------------------------------

loc_112B0:
		btst	#0,(Ctrl_1_logical).w
		beq.s	loc_112EA
		move.b	#7,anim(a0)
		addq.b	#1,scroll_delay_counter(a0)
		cmpi.b	#$78,scroll_delay_counter(a0)
		blo.s	loc_112F0
		move.b	#$78,scroll_delay_counter(a0)
	;	tst.b	(Reverse_gravity_flag).w
	;	bne.s	loc_112E0
		cmpi.w	#$C8,(Camera_Y_pos_bias).w
		beq.s	loc_112FC
		addq.w	#2,(Camera_Y_pos_bias).w
		bra.s	loc_112FC
; ---------------------------------------------------------------------------

;loc_112E0:
;		cmpi.w	#$18,(Camera_Y_pos_bias).w
;		beq.s	loc_112FC
;		subq.w	#2,(Camera_Y_pos_bias).w
;		bra.s	loc_112FC
; ---------------------------------------------------------------------------

loc_112EA:
		move.b	#0,scroll_delay_counter(a0)

loc_112F0:
		cmpi.w	#$60,(Camera_Y_pos_bias).w
		beq.s	loc_112FC
		bcc.s	loc_112FA
		addq.w	#4,(Camera_Y_pos_bias).w

loc_112FA:
		subq.w	#2,(Camera_Y_pos_bias).w

; ---------------------------------------------------------------------------
; updates Sonic's speed on the ground
; ---------------------------------------------------------------------------
; sub_1A5F8:
loc_112FC:
Obj01_UpdateSpeedOnGround:
	tst.b	(Super_Sonic_flag).w
	beq.w	+
	move.w	#$C,d5
+
	move.b	(Ctrl_1_Held_Logical).w,d0
	andi.b	#button_left_mask|button_right_mask,d0 ; is left/right pressed?
	bne.s	Obj01_Traction	; if yes, branch
	move.w	inertia(a0),d0
	beq.s	Obj01_Traction
	bmi.s	Obj01_SettleLeft

; slow down when facing right and not pressing a direction
; Obj01_SettleRight:
	sub.w	d5,d0
	bcc.s	+
	move.w	#0,d0
+
	move.w	d0,inertia(a0)
	bra.s	Obj01_Traction
; ---------------------------------------------------------------------------
; slow down when facing left and not pressing a direction
; loc_1A624:
Obj01_SettleLeft:
	add.w	d5,d0
	bcc.s	+
	move.w	#0,d0
+
	move.w	d0,inertia(a0)

; increase or decrease speed on the ground
; loc_1A630:
loc_11332:
Obj01_Traction:
	move.b	angle(a0),d0
	jsr	(CalcSine).l
	muls.w	inertia(a0),d1
	asr.l	#8,d1
	move.w	d1,x_vel(a0)
	muls.w	inertia(a0),d0
	asr.l	#8,d0
	move.w	d0,y_vel(a0)

; stops Sonic from running through walls that meet the ground
; loc_1A64E:
Obj01_CheckWallsOnGround:
	move.b	angle(a0),d0
	addi.b	#$40,d0
	bmi.s	return_1A6BE
	move.b	#$40,d1			; Rotate 90 degrees clockwise
	tst.w	inertia(a0)		; Check inertia
	beq.s	return_1A6BE	; If not moving, don't do anything
	bmi.s	+				; If negative, branch
	neg.w	d1				; Otherwise, we want to rotate counterclockwise
+
	move.b	angle(a0),d0
	add.b	d1,d0
	move.w	d0,-(sp)
	jsr	CalcRoomInFront
	move.w	(sp)+,d0
	tst.w	d1
	bpl.s	return_1A6BE
	asl.w	#8,d1
	addi.b	#$20,d0
	andi.b	#$C0,d0
	beq.s	loc_1A6BA
	cmpi.b	#$40,d0
	beq.s	loc_1A6A8
	cmpi.b	#$80,d0
	beq.s	loc_1A6A2
	add.w	d1,x_vel(a0)
	bset	#5,status(a0)
	move.w	#0,inertia(a0)
	rts
; ---------------------------------------------------------------------------
loc_1A6A2:
	sub.w	d1,y_vel(a0)
	rts
; ---------------------------------------------------------------------------
loc_1A6A8:
	sub.w	d1,x_vel(a0)
	bset	#5,status(a0)
	move.w	#0,inertia(a0)
	rts
; ---------------------------------------------------------------------------
loc_1A6BA:
	add.w	d1,y_vel(a0)

return_1A6BE:
	rts
; End of subroutine Sonic_Move


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1A6C0:
sub_113F6:
Sonic_MoveLeft:
	move.w	inertia(a0),d0
	beq.s	+
	bpl.s	Sonic_TurnLeft ; if Sonic is already moving to the right, branch
+
	bset	#0,status(a0)
	bne.s	+
	bclr	#5,status(a0)
	move.b	#AniIDSonAni_Run,next_anim(a0)
+
	sub.w	d5,d0	; add acceleration to the left
	move.w	d6,d1
	neg.w	d1
	cmp.w	d1,d0	; compare new speed with top speed
	bgt.s	+	; if new speed is less than the maximum, branch
	add.w	d5,d0	; remove this frame's acceleration change
	cmp.w	d1,d0	; compare speed with top speed
	ble.s	+	; if speed was already greater than the maximum, branch
	move.w	d1,d0	; limit speed on ground going left
+
	move.w	d0,inertia(a0)
	move.b	#AniIDSonAni_Walk,anim(a0)	; use walking animation
	rts
; ---------------------------------------------------------------------------
; loc_1A6FA:
Sonic_TurnLeft:
	sub.w	d4,d0
	bcc.s	+
	move.w	#-$80,d0
+
	move.w	d0,inertia(a0)
	move.b	angle(a0),d0
	addi.b	#$20,d0
	andi.b	#$C0,d0
	bne.s	return_1A744
	cmpi.w	#$400,d0
	blt.s	return_1A744
	move.b	#AniIDSonAni_Stop,anim(a0)	; use "stopping" animation
	bclr	#0,status(a0)
	PlaySfxSpecial  sfx_Skid
	;move.w	#SndID_Skidding,d0
	;jsr	(PlaySound).l
;	sfx	sfx_Skid
	cmpi.b	#$C,air_left(a0)
	blo.s	return_1A744	; if he's drowning, branch to not make dust
	move.b	#6,(Sonic_Dust+routine).w
	move.b	#$15,(Sonic_Dust+mapping_frame).w
	clr.w   (Sonic_Dust+objoff_48).w

return_1A744:
	rts
; End of subroutine Sonic_MoveLeft


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1A746:
sub_11482:
Sonic_MoveRight:
	move.w	inertia(a0),d0
	bmi.s	Sonic_TurnRight	; if Sonic is already moving to the left, branch
	bclr	#0,status(a0)
	beq.s	+
	bclr	#5,status(a0)
	move.b	#AniIDSonAni_Run,next_anim(a0)
+
	add.w	d5,d0	; add acceleration to the right
	cmp.w	d6,d0	; compare new speed with top speed
	blt.s	+	; if new speed is less than the maximum, branch
	sub.w	d5,d0	; remove this frame's acceleration change
	cmp.w	d6,d0	; compare speed with top speed
	bge.s	+	; if speed was already greater than the maximum, branch
	move.w	d6,d0	; limit speed on ground going right
+
	move.w	d0,inertia(a0)
	move.b	#AniIDSonAni_Walk,anim(a0)	; use walking animation
	rts
; ---------------------------------------------------------------------------
; loc_1A77A:
Sonic_TurnRight:
	add.w	d4,d0
	bcc.s	+
	move.w	#$80,d0
+
	move.w	d0,inertia(a0)
	move.b	angle(a0),d0
	addi.b	#$20,d0
	andi.b	#$C0,d0
	bne.s	return_1A7C4
	cmpi.w	#-$400,d0
	bgt.s	return_1A7C4
	move.b	#AniIDSonAni_Stop,anim(a0)	; use "stopping" animation
	bset	#0,status(a0)
	PlaySfxSpecial  sfx_Skid
;	move.w	#SndID_Skidding,d0	; use "stopping" sound
;	jsr	(PlaySound).l
      ;  sfx	sfx_Skid
	cmpi.b	#$C,air_left(a0)
	blo.s	return_1A7C4	; if he's drowning, branch to not make dust
	move.b	#6,(Sonic_Dust+routine).w
	move.b	#$15,(Sonic_Dust+mapping_frame).w
	clr.w   (Sonic_Dust+objoff_48).w

return_1A7C4:
	rts
; End of subroutine Sonic_MoveRight

; ---------------------------------------------------------------------------
; Subroutine to change Sonic's speed as he rolls
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1A7C6:
Sonic_RollSpeed:
	move.w	(Sonic_top_speed).w,d6
	asl.w	#1,d6
	move.w	(Sonic_acceleration).w,d5
	asr.w	#1,d5	; natural roll deceleration = 1/2 normal acceleration
	move.w	#$20,d4	; controlled roll deceleration... interestingly,
			; this should be Sonic_deceleration/4 according to Tails_RollSpeed,
			; which means Sonic is much better than Tails at slowing down his rolling when he's underwater
    if status_sec_isSliding = 7
	tst.b	status_secondary(a0)
	bmi.w	Obj01_Roll_ResetScr
    else
	btst	#status_sec_isSliding,status_secondary(a0)
	bne.w	Obj01_Roll_ResetScr
    endif
	tst.b	move_lock(a0)
	bne.s	Sonic_ApplyRollSpeed
	btst	#button_left,(Ctrl_1_Held_Logical).w	; is left being pressed?
	beq.s	+				; if not, branch
	bsr.w	Sonic_RollLeft
+
	btst	#button_right,(Ctrl_1_Held_Logical).w	; is right being pressed?
	beq.s	Sonic_ApplyRollSpeed		; if not, branch
	bsr.w	Sonic_RollRight

; loc_1A7FC:
Sonic_ApplyRollSpeed:
	move.w	inertia(a0),d0
	beq.s	Sonic_CheckRollStop
	bmi.s	Sonic_ApplyRollSpeedLeft

; Sonic_ApplyRollSpeedRight:
	sub.w	d5,d0
	bcc.s	+
	move.w	#0,d0
+
	move.w	d0,inertia(a0)
	bra.s	Sonic_CheckRollStop
; ---------------------------------------------------------------------------
; loc_1A812:
Sonic_ApplyRollSpeedLeft:
	add.w	d5,d0
	bcc.s	+
	move.w	#0,d0
+
	move.w	d0,inertia(a0)

; loc_1A81E:
Sonic_CheckRollStop:
	tst.w	inertia(a0)
	bne.s	Obj01_Roll_ResetScr
	tst.b	pinball_mode(a0) ; note: the spindash flag has a different meaning when Sonic's already rolling -- it's used to mean he's not allowed to stop rolling
	bne.s	Sonic_KeepRolling
	bclr	#2,status(a0)
	move.b	#$13,y_radius(a0)
	move.b	#9,x_radius(a0)
	move.b	#AniIDSonAni_Wait,anim(a0)
	subq.w	#5,y_pos(a0)
	bra.s	Obj01_Roll_ResetScr

; ---------------------------------------------------------------------------
; magically gives Sonic an extra push if he's going to stop rolling where it's not allowed
; (such as in an S-curve in HTZ or a stopper chamber in CNZ)
; loc_1A848:
Sonic_KeepRolling:
	move.w	#$400,inertia(a0)
	btst	#0,status(a0)
	beq.s	Obj01_Roll_ResetScr
	neg.w	inertia(a0)

; resets the screen to normal while rolling, like Obj01_ResetScr
; loc_1A85A:
Obj01_Roll_ResetScr:
	cmpi.w	#(224/2)-16,(Camera_Y_pos_bias).w	; is screen in its default position?
	beq.s	Sonic_SetRollSpeeds		; if yes, branch
	bhs.s	+				; depending on the sign of the difference,
	addq.w	#4,(Camera_Y_pos_bias).w	; either add 2
+	subq.w	#2,(Camera_Y_pos_bias).w	; or subtract 2

; loc_1A86C:
Sonic_SetRollSpeeds:
	move.b	angle(a0),d0
	jsr	(CalcSine).l
	muls.w	inertia(a0),d0
	asr.l	#8,d0
	move.w	d0,y_vel(a0)	; set y velocity based on $14 and angle
	muls.w	inertia(a0),d1
	asr.l	#8,d1
	cmpi.w	#$1000,d1
	ble.s	+
	move.w	#$1000,d1	; limit Sonic's speed rolling right
+
	cmpi.w	#-$1000,d1
	bge.s	+
	move.w	#-$1000,d1	; limit Sonic's speed rolling left
+
	move.w	d1,x_vel(a0)	; set x velocity based on $14 and angle
	bra.w	Obj01_CheckWallsOnGround
; End of function Sonic_RollSpeed


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; loc_1A8A2:
Sonic_RollLeft:
	move.w	inertia(a0),d0
	beq.s	+
	bpl.s	Sonic_BrakeRollingRight
+
	bset	#0,status(a0)
	move.b	#AniIDSonAni_Roll+$80,anim(a0)	; use "rolling" animation
	rts
; ---------------------------------------------------------------------------
; loc_1A8B8:
Sonic_BrakeRollingRight:
	sub.w	d4,d0	; reduce rightward rolling speed
	bcc.s	+
	move.w	#-$80,d0
+
	move.w	d0,inertia(a0)
	rts
; End of function Sonic_RollLeft


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; loc_1A8C6:
Sonic_RollRight:
	move.w	inertia(a0),d0
	bmi.s	Sonic_BrakeRollingLeft
	bclr	#0,status(a0)
	move.b	#AniIDSonAni_Roll+$80,anim(a0)	; use "rolling" animation
	rts
; ---------------------------------------------------------------------------
; loc_1A8DA:
Sonic_BrakeRollingLeft:
	add.w	d4,d0	; reduce leftward rolling speed
	bcc.s	+
	move.w	#$80,d0
+
	move.w	d0,inertia(a0)
	rts
; End of subroutine Sonic_RollRight


; ---------------------------------------------------------------------------
; Subroutine for moving Sonic left or right when he's in the air
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1A8E8:
Sonic_ChgJumpDir:
	move.w	(Sonic_top_speed).w,d6
	move.w	(Sonic_acceleration).w,d5
	asl.w	#1,d5
	btst	#4,status(a0)		; did Sonic jump from rolling?
	bne.s	Obj01_Jump_ResetScr	; if yes, branch to skip midair control
	move.w	x_vel(a0),d0
	btst	#2,(Ctrl_1_Held_Logical).w
	beq.s	+	; if not holding left, branch

	bset	#0,status(a0)
	sub.w	d5,d0	; add acceleration to the left
	move.w	d6,d1
	neg.w	d1
	cmp.w	d1,d0	; compare new speed with top speed
	bgt.s	+	; if new speed is less than the maximum, branch
	add.w	d5,d0	; +++ remove this frame's acceleration change
	cmp.w	d1,d0	; +++ compare speed with top speed
	ble.s	+	; +++ if speed was already greater than the maximum, branch
	move.w	d1,d0	; limit speed in air going left, even if Sonic was already going faster (speed limit/cap)
+
	btst	#3,(Ctrl_1_Held_Logical).w
	beq.s	+	; if not holding right, branch

	bclr	#0,status(a0)
	add.w	d5,d0	; accelerate right in the air
	cmp.w	d6,d0	; compare new speed with top speed
	blt.s	+	; if new speed is less than the maximum, branch
	sub.w	d5,d0	; +++ remove this frame's acceleration change
	cmp.w	d6,d0	; +++ compare speed with top speed
	bge.s	+	; +++ if speed was already greater than the maximum, branch
	move.w	d6,d0	; limit speed in air going right, even if Sonic was already going faster (speed limit/cap)
; Obj01_JumpMove:
+	move.w	d0,x_vel(a0)

; loc_1A932: Obj01_ResetScr2:
Obj01_Jump_ResetScr:
	cmpi.w	#(224/2)-16,(Camera_Y_pos_bias).w	; is screen in its default position?
	beq.s	Sonic_JumpPeakDecelerate	; if yes, branch
	bhs.s	+				; depending on the sign of the difference,
	addq.w	#4,(Camera_Y_pos_bias).w	; either add 2
+	subq.w	#2,(Camera_Y_pos_bias).w	; or subtract 2

; loc_1A944:
Sonic_JumpPeakDecelerate:
	cmpi.w	#-$400,y_vel(a0)	; is Sonic moving faster than -$400 upwards?
	blo.s	return_1A972		; if yes, return
	move.w	x_vel(a0),d0
	move.w	d0,d1
	asr.w	#5,d1		; d1 = x_velocity / 32
	beq.s	return_1A972	; return if d1 is 0
	bmi.s	Sonic_JumpPeakDecelerateLeft	; branch if moving left

; Sonic_JumpPeakDecelerateRight:
	sub.w	d1,d0	; reduce x velocity by d1
	bcc.s	+
	move.w	#0,d0
+
	move.w	d0,x_vel(a0)
	rts
;-------------------------------------------------------------
; loc_1A966:
Sonic_JumpPeakDecelerateLeft:
	sub.w	d1,d0	; reduce x velocity by d1
	bcs.s	+
	move.w	#0,d0
+
	move.w	d0,x_vel(a0)

return_1A972:
	rts
; End of subroutine Sonic_ChgJumpDir
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to prevent Sonic from leaving the boundaries of a level
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1A974:
Sonic_LevelBound: 
     
;	move.l	x_pos(a0),d1
;	move.w	x_vel(a0),d0
;	ext.l	d0
;	asl.l	#8,d0
;	add.l	d0,d1
;	swap	d1
;	move.w	(Camera_Min_X_pos).w,d0
;	addi.w	#$10,d0
;	cmp.w	d1,d0			; has Sonic touched the left boundary?
;	bhi.s	Sonic_Boundary_Sides	; if yes, branch
;	move.w	(Camera_Max_X_pos).w,d0
;	addi.w	#$128,d0		; screen width - Sonic's width_pixels

;+
;	cmp.w	d1,d0			; has Sonic touched the right boundary?
;	blo.s	Sonic_Boundary_Sides	; if yes, branch
    move.w  x_pos(a0),d1 
	move.w	(Camera_Min_X_pos).w,d0 
	addi.w  #$10,d0 
	cmp.w	d1,d0			; has Sonic touched the left boundary?
	bhi.s	Sonic_Boundary_Sides	; if yes, branch
	
	

; loc_1A9A6:
Sonic_Boundary_CheckBottom:
	move.w	(PlayerMaxYBounds).w,d0

	cmp.w	y_pos(a0),d0		; has Sonic touched the bottom boundary?
	blt.s	Sonic_Boundary_Bottom	; if yes, branch
	rts
; ---------------------------------------------------------------------------
Sonic_Boundary_Bottom: ;;
	jmpto	(KillCharacter).l, JmpTo_KillCharacter
; ===========================================================================

; loc_1A9BA:
Sonic_Boundary_Sides:
	move.w	d0,x_pos(a0)
	move.w	#0,2+x_pos(a0) ; subpixel x
	move.w	#0,x_vel(a0)
	move.w	#0,inertia(a0)
	bra.s	Sonic_Boundary_CheckBottom
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to start rolling when he's moving
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1A9D2:
Sonic_Roll:
    if status_sec_isSliding = 7
	tst.b	status_secondary(a0)
	bmi.s	Obj01_NoRoll
    else
	btst	#status_sec_isSliding,status_secondary(a0)
	bne.s	Obj01_NoRoll
    endif
	mvabs.w	inertia(a0),d0
	cmpi.w	#$80,d0		; is Sonic moving at $80 speed or faster?
	blo.s	Obj01_NoRoll	; if not, branch
	move.b	(Ctrl_1_Held_Logical).w,d0
	andi.b	#button_left_mask|button_right_mask,d0 ; is left/right being pressed?
	bne.s	Obj01_NoRoll	; if yes, branch
	btst	#button_down,(Ctrl_1_Held_Logical).w ; is down being pressed?
	bne.s	Obj01_ChkRoll			; if yes, branch
; return_1A9F8:
Obj01_NoRoll:
	rts

; ---------------------------------------------------------------------------
; loc_1A9FA:
Obj01_ChkRoll:
	btst	#2,status(a0)	; is Sonic already rolling?
	beq.s	Obj01_DoRoll	; if not, branch
	rts

; ---------------------------------------------------------------------------
; loc_1AA04:
Obj01_DoRoll:
	bset	#2,status(a0)
	move.b	#$E,y_radius(a0)
	move.b	#7,x_radius(a0)
	move.b	#AniIDSonAni_Roll+$80,anim(a0)	; use "rolling" animation
	addq.w	#5,y_pos(a0)
	PlaySfxSpecial  sfx_Roll
;	sfx	sfx_Roll
	;move.w	#SndID_Roll,d0
	;jsr	(PlaySound).l	; play rolling sound
	tst.w	inertia(a0)
	bne.s	return_1AA36
	move.w	#$200,inertia(a0)

return_1AA36:
	rts
; End of function Sonic_Roll

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to jump
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1AA38:
Sonic_Jump:
	move.b	(Ctrl_1_Press_Logical).w,d0
	andi.b	#button_B_mask|button_C_mask|button_A_mask,d0 ; is A, B or C pressed?
	beq.w	return_1AAE6	; if not, return
	moveq	#0,d0
	move.b	angle(a0),d0
	addi.b	#$80,d0
	jsr	CalcRoomOverHead
	cmpi.w	#6,d1			; does Sonic have enough room to jump?
	blt.w	return_1AAE6		; if not, branch
	move.w	#$680,d2		;***
	tst.b	(Super_Sonic_flag).w	;***
	beq.s	+			;***
	move.w	#$800,d2	; set higher jump speed if super
+
	btst	#6,status(a0)	; Test if underwater
	beq.s	+
	move.w	#$380,d2	; set lower jump speed if under
+
	btst	#3,status_secondary(a0);**test if high jump monitor was hit
	beq.s	+		;**
	move.w	#$1000,d2	;sethigher jump speed if hit
+
	moveq	#0,d0
	move.w  d0,(Sonic_Dust+objoff_48).w
	move.b	angle(a0),d0
	subi.b	#$40,d0
	jsr	(CalcSine).l
	muls.w	d2,d1
	asr.l	#8,d1
	add.w	d1,x_vel(a0)	; make Sonic jump (in X... this adds nothing on level ground)
	muls.w	d2,d0
	asr.l	#8,d0
	add.w	d0,y_vel(a0)	; make Sonic jump (in Y)
	bset	#1,status(a0)
	bclr	#5,status(a0)
	addq.l	#4,sp
	move.b	#1,jumping(a0)
	clr.b	stick_to_convex(a0)
        PlaySfxSpecial  sfx_Jump
		clr.l DefaultSoundPitch.w  ; resets global things if they do get edited somehow 
	;move.w	#SndID_Jump,d0
	;jsr	(PlaySound).l	; play jumping sound
;	sfx	sfx_Jump
	move.b	#$13,y_radius(a0)
	move.b	#9,x_radius(a0)
	btst	#2,status(a0)
	bne.s	Sonic_RollJump
	move.b	#$E,y_radius(a0)
	move.b	#7,x_radius(a0)
	move.b	#AniIDSonAni_StandingToCurl,anim(a0)	; use "jumping" animation
	bset	#2,status(a0)
	addq.w	#5,y_pos(a0)

return_1AAE6:
	rts
; ---------------------------------------------------------------------------
; loc_1AAE8:
Sonic_RollJump:
	bset	#4,status(a0)	; set the rolling+jumping flag
	rts
; End of function Sonic_Jump
AniIDSonAni_DropDash =       $24

MidAir_DropDash:

   rts
Sonic_AirRoll:

        cmpi.b   #AniIDSonAni_sliding,anim(a0)
        beq.s   +
        cmpi.b  #AniIDSonAni_Roll,anim(a0)      ; are we already in rolling animation
        beq.s   +
        btst	#1,status(a0)	; is Sonic In Air ?
	beq.w	+		; if not, branch
        move.b (Ctrl_1_Press_Logical).w,d0 ; Move $FFFFF603 to d0
        andi.b #$70,d0 ; Has A/B/C been pressed?
        beq.s  +
        move.b	#AniIDSonAni_Roll,anim(a0) ; Set Sonic's animation to rolling.
      ;  sfx     sfx_Roll
      ;	move.w	#SndID_Roll,d0
;	jsr	(PlaySound).l	; play rolling sound
+
 rts
; ---------------------------------------------------------------------------
; Subroutine letting Sonic control the height of the jump
; when the jump button is released
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; ===========================================================================
; loc_1AAF0:
Sonic_JumpHeight:
		tst.b	jumping(a0)	; is Sonic jumping?
		beq.s	Sonic_UpVelCap	; if not, branch
               ; cmpi.w  #$8,SonicAnimFrame.w
               ; blo.s   SlowDownJumpUpdate
		move.w	#-$400,d1
		btst	#$6,status(a0)	; is Sonic underwater?
		beq.s	loc_118D2			; if not, branch
		move.w	#-$200,d1			; Underwater-specific

loc_118D2:
		cmp.w	y_vel(a0),d1		; is y speed greater than 4? (2 if underwater)
		ble.w	Sonic_InstaAndShieldMoves		; if not, branch
		move.b	(Ctrl_1_Logical).w,d0
		andi.b	#$70,d0			; are buttons A, B or C being pressed?
		bne.s	locret_118E8		; if yes, branch
		move.w	d1,y_vel(a0)		; cap jump height

locret_118E8:
		rts
SlowDownJumpUpdate:
                addi.w #$5,y_vel(a0)
                move.b #-1,anim_frame_duration(a0)
                subq.w #4,y_pos
               	rts
; ---------------------------------------------------------------------------

Sonic_UpVelCap:
		tst.b	spin_dash_flag(a0)	; is Sonic charging his spin dash?
		bne.s	locret_118FE		; if yes, branch
		cmpi.w	#-$FC0,y_vel(a0)	; is Sonic's Y speed faster (less than) than -15.75 (-$FC0)?
		bge.s	locret_118FE		; if not, branch
		move.w	#-$FC0,y_vel(a0)	; cap upward speed

locret_118FE:
		rts
; ---------------------------------------------------------------------------

Sonic_InstaAndShieldMoves:
		tst.b	double_jump_flag(a0)		; is Sonic currently performing a double jump?
		bne.w	locret_11A14			; if yes, branch
		move.b	(Ctrl_1_Press_Logical).w,d0
		andi.b	#$70,d0				; are buttons A, B, or C being pressed?
		beq.w	locret_11A14			; if not, branch
		bclr	#Status_RollJump,status(a0)
		tst.b	(Super_Sonic_flag).w	; check Super-state
		beq.s	Sonic_FireShield		; if not in a super-state, branch
		bmi.w	Sonic_HyperDash			; if Hyper, branch
		move.b	#1,double_jump_flag(a0)
		rts
; ---------------------------------------------------------------------------

Sonic_FireShield:
		btst	#Status_Invincible,status_secondary(a0)	; first, does Sonic have invincibility?
		bne.w	locret_11A14				; if yes, branch
		btst	#Status_FireShield,status_secondary(a0)	; does Sonic have a Fire Shield?
		beq.s	Sonic_LightningShield			; if not, branch
		move.b	#1,(Sonic_Shield+anim).w
		move.b	#1,double_jump_flag(a0)
		move.w	#$800,d0
		btst	#Status_Facing,status(a0)		; is Sonic facing left?
		beq.s	loc_11958				; if not, branch
		neg.w	d0					; reverse speed value, moving Sonic left

loc_11958:
		move.w	d0,x_vel(a0)		; apply velocity...
		move.w	d0,ground_vel(a0)	; ...both ground and air
		move.w	#0,y_vel(a0)		; kill y-velocity
		move.w	#$2000,(Horiz_scroll_delay_val).w
		jsr	Reset_Player_Position_Array
		rts
	;	move.w	#$67,d0			; play Fire Shield attack sound
	;	jmp	(Play_Sound_2).l
; ---------------------------------------------------------------------------

Sonic_LightningShield:
		btst	#Status_LtngShield,status_secondary(a0)	; does Sonic have a Lightning Shield?
		beq.s	Sonic_BubbleShield			; if not, branch
		move.b	#1,(Sonic_Shield+anim).w
		move.b	#1,double_jump_flag(a0)
		move.w	#-$580,y_vel(a0)	; bounce Sonic up, creating the double jump effect
		clr.b	jumping(a0)
		rts
	;	move.w	#$D7,d0			; play Lightning Shield attack sound
	;	jmp	(Play_Sound_2).l
; ---------------------------------------------------------------------------

Sonic_BubbleShield:
		btst	#Status_BublShield,status_secondary(a0)	; does Sonic have a Bubble Shield
		beq.s	Sonic_CheckGoSuper			; if not, branch
		move.b	#1,(Sonic_Shield+anim).w
		move.b	#1,double_jump_flag(a0)
		move.w	#0,x_vel(a0)		; halt horizontal speed...
		move.w	#0,ground_vel(a0)	; ...both ground and air
		move.w	#$800,y_vel(a0)		; force Sonic down
		rts
	;	move.w	#$44,d0			; play Bubble Shield attack sound
	;	jmp	(Play_Sound_2).l
;===============================================================================




; ---------------------------------------------------------------------------

locret_11A14:
		rts
; ------------------------------------------------------------

; ---------------------------------------------------------------------------
; Subroutine called at the peak of a jump that transforms Sonic into Super Sonic
; if he has enough rings and emeralds
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1AB38: test_set_SS:ok
Sonic_CheckGoSuper:
	        cmpi.b	#7,(Emerald_count).w	; does Sonic have all 7 Super Emeralds?
		bhs.s	loc_119E8			; if yes, branch
		;cmpi.b	#7,(Emerald_count).w		; does Sonic have all 7 Chaos Emeralds?
		blo.s	Sonic_InstaShield		; if not, branch
		tst.b	(Emeralds_converted_flag).w
		bne.s	Sonic_InstaShield

loc_119E8:
		cmpi.w	#50,(Ring_count).w	; does Sonic have at least 50 rings?
		blo.s	Sonic_InstaShield	; if not, perform Insta-Shield
		tst.b	(Update_HUD_timer).w
		bne.s	Sonic_Transform

Sonic_InstaShield:
		btst	#Status_Shield,status_secondary(a0)	; does Sonic have an S2 shield (The Elementals were already filtered out at this point)?
		bne.s	locret_11A14_s3k				; if yes, branch
		move.b	#1,(Sonic_Shield+anim).w
	        bsr.w   MidAir_DropDash
                cmpi.l  #Obj_Insta_Shield,(a1) ; is it a insta shield
                bne.s   Unused       ;play unused sound
                rts
;DropDash Code:

Unused:
                move.b (Ctrl_1_Press_Logical).w,d0 ; Move $FFFFF603 to d0
                andi.b #$40,d0                 ; is the A button pressed ?
                bne.s  locret_11A14_s3k            ; if yes that means its a drop dash dont play !
                rts
         ;   	move.w	#$38,d0			; play Insta-Shield sound
	;	jmp	(Play_Sound_2).l
; ---------------------------------------------------------------------------

locret_11A14_s3k:
		rts
Sonic_Transform:
	move.b	#1,(Super_Sonic_palette).w
	move.b	#$F,(Palette_timer).w
	move.b	#1,(Super_Sonic_flag).w
;	move.l	#Map_SuperSonic,mappings(a0)
	move.b	#$81,obj_control(a0)
	move.b	#AniIDSupSonAni_Transform,anim(a0)			; use transformation animation
	move.b	#-1,(Super_Sonic_flag).w		; set flag to Hyper Sonic
        movea.w  a1,a2
        bsr.s    SpawnAfterImagesAndSetMusic
       	jsr	(Create_New_Sprite).l
	bne.s	return_1ABA4

	move.l	#Obj_HyperSonic_Stars,(a1)
        move.w  a1,(Sonic_Invincibility_Addr).w
	move.w	a2,parent(a1)
	rts
SpawnAfterImagesAndSetMusic:
	jsr	(Create_New_Sprite).l
	bne.s	return_1ABA4
	move.l  #Obj_HyperSonicKnux_Trail,(a1)
	       move.w	a2,parent(a1)
	;move.l	#Obj_HyperSonicKnux_Trail,(SuperSonicStars).w	; load After-Images object
	move.w	#$A00,(Sonic_top_speed).w
	move.w	#$30,(Sonic_acceleration).w
	move.w	#$100,(Sonic_deceleration).w
	move.b	#0,invincibility_time(a0)
 bset	#status_sec_isInvincible,status_secondary(a0)	; make Sonic invincible
        rts
;	move.w	#MusID_SpeedUp,d0
;	jmp	(PlayMusic).l

; ---------------------------------------------------------------------------
return_1ABA4:
	rts
; End of subroutine Sonic_CheckGoSuper

Sonic_HyperDash:
		bsr.w	HyperAttackTouchResponse  ;wip
		move.w	#$2000,(Horiz_scroll_delay_val).w  ;H_scroll_frame_offset
		jsr	Reset_Player_Position_Array
		move.b	#1,double_jump_flag(a0)
                move.l	a2,-(sp)
                movea.w (Sonic_Invincibility_Addr).w,a2
		move.b	#1,anim(a2)
		; This causes the screen flash, and sparks to come out of Sonic
		move.l	(sp)+,a2
	;	moveq	#$B6,d0
	;	jsr	(Play_Sound_2).l
		move.b	(Ctrl_1_Logical).w,d0
		andi.w	#button_up_mask|button_down_mask|button_left_mask|button_right_mask,d0	; Get D-pad input
		beq.s	.noInput
		; Any values totalling $B or above are produced by holding
		; both opposing directions on the D-pad, which is invalid
		cmpi.b	#$B,d0
		bhs.s	.noInput
		lsl.w	#2,d0
		lea	Sonic_HyperDash_Velocities-4(pc,d0.w),a1
		move.w	(a1)+,d0
		move.w	d0,x_vel(a0)
		move.w	d0,inertia(a0)
		move.w	(a1)+,d0
		move.w	d0,y_vel(a0)

		rts
; ---------------------------------------------------------------------------

	.noInput:
		; If there's no directional input, we just dash forward
		move.w	#$800,d0	; Go right...
		btst	#Status_Facing,status(a0)	; ...unless Sonic is facing left...
		beq.s	.applySpeeds
		neg.w	d0		; ...in which case, go left

	.applySpeeds:
		move.w	d0,x_vel(a0)
		move.w	d0,inertia(a0)
		move.w	#0,y_vel(a0)
		rts
; End of function Sonic_JumpHeight

; ---------------------------------------------------------------------------
Sonic_HyperDash_Velocities:
		dc.w      0, -$800	; up
		dc.w      0,  $800	; down
		dc.w      0,     0	; up + down (shouldn't happen)
		dc.w  -$800,     0	; left
		dc.w  -$800, -$800	; left + up
		dc.w  -$800,  $800	; left + down
		dc.w      0,     0	; left + up + down (shouldn't happen)
		dc.w   $800,     0	; right
		dc.w   $800, -$800	; right + up
		dc.w   $800,  $800	; right + down
		; Everything after this would be bad button combinations
HyperAttackTouchResponse:
		movem.l	a2-a4,-(sp)
		lea	(Collision_response_list).w,a4
		move.w	(a4)+,d6			; Get number of objects queued
		beq.s	HyperTouch_Exit			; If there are none, branch
		andi.w    #$7E,d6

HyperTouch_Loop:
		movea.w	(a4)+,a1			; Get address of first object's RAM
		move.b	collision_flags(a1),d0		; Get its collision_flags
		beq.s	HyperTouch_NextObj		; If it doesn't have collision, branch
		bsr.s	HyperTouch_ChkValue		; Else, process object

HyperTouch_NextObj:
		subq.w	#2,d6				; Count the object as done
		bne.s	HyperTouch_Loop			; If there are still objects left, loop
		moveq	#0,d0

HyperTouch_Exit:
		movem.l	(sp)+,a2-a4
		rts
; End of function HyperAttackTouchResponse
HyperTouch_ChkValue:
		tst.b	render_flags(a1)		; Is object on-screen?
		bpl.s	.return				; If not, return (screen-nuke only affects what's on-screen)
		andi.b	#$C0,d0				; Get collision_flags type data
		beq.s	HyperTouch_Enemy		; If 00, enemy, branch
		cmpi.b	#$C0,d0
		beq.w	HyperTouch_Special		; If 11, "special thing for starpole", branch
		tst.b	d0
		bmi.s	HyperTouch_Harmful		; If 10, "harmful", branch

	.return:
		rts
; ---------------------------------------------------------------------------

HyperTouch_Enemy:
		tst.b	collision_property(a1)		; Is this a special enemy?
		beq.s	HyperTouch_DestroyEnemy		; If not, branch
		rts
; ---------------------------------------------------------------------------

; Similar to other enemy destruction subroutines, but this one doesn't make the player bounce

HyperTouch_DestroyEnemy:
               	btst	#2,status(a1)			; Should the object remember that it's been destroyed (Remember Sprite State flag)?
		beq.s	.dontremember			; If not, branch
		move.b	ros_bit(a1),d0
		movea.w	ros_addr(a1),a2
		bclr	d0,(a2)				; Mark object as destroyed

	.dontremember:
		bset	#7,status(a1)
		moveq	#0,d0
		move.w	(Chain_Bonus_counter).w,d0	; Get copy of chain bonus counter
		addq.w	#2,(Chain_Bonus_counter).w	; Add 2 to chain bonus counter
		cmpi.w	#6,d0				; Has the counter already surpassed 5?
		blo.s	.notreachedlimit		; If not, branch
		moveq	#6,d0				; Cap counter at 6

	.notreachedlimit:
		move.w	d0,parent(a1)
		move.w	HyperEnemy_Score(pc,d0.w),d0	; Get appropriate number of points
		cmpi.w	#$20,(Chain_Bonus_counter).w	; Have 16 enemies been destroyed?
		blo.s	.notreachedlimit2		; If not, branch
		move.w	#1000,d0			; Fix bonus to 10000 points
		move.w	#$A,parent(a1)

	.notreachedlimit2:
		movea.w	a0,a3
		jsr	AddPoints2
		move.l	#Obj27,(a1)		; Create enemy destruction explosion
		move.b	#0,routine(a1)
		rts
; ---------------------------------------------------------------------------
HyperEnemy_Score:	dc.w 10, 20, 50, 100
; ---------------------------------------------------------------------------

HyperTouch_Harmful:
		move.b	shield_reaction(a1),d0
		andi.b	#8,d0				; Should the object be bounced away by a shield?
		beq.s	.return		; If so, branch
		jmp     Touch_ChkHurt_Bounce_Projectile
 .return:
		rts
; ---------------------------------------------------------------------------

HyperTouch_Special:
		ori.b	#3,collision_property(a1)
		cmpi.w	#3,(Player_mode).w		; Are we in Knuckles Alone mode?
		bne.s	.sonicortails			; If not, branch
		move.w	x_pos(a1),(Sidekick+x_pos).w	; ???
		move.w	y_pos(a1),(Sidekick+y_pos).w	; ???

	.sonicortails:
		move.b	#2,(Sidekick+anim).w		; Put sidekick in his rolling animation
		bset	#Status_InAir,(Sidekick+status).w
		rts
; End of function HyperTouch_ChkValue

; ---------------------------------------------------------------------------
; Subroutine doing the extra logic for Super Sonic
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1ABA6:
Sonic_Super:
	tst.b	(Super_Sonic_flag).w	; Ignore all this code if not Super Sonic
	beq.w	return_1AC3C
	tst.b	(Update_HUD_timer).w
	beq.s	Sonic_RevertToNormal ; ?
	subq.w	#1,(Super_Sonic_frame_count).w
	bpl.w	return_1AC3C
	move.w	#60,(Super_Sonic_frame_count).w	; Reset frame counter to 60
	tst.w	(Ring_count).w
	beq.s	Sonic_RevertToNormal
	ori.b	#1,(Update_HUD_rings).w
	cmpi.w	#1,(Ring_count).w
	beq.s	+
	cmpi.w	#10,(Ring_count).w
	beq.s	+
	cmpi.w	#100,(Ring_count).w
	bne.s	++
+
	ori.b	#$80,(Update_HUD_rings).w
+
	subq.w	#1,(Ring_count).w
	bne.s	return_1AC3C
; loc_1ABF2:
Sonic_RevertToNormal:
	move.b	#2,(Super_Sonic_palette).w	; Remove rotating palette
	move.w	#$28,(Palette_frame).w
	move.b	#0,(Super_Sonic_flag).w
	move.b	#1,next_anim(a0)	; Change animation back to normal ?
	move.b	#1,invincibility_time(a0)	; Remove invincibility
	move.w	#$600,(Sonic_top_speed).w
	move.w	#$C,(Sonic_acceleration).w
	move.w	#$80,(Sonic_deceleration).w
	btst	#6,status(a0)	; Check if underwater, return if not
	beq.s	return_1AC3C
	move.w	#$300,(Sonic_top_speed).w
	move.w	#6,(Sonic_acceleration).w
	move.w	#$40,(Sonic_deceleration).w

return_1AC3C:
	rts
; End of subroutine Sonic_Super

; loc_1AC3E:
Sonic_CheckSpindash:
    moveq   #0,d4
    move.b  anim(a0),d4
    andi.b  #$7F,d4
	tst.b	spindash_flag(a0) ; has both peel and spindash been activated ? 
	bne.w	Sonic_UpdateSpindash ; if so then dont do this  and update then contstantly 
	
	moveq  #AniIDSonAni_QuickDashAnimate,d5 
	cmpi.b	#AniIDSonAni_LookUp,d4
	beq.s	.Countnye
	moveq  #AniIDSonAni_Spindash,d5 
	
	cmpi.b	#AniIDSonAni_Duck,d4
	beq.s	.Countnye
	
    cmp.b   d5,d4 
	bne.s   return_1AC8C

 .Countnye:
	move.b	(Ctrl_1_Press_Logical).w,d0
	andi.b	#button_B_mask|button_C_mask|button_A_mask,d0
	beq.w	return_1AC8C
	move.b	d5,anim(a0)
	cmpi.b	#AniIDSonAni_Spindash,d5
	bne.s	.NotSpinDash
	PlaySfxSpecial	sfx_SpinDash
	clr.w  PeelDashSpeedId.w 
	move.b #$E,SonicLastAnimationDurration.w 

	
	.NotSpinDash:

        
       

	addq.l	#4,sp ; what does this do exactly ?
	move.b #$E,SonicLastAnimationDurration.w  ; animation durration for peel out 
	move.b	#1,spindash_flag(a0)

	cmpi.b	#$C,air_left(a0)	; if he's drowning, branch to not make dust
	blo.s	+
	move.b	#2,(Sonic_Dust+anim).w
+
	bsr.w	Sonic_LevelBound
	jsr	AnglePos

return_1AC8C:
	rts
	
; End of subroutine Sonic_CheckSpindash


; ---------------------------------------------------------------------------
; Subrouting to update an already-charging spindash
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1AC8E:



SpinDashOrPeelAct:
  
    move.b	d1,anim(a0)
	move.b	#0,spindash_flag(a0)
	cmp.b   #AniIDSonAni_Roll2+$80,d1 
	bne.s   .notRollingFromSpindash
	move.b	#$E,y_radius(a0)
	move.b	#7,x_radius(a0)
	addq.w	#5,y_pos(a0)	; add the difference between Sonic's rolling and standing heights
	bset	#2,status(a0)
 .notRollingFromSpindash:	
    
	moveq   #0,d0 
	move.b  PeelDashSpeedId.w,d0  
	add.w   d0,d0 
	move.w	SpindashSpeeds(pc,d0.w),inertia(a0)

	move.w	inertia(a0),d0
	subi.w	#$800,d0
	add.w	d0,d0
	andi.w	#$1F00,d0
	neg.w	d0
	addi.w	#$2000,d0
	move.w	d0,(Horiz_scroll_delay_val).w
	btst	#0,status(a0)
	beq.s	+
	neg.w	inertia(a0)
+
	move.b	#0,(Sonic_Dust+anim).w

	move.b	angle(a0),d0
	jsr	(CalcSine).l
	muls.w	inertia(a0),d1
	asr.l	#8,d1
	move.w	d1,x_vel(a0)
	muls.w	inertia(a0),d0
	asr.l	#8,d0
	move.w	d0,y_vel(a0)

	bra.s	Obj01_Spindash_ResetScr
; ===========================================================================
; word_1AD0C:
	bra.s	Obj01_Spindash_ResetScr
; ===========================================================================
; word_1AD0C:
SpindashSpeeds:
	 dc.w  $800	; 0
	 dc.w  $880	; 1
	 dc.w  $900	; 2
	 dc.w  $980	; 3
	 dc.w  $A00	; 4
	 dc.w  $A80	; 5
	 dc.w  $B00	; 6
	 dc.w  $B80	; 7
	 dc.w  $C00	; 8	; 4
	 dc.w  $D00 ; $9 
; word_1AD1E:
SpindashSpeedsSuper:
	dc.w  $F00	; 8
; ===========================================================================

; loc_1AD78:
Obj01_Spindash_ResetScr:
	addq.l	#4,sp
	cmpi.w	#(224/2)-16,(Camera_Y_pos_bias).w
	beq.s	loc_1AD8C
	bhs.s	+
	addq.w	#4,(Camera_Y_pos_bias).w
+	subq.w	#2,(Camera_Y_pos_bias).w

loc_1AD8C:
	bsr.w	Sonic_LevelBound
	jsr	AnglePos
	rts
SonicUnleashForSonicHoldingUp:
         move.b anim(a0),d0 
		 andi.b #$7F,d0 
		 moveq  #AniIDSonAni_Roll2+$80,d1 ; negative to be good with caterpillar bugs 
		  
		 cmpi.b #AniIDSonAni_QuickDashAnimate,d0 
		 bne.w  SpinDashOrPeelAct
		 moveq  #AniIDSonAni_Run,d1 
		 move.b #$9,PeelDashSpeedId.w 
         bsr.w  SpinDashOrPeelAct  
		 clr.w  PeelDashSpeedId.w 
		 rts 

Sonic_UpdateSpindash:

            tst.w	PeelDashSpeedId.w
        	beq.s	.ISCharging
	        move.w	PeelDashSpeedId.w,d0
            lsr.w	#5,d0
	        sub.w	d0,PeelDashSpeedId.w
	        bcc.s	.ISCharging
            move.w	#0,PeelDashSpeedId.w
	.ISCharging:		
       	    lea     (Ctrl_1_Held_Logical).w,a3  
			
	
		 	move.b	(a3),d0
	        andi.b	#button_up_mask|button_down_mask,d0
	        beq.w	SonicUnleashForSonicHoldingUp
			
			move.b  anim(a0),d0 
			andi.b  #$7F,d0 
			cmpi.b  #AniIDSonAni_Spindash,d0 
            bne.s   .NotSpinDash	
			addq.w  #1,a3 ; goes to press ram addr its hardcoded to be in the next byte 
            lea      CharactersAnimBuffer.w,a1 
			move.b   (a3),d0 
			cmp.b    LastButtonHeld.w,d0 ; did player press button again ? 
			beq.s    .NotSpinDash ; if not play the animation normal 
			; resets for the 2 frames 
		    move.w   #$0,V_SonicanimFrame(a1) ; resets to advance framce 
			bra.s    .HasValueNoLetGo
    .NotSpinDash:		
	        tst.b   SonicLastAnimationDurration.w ; is the peel framer done ? 
			bpl.s   .HasValueNoLetGo   ; if not then fine 
			bra.w   SonicUnleashForSonicHoldingUp ; dash out 
	.HasValueNoLetGo:		
			move.b	(a3),d0
	        andi.b	#button_A_mask|button_B_mask|button_C_mask,d0
	        beq.w	.return

	        PlaySfxSpecial	sfx_SpinDash


			addi.w	#$200,PeelDashSpeedId.w 
	        cmpi.w	#$800,PeelDashSpeedId.w 
         	blo.s	 .return
         	move.w	#$800,PeelDashSpeedId.w 
 .return:    
            bsr.w	Sonic_LevelBound
	        jsr	AnglePos ; makes sonic sense collsion 
            bra.w	Obj01_Spindash_ResetScr 
			 
		 
SonicPalleteFlaher:	  
         subq.b #1,SonicPalFrame.w
         bpl.s  .Return
         addq.b #$8,SonicPalFrame.w
         cmpi.b #(SonicPalCycledGenerated_End-SonicPalCycledGenerated),SonicPalShiftId.w
         blo.s   .Countinue
         clr.b   SonicPalShiftId.w
 .Countinue:

         lea   Normal_palette.w,a2
         moveq  #0,d0
         move.b SonicPalShiftId.w,d0
        
         lea    SonicPalCycledGenerated.l,a5
         moveq   #0,d3
         move.b  SonicPalShiftId.w,d3
         

         addq.b #$8,SonicPalShiftId.w

         addq.w #4,a2 ; skip 2 shades
         move.l  a2,a3
         lsr.w   #$3,d3 
		 add.w   d3,d3 
         move.w (a5,d3.w),d0
         move.w $8(a5,d3.w),d1
         move.w $8+$8(a5,d3.w),d2
         move.w $8+$8+$8(a5,d3.w),d3
		 
         move.w d0,(a3)
         move.w d1,2(a3)
         move.w d2,4(a3)
		 move.w d3,$6(a3)


         
 .Return:
         rts 
SonicShiftingScript:
         dc.w  $0,$2,$4,$6
         dc.w  $0,$2,$4,$6
         dc.w  $0,$2,$4,$6
         dc.w  $0,$2,$4,$6
         dc.w  $0,$2,$4,$6
SonicShiftingScript_End:


                       ;blues,eyes  

SonicPalCycledGenerated: ; this is more orginized 

					
					
       ; Group 1: Flash In – Ultra‑bright cyan → lighter sky blue
        MacGenerateAShade $F,$F,$0  ; full blue + full green (bright cyan)
        MacGenerateAShade $E,$D,$0  ; slight tone down
        MacGenerateAShade $D,$C,$0
        MacGenerateAShade $C,$B,$0
        MacGenerateAShade $B,$A,$0

        ; Group 2: Core Trail – sky blue → mid‑tone blue
        MacGenerateAShade $A,$9,$0
        MacGenerateAShade $9,$8,$0
        MacGenerateAShade $8,$7,$0
        MacGenerateAShade $7,$6,$0
        MacGenerateAShade $6,$5,$0

        ; Group 3: Fade‑out – mid blue → back to deep navy
        MacGenerateAShade $5,$4,$0
        MacGenerateAShade $4,$3,$0
        MacGenerateAShade $3,$2,$0
        MacGenerateAShade $2,$1,$0
        MacGenerateAShade $1,$0,$0  ; deep navy



				   
				   MacGenerateAShade $8,6,$E ; $0
				   MacGenerateAShade $6,2,$E ; $6
				   MacGenerateAShade $4,0,$E ; $C
				   MacGenerateAShade $2,0,$A
				   MacGenerateAShade $0,0,$2
SonicPalCycledGenerated_End				   
				     
                     

; End of subroutine Sonic_UpdateSpindash


; ---------------------------------------------------------------------------
; Subroutine to slow Sonic walking up a slope
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1AD96:
Sonic_SlopeResist:
	move.b	angle(a0),d0
	addi.b	#$60,d0
	cmpi.b	#$C0,d0
	bhs.s	return_1ADCA
	move.b	angle(a0),d0
	jsr	(CalcSine).l
	muls.w	#$20,d0
	asr.l	#8,d0
	tst.w	inertia(a0)
	beq.s	return_1ADCA
	bmi.s	loc_1ADC6
	tst.w	d0
	beq.s	+
	add.w	d0,inertia(a0)	; change Sonic's $14
+
	rts
; ---------------------------------------------------------------------------

loc_1ADC6:
	add.w	d0,inertia(a0)

return_1ADCA:
	rts
; End of subroutine Sonic_SlopeResist

; ---------------------------------------------------------------------------
; Subroutine to push Sonic down a slope while he's rolling
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1ADCC:
Sonic_RollRepel:
	move.b	angle(a0),d0
	addi.b	#$60,d0
	cmpi.b	#$C0,d0
	bhs.s	return_1AE06
	move.b	angle(a0),d0
	jsr	(CalcSine).l
	muls.w	#$50,d0
	asr.l	#8,d0
	tst.w	inertia(a0)
	bmi.s	loc_1ADFC
	tst.w	d0
	bpl.s	loc_1ADF6
	asr.l	#2,d0

loc_1ADF6:
	add.w	d0,inertia(a0)
	rts
; ===========================================================================

loc_1ADFC:
	tst.w	d0
	bmi.s	loc_1AE02
	asr.l	#2,d0

loc_1AE02:
	add.w	d0,inertia(a0)

return_1AE06:
	rts
; End of function Sonic_RollRepel
HUD_AddToScore:
		move.b	#1,(Update_HUD_score).w
		lea	(Score).w,a3
		add.l	d0,(a3)				; Add to score
		move.l	#$F423F,d1			; 9999990 maximum points
		cmp.l	(a3),d1
		bhi.s	loc_DCE2
		move.l	d1,(a3)

loc_DCE2:
		move.l	(a3),d0
		cmp.l	(Next_Extra_life_score).w,d0	; If score is greater than next 50000 point increment
		blo.s	locret_DD04
		addi.l	#$1388,(Next_Extra_life_score).w
		addq.b	#1,(Life_count).w	; Give an additional extra life
		addq.b	#1,(Update_HUD_lives).w
		rts
	;	move.w	#$2A,d0				; Play the 1up song
	;	jmp	(Play_Sound).l
; ---------------------------------------------------------------------------

locret_DD04:
		rts
; End of function HUD_AddToScore
; ---------------------------------------------------------------------------
; Subroutine to push Sonic down a slope
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1AE08:
Sonic_SlopeRepel:
	nop
	tst.b	stick_to_convex(a0)
	bne.s	return_1AE42
	tst.b	move_lock(a0)
	bne.s	loc_1AE44
	move.b	angle(a0),d0
	addi.b	#$20,d0
	andi.b	#$C0,d0
	beq.s	return_1AE42
	mvabs.w	inertia(a0),d0
	cmpi.w	#$280,d0
	bhs.s	return_1AE42
	clr.w	inertia(a0)
	bset	#1,status(a0)
	move.b	#$1E,move_lock(a0)

return_1AE42:
	rts
; ===========================================================================

loc_1AE44:
	subq.b	#1,move_lock(a0)
	rts
; End of function Sonic_SlopeRepel

; ---------------------------------------------------------------------------
; Subroutine to return Sonic's angle to 0 as he jumps
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1AE4A:
Sonic_JumpAngle:
	move.b	angle(a0),d0	; get Sonic's angle
	beq.s	Sonic_JumpFlip	; if already 0, branch
	bpl.s	loc_1AE5A	; if higher than 0, branch

	addq.b	#2,d0		; increase angle
	bcc.s	BranchTo_Sonic_JumpAngleSet
	moveq	#0,d0

BranchTo_Sonic_JumpAngleSet
	bra.s	Sonic_JumpAngleSet
; ===========================================================================

loc_1AE5A:
	subq.b	#2,d0		; decrease angle
	bcc.s	Sonic_JumpAngleSet
	moveq	#0,d0

; loc_1AE60:
Sonic_JumpAngleSet:
	move.b	d0,angle(a0)
; End of function Sonic_JumpAngle
	; continue straight to Sonic_JumpFlip

; ---------------------------------------------------------------------------
; Updates Sonic's secondary angle if he's tumbling
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1AE64:
Sonic_JumpFlip:
	move.b	flip_angle(a0),d0
	beq.s	return_1AEA8
	tst.w	inertia(a0)
	bmi.s	Sonic_JumpLeftFlip
; loc_1AE70:
Sonic_JumpRightFlip:
	move.b	flip_speed(a0),d1
	add.b	d1,d0
	bcc.s	BranchTo_Sonic_JumpFlipSet
	subq.b	#1,flips_remaining(a0)
	bcc.s	BranchTo_Sonic_JumpFlipSet
	move.b	#0,flips_remaining(a0)
	moveq	#0,d0

BranchTo_Sonic_JumpFlipSet
	bra.s	Sonic_JumpFlipSet
; ===========================================================================
; loc_1AE88:
Sonic_JumpLeftFlip:
	tst.b	flip_turned(a0)
	bne.s	Sonic_JumpRightFlip
	move.b	flip_speed(a0),d1
	sub.b	d1,d0
	bcc.s	Sonic_JumpFlipSet
	subq.b	#1,flips_remaining(a0)
	bcc.s	Sonic_JumpFlipSet
	move.b	#0,flips_remaining(a0)
	moveq	#0,d0
; loc_1AEA4:
Sonic_JumpFlipSet:
	move.b	d0,flip_angle(a0)

return_1AEA8:
	rts
; End of function Sonic_JumpFlip

; ---------------------------------------------------------------------------
; Subroutine for Sonic to interact with the floor and walls when he's in the air
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1AEAA: Sonic_Floor:
Knuckles_DoLevelCollision:
Sonic_DoLevelCollision:
       ; tst.b   (s3k_level_mode).w
       ; bne.s   +
       ; jsr LoadCollisionData
       ; move.l	d4,(Collision_addr).w
;	cmpi.b	#$C,top_solid_bit(a0)
;	beq.s	++
;	move.l	d5,(Collision_addr).w
;	bra.s   ++

;+
       	move.l	(Primary_collision_addr).w,(Collision_addr).w
	cmpi.b	#$C,top_solid_bit(a0)
	beq.s	+
	move.l	(Secondary_collision_addr).w,(Collision_addr).w

+
	move.b	lrb_solid_bit(a0),d5
	move.w	x_vel(a0),d1
	move.w	y_vel(a0),d2
	jsr	(CalcAngle).l
	subi.b	#$20,d0
	andi.b	#$C0,d0
	cmpi.b	#$40,d0
	beq.w	Sonic_HitLeftWall
	cmpi.b	#$80,d0
	beq.w	Sonic_HitCeilingAndWalls
	cmpi.b	#$C0,d0
	beq.w	Sonic_HitRightWall
	jsr	CheckLeftWallDist
	tst.w	d1
	bpl.s	+
	sub.w	d1,x_pos(a0)
	move.w	#0,x_vel(a0) ; stop Sonic since he hit a wall
+
	jsr	CheckRightWallDist
	tst.w	d1
	bpl.s	+
	add.w	d1,x_pos(a0)
	move.w	#0,x_vel(a0) ; stop Sonic since he hit a wall
+
	jsr	Sonic_CheckFloor
	tst.w	d1
	bpl.s	return_1AF8A
	move.b	y_vel(a0),d2
	addq.b	#8,d2
	neg.b	d2
	cmp.b	d2,d1
	bge.s	+
	cmp.b	d2,d0
	blt.s	return_1AF8A
+
	add.w	d1,y_pos(a0)
	move.b	d3,angle(a0)
;	bsr.w	Sonic_ResetOnFloor
	move.b	d3,d0
	addi.b	#$20,d0
	andi.b	#$40,d0
	bne.s	loc_1AF68
	move.b	d3,d0
	addi.b	#$10,d0
	andi.b	#$20,d0
	beq.s	loc_1AF5A
	asr	y_vel(a0)
	bra.s	loc_1AF7C
; ===========================================================================

loc_1AF5A:
	move.w	#0,y_vel(a0)
	move.w	x_vel(a0),inertia(a0)
	bra.w	Player_TouchFloor_Check_Spindash
; ===========================================================================

loc_1AF68:
	move.w	#0,x_vel(a0) ; stop Sonic since he hit a wall
	cmpi.w	#$FC0,y_vel(a0)
	ble.s	loc_1AF7C
	move.w	#$FC0,y_vel(a0)

loc_1AF7C:
        bsr.w	Player_TouchFloor_Check_Spindash
	move.w	y_vel(a0),inertia(a0)
	tst.b	d3
	bpl.s	return_1AF8A
	neg.w	inertia(a0)

return_1AF8A:
	rts
; ===========================================================================
; loc_1AF8C:
Sonic_HitLeftWall:
	jsr	CheckLeftWallDist
	tst.w	d1
	bpl.s	Sonic_HitCeiling ; branch if distance is positive (not inside wall)
	sub.w	d1,x_pos(a0)
	move.w	#0,x_vel(a0) ; stop Sonic since he hit a wall
	move.w	y_vel(a0),inertia(a0)
	rts
; ===========================================================================
; loc_1AFA6:
Sonic_HitCeiling:
	jsr	Sonic_CheckCeiling
	tst.w	d1
	bpl.s	Sonic_HitFloor ; branch if distance is positive (not inside ceiling)
	sub.w	d1,y_pos(a0)
	tst.w	y_vel(a0)
	bpl.s	return_1AFBE
	move.w	#0,y_vel(a0) ; stop Sonic in y since he hit a ceiling

return_1AFBE:
	rts
; ===========================================================================
; loc_1AFC0:
Sonic_HitFloor:
	tst.w	y_vel(a0)
	bmi.s	return_1AFE6
	jsr	Sonic_CheckFloor
	tst.w	d1
	bpl.s	return_1AFE6
	add.w	d1,y_pos(a0)
	move.b	d3,angle(a0)
	;bsr.w	Sonic_ResetOnFloor
	move.w	#0,y_vel(a0)
	move.w	x_vel(a0),inertia(a0)
	bsr.w   Player_TouchFloor_Check_Spindash


return_1AFE6:
	rts
; ===========================================================================
; loc_1AFE8:
Sonic_HitCeilingAndWalls:
	jsr	CheckLeftWallDist
	tst.w	d1
	bpl.s	loc_12102
	sub.w	d1,x_pos(a0)
	move.w	#0,x_vel(a0)	; stop Sonic since he hit a wall
loc_12102:
	jsr	CheckRightWallDist
	tst.w	d1
	bpl.s	+
	add.w	d1,x_pos(a0)
	move.w	#0,x_vel(a0)	; stop Sonic since he hit a wall
+
	jsr	Sonic_CheckCeiling
	tst.w	d1
	bpl.s	return_1B042
	sub.w	d1,y_pos(a0)
	move.b	d3,d0
	addi.b	#$20,d0
	andi.b	#$40,d0
	bne.s	loc_1B02C
	move.w	#0,y_vel(a0) ; stop Sonic in y since he hit a ceiling
	rts
; ===========================================================================

loc_1B02C:
	move.b	d3,angle(a0)
	bsr.w	Player_TouchFloor_Check_Spindash
	move.w	y_vel(a0),inertia(a0)
	tst.b	d3
	bpl.s	return_1B042
	neg.w	inertia(a0)

return_1B042:
	rts
; ===========================================================================
; loc_1B044:
Sonic_HitRightWall:
	jsr	CheckRightWallDist
	tst.w	d1
	bpl.s	Sonic_HitCeiling2
	add.w	d1,x_pos(a0)
	move.w	#0,x_vel(a0) ; stop Sonic since he hit a wall
	move.w	y_vel(a0),inertia(a0)
	rts
; ===========================================================================
; identical to Sonic_HitCeiling...
; loc_1B05E:
Sonic_HitCeiling2:
	jsr	Sonic_CheckCeiling
	tst.w	d1
	bpl.s	Sonic_HitFloor2
	sub.w	d1,y_pos(a0)
	tst.w	y_vel(a0)
	bpl.s	return_1B076
	move.w	#0,y_vel(a0) ; stop Sonic in y since he hit a ceiling

return_1B076:
	rts
; ===========================================================================
; identical to Sonic_HitFloor...
; loc_1B078:
Sonic_HitFloor2:
	tst.w	y_vel(a0)
	bmi.s	return_1B09E
	jsr	Sonic_CheckFloor
	tst.w	d1
	bpl.s	return_1B09E
	add.w	d1,y_pos(a0)
	move.b	d3,angle(a0)
	;bsr.w	Sonic_ResetOnFloor
	move.w	#0,y_vel(a0)
	move.w	x_vel(a0),inertia(a0)
	bsr.w   Player_TouchFloor_Check_Spindash

; End of function Player_TouchFloor
return_1B09E:
	rts
; End of function Sonic_DoLevelCollision
BubbleShield_Bounce:
		movem.l	d1-d2,-(sp)
		move.w	#$780,d2
		btst	#6,status(a0)
		beq.s	loc_12246
		move.w	#$400,d2

loc_12246:
		moveq	#0,d0
		move.b	angle(a0),d0
		subi.b	#$40,d0
		jsr	(GetSineCosine).l
		muls.w	d2,d1
		asr.l	#8,d1
		add.w	d1,x_vel(a0)
		muls.w	d2,d0
		asr.l	#8,d0
		add.w	d0,y_vel(a0)
		movem.l	(sp)+,d1-d2
		bset	#1,status(a0)
		bclr	#5,status(a0)
		move.b	#1,jumping(a0)
		clr.b	stick_to_convex(a0)
		move.b	#$E,y_radius(a0)
		move.b	#7,x_radius(a0)
		move.b	#2,anim(a0)
		bset	#2,status(a0)
		move.b	y_radius(a0),d0
		sub.b	default_y_radius(a0),d0
		ext.w	d0
	;	tst.b	(Reverse_gravity_flag).w ; is this reverse gravity mode ?
	;	beq.s	loc_122AA  ; if not then branch
	;	neg.w	d0

loc_122AA:
		sub.w	d0,y_pos(a0)
		move.b	#2,(Sonic_Shield+anim).w
		rts
		;move.w	#$FF,d0
		;jmp	(PlaySound).l
; End of function BubbleShield_Bounce

; ---------------------------------------------------------------------------
; Subroutines to perform a Drop Dash
; ---------------------------------------------------------------------------

SonicDropDash:
           cmpi.b  #AniIDSonAni_Roll,anim(a0)      ; are we already in rolling animation
           bne.s   +
           tst.b   jumping(a0)	; is Sonic In Air ?
           beq.s	+		; if not, branch
           move.b (Ctrl_1_Press_Logical).w,d0 ; Move $FFFFF603 to d0
           andi.b #$70,d0 ; Has A/B/C been pressed?
           beq.s  +
           PlaySfxSpecial  sfx_Roll
           ;move.b	#AniIDSonAni_Roll,anim(a0) ; Set Sonic's animation to rolling.
+
             rts
		; End of subroutine Sonic_DropDash


; ---------------------------------------------------------------------------
; Subroutine to reset Sonic's mode when he lands on the floor
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1B0A0:
knuckles_floor_check:
             jmp   Knuckles_ResetOnFloor_Part2

Player_TouchFloor_Check_Spindash:
		tst.b	spin_dash_flag(a0)
		bne.s	loc_121D8
		move.b	#AniIDSonAni_Walk,anim(a0)
; End of function Player_TouchFloor_Check_Spindash


; =============== S U B R O U T I N E =======================================

Player_TouchFloor:
		cmpi.b	#1,character_id(a0)
		beq.w	Tails_ResetOnFloor_Part2
		cmpi.b	#2,character_id(a0)
		beq.w	knuckles_floor_check

        	move.b	y_radius(a0),d0
		move.b	default_y_radius(a0),y_radius(a0)
		move.b	default_x_radius(a0),x_radius(a0)
		move.b	#AniIDSonAni_Walk,anim(a0)
		btst	#2,status(a0)
		beq.s	loc_121D8
		bclr	#2,status(a0)

		sub.b	default_y_radius(a0),d0
         	ext.w	d0


loc_121C4:
		move.w	d0,-(sp)
		move.b	angle(a0),d0
		addi.b	#$40,d0
		bpl.s	loc_121D2
		neg.w	(sp)

loc_121D2:
		move.w	(sp)+,d0
		add.w	d0,y_pos(a0)

loc_121D8:
		bclr	#1,status(a0)
		bclr	#5,status(a0)
		bclr	#4,status(a0)
		move.b	#0,jumping(a0)
		move.w	#0,(Chain_Bonus_counter).w
		move.b	#0,flip_angle(a0)
	        move.b	#0,flip_turned(a0)
	        move.b	#0,flips_remaining(a0)
           	move.b  #0,scroll_delay_counter(a0)
		tst.b	double_jump_flag(a0)
		beq.s	locret_12230
		tst.b	character_id(a0)
		bne.s	loc_1222A
		tst.b	(Super_Sonic_flag).w
		bne.s	loc_1222A
		btst	#Status_BublShield,status_secondary(a0)
		beq.s	loc_1222A
		jsr	BubbleShield_Bounce

loc_1222A:
		move.b	#0,double_jump_flag(a0)

locret_12230:
		rts
; End of function Player_TouchFloor

; ===========================================================================
; ---------------------------------------------------------------------------
; Sonic when he gets hurt
; ---------------------------------------------------------------------------
; loc_1B120: Obj_01_Sub_4:
Obj01_Hurt:
	tst.w	(Debug_mode_flag).w
	beq.s	Obj01_Hurt_Normal
	btst	#button_B,(Ctrl_1_Press).w
	beq.s	Obj01_Hurt_Normal
	move.w	#1,(Debug_placement_mode).w
	clr.b	(Control_Locked).w
	rts
; ---------------------------------------------------------------------------
; loc_1B13A:
Obj01_Hurt_Normal:
	tst.b	routine_secondary(a0)
	bmi.w	Sonic_HurtInstantRecover
	jsr	(ObjectMove).l
	addi.w	#$30,y_vel(a0)
	btst	#6,status(a0)
	beq.s	+
	subi.w	#$20,y_vel(a0)
+
	cmpi.w	#-$100,(Camera_Min_Y_pos).w
	bne.s	+
	move.w	(Screen_Y_wrap_value).w,d0
	and.w	d0,y_pos(a0)
+
	bsr.w	Sonic_HurtStop
	bsr.w	Sonic_LevelBound
	bsr.w	Sonic_RecordPos
	bsr.w	Sonic_Animate
	bra.w	Sonic_Load_PLC
	

; ===========================================================================
; loc_1B184:
Sonic_HurtStop:
	move.w	(Camera_Max_Y_pos).w,d0
	addi.w	#$E0,d0
	cmp.w	y_pos(a0),d0
	blt.w	JmpTo_KillCharacter
	bsr.w	Sonic_DoLevelCollision
	btst	#1,status(a0)
	bne.s	return_1B1C8
	moveq	#0,d0
	move.w	d0,y_vel(a0)
	move.w	d0,x_vel(a0)
	move.w	d0,inertia(a0)
	move.b	d0,obj_control(a0)
	move.b	#AniIDSonAni_Walk,anim(a0)
	subq.b	#2,routine(a0)	; => Obj01_Control
	move.b	#$78,invulnerable_time(a0)
	move.b	#0,spindash_flag(a0)

return_1B1C8:
	rts
; ===========================================================================
; makes Sonic recover control after being hurt before landing
; seems to be unused
; loc_1B1CA:
Sonic_HurtInstantRecover:
	subq.b	#2,routine(a0)	; => Obj01_Control
	move.b	#0,routine_secondary(a0)
	bsr.w	Sonic_RecordPos
	bsr.w	Sonic_Animate
	bra.w	Sonic_Load_PLC


; ===========================================================================

; ---------------------------------------------------------------------------
; Sonic when he dies
; ...poor Sonic
; ---------------------------------------------------------------------------

; loc_1B1E6: Obj_01_Sub_6:
Obj01_Dead:
    move.l  #DeathSonicActual,(a0)
	move.w  y_pos(a0),objoff_2E(a0)
DeathSonicActual:	
	tst.w	(Debug_mode_flag).w
	beq.s	+
	btst	#button_B,(Ctrl_1_Press).w
	beq.s	+
	move.w	#1,(Debug_placement_mode).w
	clr.b	(Control_Locked).w
	rts
+
     
	jsr	CheckGameOver
    move.w objoff_2E(a0),d0
	addi.w  #$80,d0 
	cmp.w  y_pos(a0),d0 
	bhs.s  .LesserThan
	jsr    ObjDisableDisplay
 .LesserThan:	
	jsr	(ObjectMoveAndFall).l


	
	clr.w    mapping_frame(a0)
	tst.w   y_vel(a0)
	bmi.s   +
        move.w   #1,UpdateDPLCFlags.w
        lea      CharactersAnimBuffer.w,a1
        move.w   #$1A*SonicSpriteSizeTable,(a1)	;Crashes the game in certain scenarioes
        move.l   a1,a5
        bsr.s    ++
        move.l   a5,a1
        move.w   #0,UpdateDPLCFlags.w
        rts

+
        bsr.w	Sonic_Animate
+
	bsr.w	Sonic_RecordPos
        addq.b  #1,SonicDeadFlag.w
	bra.w	Sonic_Load_PLC

        
	



; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_1B21C:
CheckGameOver:
	move.b	#1,(Scroll_lock).w
	move.b	#0,spindash_flag(a0)
	move.w	(Camera_Max_Y_pos).w,d0
	addi.w	#$100,d0
	cmp.w	y_pos(a0),d0
	bge.w	return_1B31A
	move.b	#8,routine(a0)	; => Obj01_Gone
	move.l  #Obj01,(a0)
	move.w	#60,restart_countdown(a0)
	addq.b	#1,(Update_HUD_lives).w	; update lives counter
	subq.b	#1,(Life_count).w	; subtract 1 from number of lives
	bne.s	Obj01_ResetLevel	; if it's not a game over, branch
	move.w	#0,restart_countdown(a0)
	move.l	#Obj39,(Reserved_object_3).w
	move.l	#Obj39,(Dynamic_Object_RAM).w
 	move.b	#0,(Reserved_object_3+mapping_frame).w
	move.b	#1,(Dynamic_Object_RAM+mapping_frame).w
	move.w	a0,(Reserved_object_3+parent).w
	clr.b	(Time_Over_flag).w
; loc_1B26E:
Obj01_Finished:
	clr.b	(Update_HUD_timer).w
;	clr.b	($FFFFFECA).w restoring this would uh clear something in sound driver lol
	move.b	#8,routine(a0)	; => Obj01_Gone
	PlaySfx  bgm_GameOver
;	move.w	#MusID_GameOver,d0
;	jsr	(PlayMusic).l
	moveq	#PLCID_GameOver,d0
	jmp	(LoadPLC).l
; End of function CheckGameOver

; ===========================================================================
; ---------------------------------------------------------------------------
; Sonic when the level is restarted
; ---------------------------------------------------------------------------
; loc_1B28E:
Obj01_ResetLevel:
	tst.b	(Time_Over_flag).w
	beq.s	Obj01_ResetLevel_Part2
	move.w	#0,restart_countdown(a0)
	move.l	#Obj39,(Reserved_object_3).w ; load Obj39 Reserved_object_3
	move.l	#Obj39,(Dynamic_Object_RAM).w ; load Obj39 Dynamic_Object_RAM
	move.b	#2,(Reserved_object_3+mapping_frame).w
	move.b	#3,(Dynamic_Object_RAM+mapping_frame).w
	move.w	a0,(Reserved_object_3+parent).w
	bra.s	Obj01_Finished
; ---------------------------------------------------------------------------
Obj01_ResetLevel_Part2:
	tst.w	(Two_player_mode).w
	beq.s	return_1B31A
	move.b	#0,(Scroll_lock).w
	move.b	#$A,routine(a0)	; => Obj01_Respawning
	move.w	(Saved_x_pos).w,x_pos(a0)
	move.w	(Saved_y_pos).w,y_pos(a0)
	move.w	(Saved_art_tile).w,art_tile(a0)
	move.w	(Saved_Solid_bits).w,top_solid_bit(a0)
	clr.w	(Ring_count).w
	clr.b	(Extra_life_flags).w
	move.b	#0,obj_control(a0)
	move.b	#5,anim(a0)
	move.w	#0,x_vel(a0)
	move.w	#0,y_vel(a0)
	move.w	#0,inertia(a0)
	move.b	#2,status(a0)
	move.b	#0,move_lock(a0)
	move.w	#0,restart_countdown(a0)

return_1B31A:
	rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Sonic when he's offscreen and waiting for the level to restart
; ---------------------------------------------------------------------------
; loc_1B31C: Obj_01_Sub_8:
Obj01_Gone:
	tst.w	restart_countdown(a0)
	beq.s	+
	subq.w	#1,restart_countdown(a0)
	bne.s	+
	move.w	#1,(Level_Inactive_flag).w
+
	rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Sonic when he's waiting for the camera to scroll back to where he respawned
; ---------------------------------------------------------------------------
; loc_1B330: Obj_01_Sub_A:
Obj01_Respawning:
	tst.w	(Camera_X_pos_diff).w
	bne.s	+
	tst.w	(Camera_Y_pos_diff).w
	bne.s	+
	move.b	#2,routine(a0)	; => Obj01_Control
+
	bsr.w	Sonic_Animate

	bra.w	Sonic_Load_PLC
	

; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to animate Sonic's sprites
; See also: AnimateSprite
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||
;SonAni_Duck: dc.w  $5,0 ;time,list
 ;            dc.b  $1  ; frame in that list
  ;           dc.w   0 ; list for next frame
   ;          dc.b  $2  ;frame in the prev list
    ;         dc.w  $FE,1 ; detect ani flags
; loc_1B350:
SonicGetRetainedFrames:
            lea      SonicRetainedAnimation.w,a3
            move.w   (a3)+,(a2)+ ; get map frame general

            bra.w   SonicAnimateAnimateFrames
PlayerSetHurtStatusTable:          ; POSSIBLITIES OF ANIMATION SCRIPT
            dc.b  $0,0,$80,$80,0,0,0,0,0,$80,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0
                              ; anid id for dash attack $20-30
            dc.b  $0,0,$0,$0,0,$80,0,$80,0,0,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0
            ; table repeats it self for saftey and bug reduced
            ; because of the ani id map
            dc.b  $0,0,$80,$80,0,0,0,0,0,$80,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0

            dc.b  $0,0,$0,$0,0,$80,0,$80,0,0,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0
            dc.b  $0,0,$0,$0,0,0,0,0,0,0,0,0,0,0,0,0


AnimationDebugger = 0
Animate_Sonic:
Sonic_Animate:
        
        lea     CharactersAnimBuffer.w,a2
        ;move.w	SonicMapFrameGeneral(a2),d0
	lea	(SonicAniData).l,a1
	moveq   #0,d0
	move.b   anim(a0),d0

	andi.b   #$7F,d0   ; dont by pass 80
	lea      PlayerSetHurtStatusTable(pc),a3
        move.b   (a3,d0.w),d1
        bne.s    .TriggerEffect
        tst.b    anim(a0) ; is this animation set to hurt enemy value ? ( wrong timing)
        bmi.s    .PanAnimation
        moveq    #$0,d1 ; set effect as hurtable
        bra.s    .TriggerEffect
    .PanAnimation:
        andi.b   #$7F,anim(a0)
        
 .TriggerEffect:
        tst.b    anim(a0) ; is the effect already set ?
        bmi.s    .EffectSkip     ; if so then no need to add 
        add.b    d1,anim(a0) ; set flag as in hurtable or not
		
   .EffectSkip:


     	cmp.b	next_anim(a0),d0	; has animation changed?
    	beq.s	.NoAnimationDiffrence		; if not, branch
     	move.b	d0,next_anim(a0)	; set to next animation
     	moveq   #0,d2
     	move.b	d2,anim_frame_duration(a0)
        move.w  V_SonicanimFrame(a2),d3
     	move.w	d2,V_SonicanimFrame(a2)
      	move.w  d2,SonicInitPushing.w
      	move.b  d2,DPLCFlagResett.w ; (if 0 resets mapping/dplc pointer then becomes 1 automatically) 
      	move.w  d2,UpdateDPLCFlags.w ; if its 0 then it doesnt use sonic_plc at all ( most of the time this is 1 ) ( if it is one then it clears to become 0 durring animation times )
		move.w	d2,(Sonic_Dust+objoff_48).w ; animation was changed so that means dont display dust particals 
      	addq.w  #5,d2
	    bclr	d2,status(a0)
    	move.l  SonicOriginalPallete.w,Normal_palette+$4.w  ; get 6 bytes
        move.l  SonicOriginalPallete+$4.w,Normal_palette+$8.w
 .NoAnimationDiffrence:
	    add.w   d0,d0
	    adda.w	(a1,d0.w),a1
       	move.w  (a1)+,d0   ;lower byte of this word becomes the timer
       	bmi.w   SonicAnimateWalking_Rolling
	    move.b	status(a0),d1
    	andi.b	#1,d1
    	andi.b	#$FC,render_flags(a0)
	    or.b	d1,render_flags(a0)
	    subq.b	#1,anim_frame_duration(a0)	; subtract 1 from frame duration
	    bpl.s	AnimationDelay			; if time remains, branch
		cmpi.w  #$7500,d0 ; ani frame durration flag controlled ? 
		blo.s   .AnimateAnimDurration ; if yes then do not set up a durration
        move.b  SonicLastAnimationDurration.w,d0 ; get customized durration 
        bpl.s   .AnimateAnimDurration
        moveq   #$0,d0  		; safetey cap 
	.AnimateAnimDurration:	
	    move.b	d0,anim_frame_duration(a0)	; load frame duration

SonicAnimateClac:
        ;tst.w    d3
        ;bmi.s    SonicGetRetainedFrames
SonicAnimateAnimateFrames:
      	move.w   V_SonicanimFrame(a2),d2
	    beq.s    Ani_IgnoreAdditon
    	adda.w    d2,a1
Ani_IgnoreAdditon:
	    move.w   (a1)+,(a2)
	    move.w   (a1)+,mapping_frame(a0)   ; only sonic uses such format cause he was adapted before the worded mapping frame this format exists to be easier for cpu
	
      	move.b    (a1)+,d6 
    
	;addq.w   #1,a1 ; skip 
	
	
 .NoColorFlash:	
         moveq    #0,d0
      	move.b   (a1)+,d0 ; trigger DMA flag
     	move.w   d0,d1
	     and.b    #$F0,d0  ; read digit X0

	    move.w   d0,UpdateDPLCFlags.w
       ;	if      AnimationDebugger = 1
       ; move.w   d0,DebugCamY2.w
       ; endif
        move.w   d1,d0
       	and.w    #7,d0 ;read only the	2nd digit 0X
      	move.b   d0,DPLCFlagResett.w ; if this is 0 animation will preform a mapping swap when listing has a dplc flag on
;	if      AnimationDebugger = 1
;	move.b   d0,DebugCamY1.w
;	move.w   mapping_frame+(a0),DebugCamX1.w  ; this is wrong
;	endif
	    move.w   (a1)+,d0
	    cmpi.w   #$FFF0,d0
        bhs.s     AnimationEndFF
        addq.w  #$6,V_SonicanimFrame(a2)
        ; xy y = DPLCFlagResett

AnimationDelay:
        tst.b     d6   
        beq.s    .NoColorFlash	
		 
   	
		jsr      SonicPalleteFlaher
		.NoColorFlash:
        rts

AnimationEndFF:
	;cmpi.w	#$FFFF,d0		; is the end flag = $FF ?
	      addq.w  #1,d0
	      bne.s	AnimationEndFE	; if not, branch
	      move.w	#0,V_SonicanimFrame(a2)	; restart the animation
	      clr.b   SpriteFrameCount(a0)


      	rts
AnimationEndFE:
        ;cmpi.w	#$FFFE,d0	; is the end flag = $FE ?
        addq.w  #1,d0
	    bne.s	AnimationEndFD	; if not, branch
	    move.w	(a1)+,d0	; read the next byte in the script  (animation scirpt to return to)
	    subq.w  #6,d0
	    sub.w	d0,V_SonicanimFrame(a2)	; jump back d0 bytes in the script
	    rts
        NOP 
    	rts
AnimationEndFD:
        addq.w  #1,d0
	    bne.s	AnimationEndCustom	; if not, branch
	    move.w	(a1)+,d0
        move.b  d0,anim(a0)	; read the next byte in the script  (animation scirpt to return to)
AnimationNoMore:
        rts
AnimationEndCustom:
        addq.w  #1,d0 ; is this animation ending with $FFFC ?
	    bne.s	AnimationNoMore	; if not, branch

        jmp     (a1) ; DYNAMIC CALL 

SonicAnimateWalking_Rolling:


        addq.w  #1,d0
	    bne.w	AnimationDoRoll	; if not, branch
SonicAnimateRollingAlone:
 
	moveq	#0,d0		; is animation walking/running?
	move.b	flip_angle(a0),d0	; if not, branch
	bne.w	return_1B4AC
	moveq	#0,d1
	move.b	angle(a0),d0	; get Sonic's angle
	bmi.s	+
	beq.s	+
	subq.b	#1,d0
+
	move.b	status(a0),d2
	andi.b	#1,d2		; is Sonic mirrored horizontally?
	bne.s	+		; if yes, branch
	not.b	d0		; reverse angle
+
	addi.b	#$10,d0		; add $10 to angle
	bpl.s	+		; if angle is $0-$7F, branch
	moveq	#3,d1
+
	andi.b	#$FC,render_flags(a0)
	eor.b	d1,d2
	or.b	d2,render_flags(a0)
	btst	#5,status(a0)
	bne.w	SonicAnimationPushing
	lsr.b	#4,d0		; divide angle by 16
	andi.b	#6,d0		; angle must be 0, 2, 4 or 6
	move.w	inertia(a0),d2
	bpl.s	loc_12700
	neg.w	d2

loc_12700:
		tst.b	status_secondary(a0)
		bpl.w	loc_1270A
		add.w	d2,d2

loc_1270A:

	lea	(SonAni_Run+2).l,a1	; use running animation
        moveq   #0,d5
	cmpi.w	#$600,d2		; is Sonic at running speed?
	bhs.s	.sonicRunningAnimation			; use running animation
	lea	(SonAni_Walk+2).l,a1	; if yes, branch
	

	moveq   #1,d5


.sonicRunningAnimation:
     
    cmpi.w  #$A00,d2 
	blo.s   .NotSuperRun
	moveq  #-$1,d5 
	lea	(SonAni_Run+2).l,a1	; use running animation ; uses regular ass running sprites scritpt 
	 
 .NotSuperRun:	

	add.b	d0,d0
	moveq   #0,d3
	move.b	d0,d3
	moveq	#0,d0
	moveq   #0,d1
	move.b	SpriteFrameCount(a0),d1 ; get frame count of this running script 

+
	movea.l a1,a3
	adda.w  d1,a1
    moveq   #0,d0  
	move.b	(a1),d0

	cmpi.b	#$F0,d0  ;  the value over $F0 ?
	bcs.s	+  ; lf less branch
	move.w	#0,V_SonicanimFrame(a2)
	clr.b   SpriteFrameCount(a0)



	move.b	(a3)+,d0



+


         tst.b   d5
		 bmi.s   .SuperRunFlagAct
         beq.s   .SonicRunningFlag
         move.w	#$0,(Sonic_Dust+objoff_48).w ; disable spin dash dust cuz we are done running
         lea    SonicAngelsWalkIndex(pc),a5
         move.w	 (a5,d3.w),d3
	     lea	 (a5,d3.w),a1
	     adda.w  d0,a1
         move.w  (a1)+,d1
         bra.s   NoAngleForRunning
 .SuperRunFlagAct: 
         lea    SonicSuperRunIndex(pc),a5
		  
		 bra.s  .UseSonicRunningdust
 .SonicRunningFlag:
         lea    SonicAngelsIndex(pc),a5
 .UseSonicRunningdust:		 
         move.w	(a5,d3.w),d3
	     lea	(a5,d3.w),a1
	     adda.w  d0,a1
         move.w  (a1)+,d1
		 move.b angle(a0),(Sonic_Dust+angle+1).w ; copies angles 
         move.b	#6,(Sonic_Dust+routine).w
	     move.b	#$15,(Sonic_Dust+mapping_frame).w
         moveq  #-$A,d5 ; write the flag for running and walking
	     btst   #0,render_flags(a0)
	     beq.s  .notflipped
         moveq  #$A,d5 ; write the flag for running and walking
 .notflipped:
         move.w	d5,(Sonic_Dust+objoff_48).w



NoAngleForRunning:
        move.w   d1,(a2)

	subq.b	#1,anim_frame_duration(a0)
	bpl.s	return_1B4AC

        neg.w	d2
	addi.w	#$800,d2
	bpl.s	+
	moveq	#0,d2
+
	lsr.w	#8,d2
	move.b	d2,anim_frame_duration(a0)	; modify frame duration
	move.w  #1,UpdateDPLCFlags.w ; trigger DMA
        clr.w  mapping_frame(a0)
        clr.b   DPLCFlagResett.w
        addq.w	#$6,V_SonicanimFrame(a2)		; modify frame number
        addq.b  #1,SpriteFrameCount(a0) ; add 1 to move in sprite scirpt 
 ;
return_1B4AC:
	rts
SonicAngelsWalkIndex:
                  dc.w  GetWalkingSpritesAddrForSonic-SonicAngelsWalkIndex ; angel normal
                  dc.w  GetWalkingSpritesAddrForSonic+$C-SonicAngelsWalkIndex       ; 45 degree ;$2
                  dc.w  GetWalkingSpritesAddrForSonic+$C-SonicAngelsWalkIndex    ; 45 degree  ;$4
                  dc.w  GetWalkingSpritesAddrForSonic+$C+$C+$C-SonicAngelsWalkIndex  ; 45 degree celling   ;$6
                  ; idfk what are the rest of values
                  dc.w  GetWalkingSpritesAddrForSonic+$C+$C-SonicAngelsWalkIndex     ;90 degree   $8
                  dc.w  GetWalkingSpritesAddrForSonic+$C-SonicAngelsWalkIndex      ;45 degree     ;$A
                  dc.w  GetWalkingSpritesAddrForSonic+$C+$C+$C-SonicAngelsWalkIndex  ;45 celling   ;$C

SonicAngelsIndex: dc.w  GetRunningSpritesAddrForSonic-SonicAngelsIndex ; angel normal
                  dc.w  GetRunningSpritesAddrForSonic+$8-SonicAngelsIndex       ; 45 degree ;$2
                  dc.w  GetRunningSpritesAddrForSonic+$8-SonicAngelsIndex    ; 45 degree  ;$4
                  dc.w  GetRunningSpritesAddrForSonic+$8+$8+$8-SonicAngelsIndex  ; 45 degree celling   ;$6
                  ; idfk what are the rest of values
                  dc.w  GetRunningSpritesAddrForSonic+$8+$8-SonicAngelsIndex     ;90 degree   $8
                  dc.w  GetRunningSpritesAddrForSonic+$8-SonicAngelsIndex      ;45 degree     ;$A
                  dc.w  GetRunningSpritesAddrForSonic+$8+$8+$8-SonicAngelsIndex  ;45 celling   ;$C
SonicSuperRunIndex: 		
                  dc.w  SonicSuperRunAddresses-SonicSuperRunIndex ; angel normal
                  dc.w  SonicSuperRunAddresses+$8-SonicSuperRunIndex       ; 45 degree ;$2
                  dc.w  SonicSuperRunAddresses+$8-SonicSuperRunIndex    ; 45 degree  ;$4
                  dc.w  SonicSuperRunAddresses+$8+$8+$8-SonicSuperRunIndex  ; 45 degree celling   ;$6
                  ; idfk what are the rest of values
                  dc.w  SonicSuperRunAddresses+$8+$8-SonicSuperRunIndex     ;90 degree   $8
                  dc.w  SonicSuperRunAddresses+$8-SonicSuperRunIndex      ;45 degree     ;$A
                  dc.w  SonicSuperRunAddresses+$8+$8+$8-SonicSuperRunIndex  ;45 celling   ;$C
				  
GetWalkingSpritesAddrForSonic:
                  dc.w  $24C,$25A,$268,$276,$284,$292; normal angle
                  dc.w  $2A0,$2AE,$2BC,$2CA,$2D8,$2E6 ; 45 degree
                  dc.w  $2F4,$302,$310,$31E,$32C,$33A ;90 degree
                  dc.w  $348,$356,$364,$372,$380,$38E;45 degree celling

GetRunningSpritesAddrForSonic:
             dc.w  $70,$7E,$8C,$9A ; normal angle
             dc.w  $A8,$B6,$C4,$D2  ; 45 degree
             dc.w $E0,$EE,$FC,$10A  ;90 degree
             dc.w $118,$126,$134,$142  ;45 degree celling
SonicSuperRunAddresses:
             dc.w  (SuperRunAnimation-UncFileAddresses),((SuperRunAnimation+$E)-UncFileAddresses),((SuperRunAnimation+$1C)-UncFileAddresses),((SuperRunAnimation+$2A)-UncFileAddresses) ; normal angle
			 ;   dc.w  $3AA,$3B8,$3C6,$3D4
             dc.w  $A8,$B6,$C4,$D2  ; 45 degree
             dc.w $E0,$EE,$FC,$10A  ;90 degree
             dc.w $118,$126,$134,$142  ;45 degree celling
           			 
	;bra.w     Ani_IgnoreAdditon



AnimationDoRoll:

   ; addq.w  #1,d0 ; is this pushing animation flag ? 
	;bne.s   SonicAnimationPushing ; if so then push dumbass 
	subq.b	#1,anim_frame_duration(a0)	; subtract 1 from frame duration
	bpl.w	AnimationDelay			; if time remains, branch
	addq.w  #1,d0
	bne.s	SonicAnimationPushing	; if not, branch

	mvabs.w	inertia(a0),d2

	lea	(SonAni_Roll2+2).l,a1

	cmpi.w	#$400,d2
	blo.s	+
	move.w  #$400,d2
	;lea	(SonAni_Roll+2).l,a1


+
	neg.w	d2
	addi.w	#$400,d2
	bpl.s	+
	moveq	#0,d2
+
	lsr.w	#8,d2
	move.b	d2,anim_frame_duration(a0)
	move.b	status(a0),d1
	andi.b	#1,d1
	andi.b	#$FC,render_flags(a0)
	or.b	d1,render_flags(a0)

	;move.w  (a1)+,d4  ; get timer
	;moveq   #0,d4   ; clear what we got
        bsr.w   SonicAnimateClac
       	move.w  #1,UpdateDPLCFlags.w ; trigger DMA
        clr.w  mapping_frame(a0)
        clr.b   DPLCFlagResett.w
        rts






SonicAnimationPushing:

       	subq.b	#1,anim_frame_duration(a0)	; subtract 1 from frame duration
	bpl.w	AnimationDelay			; if time remains, branch
        tst.w   SonicInitPushing.w
        bne.s   +
        move.w  #$1B*SonicSpriteSizeTable,(a2)
        moveq   #0,d2
        move.w   d2,mapping_frame(a0)
        move.b   d2,DPLCFlagResett.w
        move.w	 d2,(Sonic_Dust+objoff_48).w
        move.w	 d2,V_SonicanimFrame(a2)
        clr.b   SpriteFrameCount(a0)
        addq.w   #1,d2
       	move.w   d2,UpdateDPLCFlags.w
       	move.w   d2,SonicInitPushing.w
       	rts
+
	move.w	inertia(a0),d2
	bmi.s	+
	neg.w	d2
+
	addi.w	#$800,d2
	bpl.s	+
	moveq	#0,d2
+
	lsr.w	#6,d2
	move.b	d2,anim_frame_duration(a0)
	lea	SonAni_Push+$2(pc),a1

	move.b	status(a0),d1
	andi.b	#1,d1
	andi.b	#$FC,render_flags(a0)
	or.b	d1,render_flags(a0)
	move.w   V_SonicanimFrame(a2),d2
	beq.s    +
	adda.w    d2,a1
+
	move.w   (a1)+,(a2)
	move.w   (a1)+,mapping_frame(a0)
	addq.w   #1,a1 
        moveq    #0,d0
	move.b   (a1)+,d0 ; trigger DMA flag
	move.w   d0,UpdateDPLCFlags.w
	and.w    #7,d0 ;read only the	2nd digit
	move.b   d0,DPLCFlagResett.w ; if this is 0 animation will preform a mapping swap when listing has a dplc flag on
	move.w   (a1)+,d0
	cmpi.w   #$FFF0,d0
        bhs.s     +
        addq.w  #$6,V_SonicanimFrame(a2)
        rts
+
        clr.w   SonicInitPushing.w
        bra.w   AnimationEndFF

;	tst.w	(Play_Style).w	; is the flag set to  'trs2 '?
;	beq.s	+
 ;       lea	(Sonic2AniData).l,a1
;+
;	tst.b	(Super_Sonic_flag).w
;	beq.s	+
;	lea	(SuperSonicAniData).l,a1
;+
;	moveq	#0,d0
;	move.b	anim(a0),d0
;	cmp.b	next_anim(a0),d0	; has animation changed?
;	beq.s	SAnim_Do		; if not, branch
;	move.b	d0,next_anim(a0)	; set to next animation
;	move.w	#0,V_SonicanimFrame(a2)	; reset animation frame
;;	move.b	#0,anim_frame_duration(a0)	; reset frame duration
;	bclr	#5,status(a0)
; loc_1B384:
;SAnim_Do:
;	add.w	d0,d0
;	adda.w	(a1,d0.w),a1	; calculate address of appropriate animation script

;;	move.w	(a1),d0
;	bmi.w	SAnim_WalkRun	; if animation is walk/run/roll/jump, branch
;	move.b	status(a0),d1
;;	andi.b	#1,d1
;	andi.b	#$FC,render_flags(a0)
;	or.b	d1,render_flags(a0)
;	subq.b	#1,anim_frame_duration(a0)	; subtract 1 from frame duration
;;	bpl.s	SAnim_Delay			; if time remains, branch
;	move.b	d0,anim_frame_duration(a0)	; load frame duration
;;; loc_1B3AA:
;SAnim_Do2:
;	moveq	#0,d1
;	move.w	V_SonicanimFrame(a2),d1	; load current frame number
;	move.w  d1,d0
;	add.w   d0,d0
 ;       add.w   d1,d1
;	add.w	d1,d1
;	add.w   d0,d1   ;0 list,2frame,3unused,4ff,6
 ;       move.w	6(a1,d1.w),d0		; read sprite list from script
;	cmpi.w	#$F0,d0 ;edited
;	bhs.s	SAnim_End_FF		; if animation is complete, branch

;     bsr.s  SAnim_Next
	;add.w   d1,d1
 ;      move.b	2(a1,d1.w),d0		; read sprite number from script
;	bra.s  SAnim_Next_Byte
; loc_1B3BA:
;SAnim_Next:
 ;       move.w	d0,SonicMapFrameGeneral(a2)	; load sprite number
        ;addq.b	#1,anim_frame(a0)	; go to next frame
 ;       rts
;SAnim_Next_Byte:
 ;       move.b  d0,mapping_frame(a0)
;	addq.w	#$6,V_SonicanimFrame(a2)	; go to next frame
; return_1B3C2:
;SAnim_Delay:
;	rts
; ===========================================================================
; loc_1B3C4:
;SAnim_End_FF:
;	cmpi.w	#$FF,d0		; is the end flag = $FF ?
;	bne.s	SAnim_End_FE	; if not, branch
;	move.w	#0,V_SonicanimFrame(a2)	; restart the animation
;	move.w	2(a1),d0	; read sprite list
;	bsr.s	SAnim_Next
;;	move.b	4(a1),d0	; read sprite number
;	bra.s	SAnim_Next_Byte
; ===========================================================================
;; loc_1B3D4:
;SAnim_End_FE:
;	cmpi.w	#$FE,d0	; is the end flag = $FE ?
;	bne.s	SAnim_End_FD	; if not, branch
;;        add.w   d1,d1
 ;;;       add.w   d1,d1
;	move.w	0(a1,d1.w),d0	; read the next byte in the script  (animation scirpt to return to)
;;	sub.w	d0,V_SonicanimFrame(a2)	; jump back d0 bytes in the script
;	sub.w	d0,d1
;	move.b	2(a1,d1.w),d0	; read sprite number
;	bsr.s  	SAnim_Next_Byte
 ;      	move.w	4(a1,d1.w),d0	; read list number
;	bra.s	SAnim_Next
 ;
; ===========================================================================
; loc_1B3E8:
;SAnim_End_FD:
;	cmpi.w	#$FD,d0			; is the end flag = $FD ?
;	bne.s	SAnim_End		; if not, branch
;	move.w	6(a1,d1.w),d0
 ;       move.b   d0,anim(a0)	; read next byte, run that animation
; ;return_1B3F2:
;SAn;im_End:
;	rts
; ===========================================================================
; loc_1B3F4:
;SAnim_WalkRun:
;	cmpi.w	#$FF,d0		; is the start flag = $FF ?
;	bne.w	SAnim_Roll	; if not, branch
;	moveq	#0,d0		; is animation walking/running?
;	move.b	flip_angle(a0),d0	; if not, branch
;;	bne.w	SAnim_Tumble
;	moveq	#0,d1
;	move.b	angle(a0),d0	; get Sonic's angle
;	bmi.s	+
;	beq.s	+
;	subq.b	#1,d0
;+;;
;	move.b	status(a0),d2
;	andi.b	#1,d2		; is Sonic mirrored horizontally?
;;	bne.s	+		; if yes, branch
;	not.b	d0		; reverse angle
;+
;	addi.b	#$10,d0		; add $10 to angle
;	bpl.s	+		; if angle is $0-$7F, branch
;	moveq	#3,d1
;+
;	andi.b	#$FC,render_flags(a0)
;	eor.b	d1,d2
;	or.b	d2,render_flags(a0)
;	btst	#5,status(a0)
;	bne.w	SAnim_Push
;;	lsr.b	#4,d0		; divide angle by 16
;	andi.b	#6,d0		; angle must be 0, 2, 4 or 6
;	mvabs.w	inertia(a0),d2	; get Sonic's "speed" for animation purposes
 ;   if status_sec_isSliding = 7
;	tst.b	status_secondary(a0)
;	bpl.w	+
;    else
;	btst	#status_sec_isSliding,status_secondary(a0)
;	beq.w	+
 ;   endif
;	add.w	d2,d2
;+;
  ;


;	tst.b	(Super_Sonic_flag).w
;	bne.s	SAnim_Super
;	lea	(SonAni_Run).l,a1	; use running animation
;	tst.w	(Play_Style).w	; is the flag set to  'trs2 '?
;;	beq.s	+			; if not, branch
;	lea	(AniSonic01).l,a1	; use running animation
;+
;	cmpi.w	#$600,d2		; is Sonic at running speed?
;	bhs.s	+			; use running animation
;	lea	(SonAni_Walk).l,a1	; if yes, branch
;	add.b	d0,d0
;	tst.w	(Play_Style).w	; is the flag set to  'trs2 '?
;	beq.s	+
;	lea	(AniSonic00).l,a1	; if yes, branch
;;	add.b	d0,d0
;+ ;
;	add.b	d0,d0
;	move.b	d0,d3
;	moveq	#0,d1
;	move.w	V_SonicanimFrame(a2),d1
;	move.b	4(a1,d1.w),d0
;	move.w	2(a1,d1.w),d4
;	cmpi.b	#-1,d0
;;	bne.s	+
;	move.w	#0,V_SonicanimFrame(a2)
;	move.b	4(a1),d0
;	move.w	2(a1),d4
;+;
;	move.b	d0,mapping_frame(a0)
;	move.w	d4,SonicMapFrameGeneral(a2)
;	add.b	d3,mapping_frame(a0)
;	subq.b	#1,anim_frame_duration(a0)
;	bpl.s	return_1B4AC
;	neg.w	d2
;	addi.w	#$800,d2
;	bpl.s	+
;;	moveq	#0,d2
;+
;	lsr.w	#8,d2
;	move.b	d2,anim_frame_duration(a0)	; modify frame duration
;	addq.w	#$6,V_SonicanimFrame(a2)		; modify frame number
 ;
;return_1B4AC:
;	rts
; ===========================================================================
; loc_1B4AE:
;SAnim_Super:

; ===========================================================================
; loc_1B520:
;SAnim_Tumble:
;	move.b	flip_angle(a0),d0
;	moveq	#0,d1
;	move.b	status(a0),d2
;	andi.b	#1,d2
;	bne.s	SAnim_Tumble_Left
 ;
;	andi.b	#$FC,render_flags(a0)
;	addi.b	#$B,d0
;	divu.w	#$16,d0
;	addi.b	#$31,d0
;	move.b	d0,SonicMapFrameGeneral(a2)
;;	move.b	#0,anim_frame_duration(a0)
;	rts
; ===========================================================================
; loc_1B54E:
;SAnim_Tumble_Left:
;	andi.b	#$FC,render_flags(a0)
;	tst.b	flip_turned(a0)
;	beq.s	loc_1B566
;;	ori.b	#1,render_flags(a0)
;	addi.b	#$B,d0
;	bra.s	loc_1B572
; ===========================================================================

;loc_1B566:
;	ori.b	#3,render_flags(a0)
;	neg.b	d0
;	addi.b	#$8F,d0
 ;
;lo;;c_1B572:
;	divu.w	#$16,d0
;	addi.b	#$31,d0
;	move.w	d0,SonicMapFrameGeneral(a2)
;	move.b	#0,anim_frame_duration(a0)
;	rts
;; ===========================================================================
; loc_1B586:

; ===========================================================================

;SAnim_Push:
;	subq.b	#1,anim_frame_duration(a0)	; subtract 1 from frame duration
;	bpl.w	SAnim_Delay			; if time remains, branch
;	move.w	inertia(a0),d2
;	bmi.s	+
;	neg.w	d2
;+
;	addi.w	#$800,d2
;	bpl.s	+
;	moveq	#0,d2
;+
;	lsr.w	#6,d2
;	move.b	d2,anim_frame_duration(a0)
;	lea	(SonAni_Push).l,a1
;	tst.w	(Play_Style).w	; is the flag set to  'trs2 '?
;	beq.s	+			; if not, branch
;	lea	(AniSonic04).l,a1
;+
;	tst.b	(Super_Sonic_flag).w
;	beq.s	+
;	lea	(SupSonAni_Push).l,a1
;+
;;	move.b	status(a0),d1
;	andi.b	#1,d1
;	andi.b	#$FC,render_flags(a0)
;	or.b	d1,render_flags(a0)
;'	bra.w	SAnim_Do2
; ===========================================================================

; ---------------------------------------------------------------------------
; Animation script - Sonic
; ---------------------------------------------------------------------------
; off_1B618:
SonicAniData:			offsetTable
SonAni_Walk_ptr:		offsetTableEntry.w SonAni_Walk		;  0 ;   0
SonAni_Run_ptr:		        offsetTableEntry SonAni_Run		;  1 ;   1
SonAni_Roll_ptr:		offsetTableEntry.w SonAni_Roll		;  2 ;   2
SonAni_Roll2_ptr:		offsetTableEntry.w SonAni_Roll2		;  3 ;   3
SonAni_Push_ptr:		offsetTableEntry.w SonAni_Push		;  4 ;   4
SonAni_Wait_ptr:		offsetTableEntry.w SonAni_Wait		;  5 ;   5
SonAni_Balance_ptr:		offsetTableEntry.w SonAni_Balance	;  6 ;   6
SonAni_LookUp_ptr:		offsetTableEntry.w SonAni_LookUp	;  7 ;   7
SonAni_Duck_ptr:		offsetTableEntry.w SonAni_Duck		;  8 ;   8
SonAni_Spindash_ptr:		offsetTableEntry.w SonAni_Spindash	;  9 ;   9
SonAni_Blink_ptr:		offsetTableEntry.w SonAni_Null;SonAni_Blink		; 10 ;  $A
SonAni_GetUp_ptr:		offsetTableEntry.w SonAni_Null ; SonAni_GetUp		; 11 ;  $B
SonAni_Balance2_ptr:		offsetTableEntry.w SonAni_Balance2	; 12 ;  $C
SonAni_Stop_ptr:		offsetTableEntry.w SonAni_Stop		; 13 ;  $D
SonAni_Float_ptr:		offsetTableEntry.w SonAni_Null  ;SonAni_Float		; 14 ;  $E
SonAni_Float2_ptr:		offsetTableEntry.w SonAni_Null;SonAni_Float2	; 15 ;  $F
SonAni_Spring_ptr:		offsetTableEntry.w SonAni_SpringInit	; 16 ; $10
SonAni_Hang_ptr:		offsetTableEntry.w SonAni_hanging		; 17 ; $11
SonAni_Dash2_ptr:		offsetTableEntry.w SonAni_Null ;SonAni_Dash2		; 18 ; $12
SonAni_Dash3_ptr:		offsetTableEntry.w SonAni_Null ;SonAni_Dash3		; 19 ; $13
SonAni_Hang2_ptr:		offsetTableEntry.w SonAni_hanging	; 20 ; $14 ; or something
SonAni_Bubble_ptr:		offsetTableEntry.w SonAni_Null ;SonAni_Bubble	; 21 ; $15  ; repeating animations
SonAni_DeathBW_ptr:		offsetTableEntry.w SonAni_Null ;SonAni_DeathBW	; 22 ; $16
SonAni_Drown_ptr:		offsetTableEntry.w SonAni_Null ;SonAni_Drown		; 23 ; $17
SonAni_Death_ptr:		offsetTableEntry.w SonAni_Death		; 24 ; $18
SonAni_Hurt_ptr:		offsetTableEntry.w SonAni_Hurt		; 25 ; $19
SonAni_Hurt2_ptr:		offsetTableEntry.w SonAni_Hurt		; 26 ; $1A
SonAni_Slide_ptr:		offsetTableEntry.w SonAni_Null ;SonAni_Slide		; 27 ; $1B
SonAni_Victory_ptr:		offsetTableEntry.w SonicVictory ;SonAni_Blank		; 28 ; $1C
SonAni_Balance3_ptr:		offsetTableEntry.w SonAni_Balance3	; 29 ; $1D
SonAni_Balance4_ptr:		offsetTableEntry.w SonAni_Balance4	; 30 ; $1E
SupSonAni_Transform_ptr:	offsetTableEntry.w SupSonAni_Transform	; 31 ; $1F
SonAni_Unfold_Ptr:              offsetTableEntry.w SonicAnimateUnFold	       ; 32 ; $20
SonAni_laugh_ptr:		offsetTableEntry.w SonicLaugh ;SonAni_LieDown	; 33 ; $21
SonAni_unused_victory:		offsetTableEntry.w SonAni_Null	; 34 ; $22 unused
SonAni_slideInEHZ_ptr:	        offsetTableEntry.w SonAni_Null;SonAni_sliding	; 35 ; $23
SonAni_ehz_ptr:                offsetTableEntry.w SonAni_Null;AniSonic24 ;SonAni_EHZ                 ;$24
SonAni_S_To_C_ptr               dc.w   SonAniFromStandToCurl-SonicAniData            ;$25
SonAniDoneInitSpring:           dc.w   SonAni_SpringFinal-SonicAniData            ;$26          ;unused
SonAni_QuickDashptr:		        offsetTableEntry.w SonAni_QuickDash;Sonic_victory              ;$27
;timer(byte) ,sprite list(word),frames(byte),end
SonAni_Null:    dc.w  $0, $0
               dc.b    0
               dc.b   0
               dc.w    $FFFF;s3
               even
SonAniFromStandToCurl
                dc.w  $2 ; time

                dc.w  $E ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    0 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $10   ; trigger DMA and if possible clear DPLC settings  ( its okay to read map frame as 0 here since we are reading NEW DPLC + its animation starts at 0 )

                dc.w  $E ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    $1*2 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $11   ; trigger DMA and if possible clear DPLC settings

                dc.w  $E ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    $2*$2 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $11   ; trigger DMA and if possible clear DPLC settings

                dc.w  $E ; timer , list (refrence in Sonic_Load_PLC)
                dc.w  $2*$2 ; mapping_frame sst
                dc.b   0
                dc.b   $11   ; trigger DMA and if possible clear DPLC settings


                dc.w  $E ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    $3*$2 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $11   ; trigger DMA and if possible clear DPLC settings

                dc.w  $E ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    $4*$2 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $11   ; trigger DMA and if possible clear DPLC settings

                dc.w  $E ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    $5*$2 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $11   ; trigger DMA and if possible clear DPLC settings ( you have to keep the 1 in order to have DPLC not resetting resulting in map frame reading 0

               dc.w    $FFFD,AniIDSonAni_Roll+$80
               even
SonAni_Walk:	dc.w  $FFFF
                dc.b  $0
                dc.b  $2
                dc.b  $4
                dc.b  $6
                dc.b  $8
                dc.b  $A
              ;  dc.b  $C
              ;  dc.b  $E

               dc.b   $FF,$FF, $FF, $FF, $FF, $FF
               even
SonAni_Run:    dc.w  $FFFF
               dc.b  $0;70 ; timer , list (refrence in Sonic_Load_PLC)

               dc.b  $2;7E ; timer , list (refrence in Sonic_Load_PLC)

               dc.b  $4;8C ; timer , list (refrence in Sonic_Load_PLC)


               dc.b  $6;9A ; timer , list (refrence in Sonic_Load_PLC)

               dc.b  $0;70 ; timer , list (refrence in Sonic_Load_PLC)

               dc.b  $2;7E ; timer , list (refrence in Sonic_Load_PLC)
               dc.b   $FF,$FF, $FF, $FF, $FF, $FF
               ;dc.b $FF,$2D,$2E,$2F,$30,$FF,$FF,$FF,$FF,$FF
               even
SonAni_Roll2:
SonAni_Roll:
                dc.w  $FFFE

             ;  dc.w  $54 ; timer , list (refrence in Sonic_Load_PLC)
             ;  dc.b    0 ; mapping_frame sst
             ;  dc.b   $10   ; trigger DMA and if possible clear DPLC settings
               dc.w  $1C ; timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $1 ; flash or not 
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings

               dc.w  $2A ; timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $1 ; unused
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings


               dc.w  $38 ; timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $1 ; unused
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings

               dc.w  $46 ; timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $1 ; unused
               dc.b  $10   ; trigger DMA and if possible clear DPLC settings

               dc.w  $62 ; timer , list (refrence in Sonic_Load_PLC) ( how tf was roll frame 5 unused lmao
               dc.w    0 ; mapping_frame sst
               dc.b   $1 ; unused
               dc.b   $10   ; unused

           ;     dc.w  $54 ; timer , list (refrence in Sonic_Load_PLC)  (blanked )
           ;    dc.b    0 ; mapping_frame sst
           ;    dc.b   $10   ; trigger DMA and if possible clear DPLC settings




            ;   dc.w  $54 ; timer , list (refrence in Sonic_Load_PLC)
           ;    dc.b    0 ; mapping_frame sst
             ;  dc.b  $10   ; trigger DMA and if possible clear DPLC settings



              ; dc.w  $54 ; timer , list (refrence in Sonic_Load_PLC)
              ; dc.b    0 ; mapping_frame sst
              ; dc.b   $10   ; trigger DMA and if possible clear DPLC settings




               dc.w    $FFFF   ; whatever is in here
               even
               ;dc.b  $FE, $96, $97, $96, $98, $96, $99, $96, $9A, $FF ;s3

	;dc.b  $FE, $96, $97, $96, $98, $96, $99, $96, $9A, $FF ;s3
SonAni_Push:   dc.w  $FFFD, $1B*SonicSpriteSizeTable
               dc.w    0
               dc.b   $0 ; unused
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings

               dc.w  $1C*SonicSpriteSizeTable ; timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $0 ; unused
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings

               dc.w  $1D*SonicSpriteSizeTable ; timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $0 ; unused
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings

               dc.w  $1E*SonicSpriteSizeTable ; timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $0 ; unused
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings

               dc.w    $FFFF
               even
SonAni_Wait:   dc.w   $0005
               dc.w    $0  ; list is 0 and 0 usually means we are using the orignal format
               dc.w    $00    ; frame
               dc.b    $0 ; unused
               dc.b    $10  ; trigger dma
               SonAniQeue 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
               SonAniQeue 0,0,0,0,1,1,0,0,0,0,0,0,0,0,0,0
               SonAniQeue 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
               SonAniQeue 0,0,0,1,1,1,1,$A,$A,$A,$A,$A,2,2,3,3
               SonAniQeue 2,2,3,3,2,2,3,3,2,2,3,3,2,2,3,3
               dc.w    $FFFF
               even
            ;dc.b    5, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA
            ;dc.b  $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA
            ;dc.b  $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA, $BA
	    ;dc.b  $BA, $BA, $BA, $BB, $BC, $BC, $BD, $BD, $BE, $BE, $BD, $BD, $BE, $BE, $BD, $BD
	    ;dc.b  $BE, $BE, $BD, $BD, $BE, $BE, $BD, $BD, $BE, $BE, $BD, $BD, $BE, $BE, $BD, $BD
    	    ;dc.b  $BE, $BE, $BD, $BD, $BE, $BE, $BF, $BF, $C0, $BF, $C0, $BF, $C0, $C0, $BF, $C0
            ;dc.b  $C0, $C0, $C2, $C2, $C2, $C2, $C2, $C2, $FF
SonAni_Balance3:
SonAni_Balance4:
SonAni_Balance2:
SonAni_Balance:
               dc.w  $000A
               dc.w   $0
               dc.w   $0
               dc.b   $0 ; unused
               dc.b   $10 ; refresh DPLC
  SonicBalanceLoopSrtart:
               dc.w     $0
               dc.w     $B*$2    ; init reset
               dc.b     $0 ; unused
               dc.b     $11 ; dont trigger dma nor do a rest for animations

               dc.w     $0
               dc.w     $C*$2    ; init reset
               dc.b    $0 ; unused
               dc.b     $11 ; dont trigger dma nor do a rest for animations
 SonicBalanceLoopEnd:
               dc.w    $FFFE,SonicBalanceLoopEnd-SonicBalanceLoopSrtart
              ;dc.b    7, $A4, $A5, $A6, $FF;s3

SonAni_LookUp:
               dc.w   $4, $0
               dc.w     $4*$2    ; frame
               dc.b    $0 ; unused
               dc.b     $10 ;trigger DMA and init new set of mappings

               dc.w     $0
               dc.w     $4*$2    ; init reset
               dc.b     $0 ; unused
               dc.b     $11 ; trigger DMA and reset maps when possible
SonicLookUpRepeatAnimStart:
               dc.w     $0
               dc.w     $5*$2    ; init reset
               dc.b    $0 ; unused
               dc.b     $11 ; dont trigger dma nor do a rest for animations
SonicLookUpRepeatAnimEnd:
               dc.w    $FFFE,SonicLookUpRepeatAnimEnd-SonicLookUpRepeatAnimStart
SonAni_QuickDash:   ; this animation doesnt need you to set it back since its already inited without the look up animation ( triggering before look up may cause an error )
               dc.w   $7519 
SonicAniQuickDashRepeatStart:

		        ;(SuperRunAnimation-UncFileAddresses),((SuperRunAnimation+$E)-UncFileAddresses),((SuperRunAnimation+$1C)-UncFileAddresses),((SuperRunAnimation+$2A)-UncFileAddresses)
		       dc.w  (QuickDashAnimation-UncFileAddresses); timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $1 ; flash or not 
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings
		       dc.w  ((QuickDashAnimation+$E)-UncFileAddresses); timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $1 ; flash or not 
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings
	            dc.w  ((QuickDashAnimation+$1C)-UncFileAddresses); timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $1 ; flash or not 
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings
			   dc.w  ((QuickDashAnimation+$2A)-UncFileAddresses); timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $1 ; flash or not 
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings
SonicAniQuickDashRepeatEnd:
               dc.w    $FFFC
               dc.w    $4EF9
               dc.l    SonicAnimateQuickDash
               dc.w    SonicAniQuickDashRepeatEnd-SonicAniQuickDashRepeatStart  ;end
SonicAnimateQuickDash:
            ; animation to speed things up 
			; one of a kind block of code 
            addq.w  #$6,a1 ; skip the jmp code
            move.w	(a1)+,d0	; read the next byte in the script  (animation scirpt to return to)
	        subq.w  #6,d0
			tst.b   SonicLastAnimationDurration.w 
			bpl.s   .HasDurration
			move.b  #$E,anim_frame_duration(a0) 
            move.b  #$E,SonicLastAnimationDurration.w  			
			bra.s   .CountinueAniReset
	.HasDurration:		
			move.b  SonicLastAnimationDurration.w,anim_frame_duration(a0) 
			subq.b  #2,SonicLastAnimationDurration.w ; speed up animation all of the sudden 
		.CountinueAniReset:	
	        sub.w	d0,V_SonicanimFrame(a2)	; jump back d0 bytes in the script
			move.b   #$0,SonicPalFrame.w ; make it skip timer ( this is only reached at an end of script so it makes it flash fast ( no need for a really long timer)
            jmp   SonicPalleteFlaher
;dc.b    5, $C3, $C4, $FE,   0; s3

SonAni_Duck: dc.w  $5
             dc.w 0
             dc.w  $1*$2 ;frame
             dc.b   $0 ; unused
             dc.b  $10 ;trigger DMA and init new set of mappings

             dc.w 0
             dc.w  $D*$2
             dc.b   $0 ; unused
             dc.b  $11 ;trigger DMA alone dont reset DPLC settings
 DuckResetLengthStart:
             ; this is another animation
             dc.w   0 ; list
             dc.w  $E*$2  ;frame in that list
             dc.b   $0 ; unused
             dc.b  $11 ;trigger DMA alone dont reset DPLC settings
 DuckResetLengthEnd:
             dc.w  $FFFE,DuckResetLengthEnd-DuckResetLengthStart ; anim frame to stay still on

  ;dc.w  $5, $1,$2, $FE,1  ; old format
 ;dc.b    5, $9B, $9C, $FE,   0;s3 duck  ; og format




      ;dc.b    5, $A0, $A2, $A3, $FF

             ; dc.b  x,y
             ;  x use sonic 3 plc but check if you want to shift to  a new plc setting
             ; y ; let us through listing
SonAni_Stop: dc.w  $3, $0 ; time,list
               dc.w    7*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $10     ; ; we want to delay this for a single frame ; so set dplc flag to sonic 3 old but do not update dma
SonAniResetableFrames:
               dc.w   $0 ; time,list
               dc.w    7*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11     ; trigger dplc settings mode
               dc.w   $0 ; time,list
               dc.w    $8*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11      ; trigger dplc settings mode
               dc.w   $0 ; time,list
               dc.w    $9*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11      ;; trigger dplc settings mode
SonAniResetableFramesStopping_End
               dc.w    $FFFE,SonAniResetableFramesStopping_End-SonAniResetableFrames  ; keep repeating the last $C bytes of animation
;dc.b    3, $9D, $9E, $9F, $A0, $FD,   0          ;dc.b    5, $A0, $A2, $A3, $FF; halt/skidding animation sonic on edge anim
SonicLaugh:
               dc.w  $6, $0 ; time,list
               dc.w    $20*$2    ; frame
               dc.b   $0 ; flash or not 
               dc.b   $10      ; X ( this doesnt reset for a frame as we are already at the correct dplc 
	SonicLaughSet:		   
			   dc.w   $0 ; list
               dc.w    $20*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)
			   dc.w   $0 ; list
               dc.w    $21*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)
			   SonicLaughEnd:
			   dc.w    $FFFE,SonicLaughEnd-SonicLaughSet
			   even 
SonicVictory:
               dc.w  $6, $0 ; time,list
               dc.w    $1E*$2    ; frame
               dc.b   $0 ; flash or not 
               dc.b   $10      ; X ( this doesnt reset for a frame as we are already at the correct dplc 
	SonicVictoryStart:		   
			   dc.w   $0 ; list
               dc.w    $1E*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)
			   dc.w   $0 ; list
               dc.w    $1F*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)
			   SonicVictoryStartEnd:
			   dc.w    $FFFE,SonicVictoryStartEnd-SonicVictoryStart
			   even 			   
SonAni_Spindash:
               dc.w  $3
			   dc.w  $0 ; time,list
               dc.w    $28*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11      ; X ( this doesnt reset for a frame as we are already at the correct dplc 
               dc.w  $0 ; time,list
               dc.w    $29*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11      ; X ( this doesnt reset for a frame as we are already at the correct dplc 			   
	SonicSpinDashSet:		   
               dc.w  $0 ; time,list
               dc.w    $22*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11      ; X ( this doesnt reset for a frame as we are already at the correct dplc 
			   
			   dc.w   $0 ; list
               dc.w    $23*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $11      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)
			 
			 	dc.w   $0 ; list
               dc.w    $24*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $21      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)
			 
			 	dc.w   $0 ; list
               dc.w    $25*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $21      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)
			 
			 	dc.w   $0 ; list
               dc.w    $26*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $21      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)
			 
			 	dc.w   $0 ; list
               dc.w    $27*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $21      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)
	SonicSpindashEnd:		 
               dc.w    $FFFE,SonicSpindashEnd-SonicSpinDashSet
SonAni_SpringInit: dc.w  $0, $0 ; time,list
               dc.w    $6*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $20      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)

               dc.w    $FFFD,AniIDSonAni_SonicSpringAnimate  ;end
SonAni_SpringFinal:
               dc.w  $2F, $0 ; time,list
               dc.w    $6*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $24      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)
               dc.w    $0 ;   list
               dc.w    $6*$2    ; frame
               dc.b   $0 ; unused
               dc.b   $24      ; X update sprite plc,YDplc Ressett fLag  (sprites are resetted in this bit <mappings to be exact>)

               dc.w    $FFFC
               dc.w    $4EF9
               dc.l    SonicAnimateAfterSpring  ;end
SonicAnimateAfterSpring:
               move.b  #AniIDSonAni_UnFold,anim(a0)
               rts
SonicAnimateUnFold:
                dc.w  $2 ; time
                dc.w  $1C ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    0 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $10   ; trigger DMA and if possible clear DPLC settings
                dc.w  $2A ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    0 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $10   ; trigger DMA and if possible clear DPLC settings

               dc.w  $38 ; timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst
               dc.b   $0 ; unused
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings
               dc.w  $46 ; timer , list (refrence in Sonic_Load_PLC)
               dc.w    0 ; mapping_frame sst   
               dc.b   $0 ; unused
               dc.b  $10   ; trigger DMA and if possible clear DPLC settings
               dc.w  $62 ; timer , list (refrence in Sonic_Load_PLC) ( how tf was roll frame 5 unused lmao
               dc.w    0 ; mapping_frame sst
               dc.b   $0 ; unused
               dc.b   $10   ; unused
                dc.w  $E ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    $6*$2 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $10   ; trigger DMA and if possible clear DPLC settings  ( its okay to read map frame as 0 here since we are reading NEW DPLC + its animation starts at 0 )

                dc.w  $E ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    $7*$2 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $11   ; trigger DMA and if possible clear DPLC settings
  SonAniUnFoldStartLoop:
                dc.w  $E ; timer , list (refrence in Sonic_Load_PLC)
                dc.w    $8*$2 ; mapping_frame sst
                dc.b   $0 ; unused
                dc.b   $11   ; trigger DMA and if possible clear DPLC settings
  SonAniUnFoldLoopEnd:
                dc.w    $FFFE,SonAniUnFoldLoopEnd-SonAniUnFoldStartLoop  ; keep repeating the last $C bytes of animation


;dc.b  $2F, $8E, $FD,   0


SonAni_Death:   dc.w  $10, $15E ; time,list
                dc.w    0    ; frame
                dc.b   $0 ; unused
                dc.b    $11   ; trigger DMA and if possible clear DPLC settings

                dc.w    $15E ; time,list
                dc.w    0    ; frame
                dc.b   $0 ; unused
                dc.b    $11   ; trigger DMA and if possible clear DPLC settings
                dc.w    $FFFF  ;end
;	dc.b $20,$A7,$FF
	;rev02even
SonAni_Hurt:     dc.w  $4, $150 ; time,list
               dc.w    0    ; frame
               dc.b   $0 ; unused
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings

		dc.w  $39C ; time,list
               dc.w    $2    ; frame
               dc.b   $0 ; unused
               dc.b   $10   ; trigger DMA and if possible clear DPLC settings

               dc.w    $FFFF  ;end


               even


        ;rev02even
SonAni_hanging:      ; this frame is accessed in the code of the custom hang animation it takes the default anim from here but the line was commented out because its easier to carry on from last animation
               dc.w   $8
               dc.w    $0 ; time,list
               dc.b    $10    ; frame
               dc.b    $10     ; let dma go
 AnimHangingStart:
               dc.w     $0 ; time,list
               dc.w    $F*$2    ; frame
               dc.b   $0 ; unused
               dc.b    $11      ;  let DMA through, dont reset DPLC

               dc.w    $0 ; time,list
               dc.w    $10*$2    ; frame
               dc.b   $0 ; unused
               dc.b    $11

               dc.w    $0 ; time,list
               dc.w    $11*$2    ; frame
               dc.b   $0 ; unused
               dc.b    $11
 AnimHangingEnd:
               dc.w    $FFFE,AnimHangingEnd-AnimHangingStart  ;end

                even
Sonic2AniData:   offsetTable
                offsetTableEntry.w AniSonic00       ; ...
                offsetTableEntry.w AniSonic01
                offsetTableEntry.w AniSonic02
                offsetTableEntry.w AniSonic03
                offsetTableEntry.w AniSonic04
                offsetTableEntry.w AniSonic05
                offsetTableEntry.w AniSonic06
                offsetTableEntry.w AniSonic07
                offsetTableEntry.w AniSonic08
                offsetTableEntry.w AniSonic09
                offsetTableEntry.w AniSonic0A
                offsetTableEntry.w AniSonic0B
                offsetTableEntry.w AniSonic0C
                offsetTableEntry.w AniSonic0D
                offsetTableEntry.w AniSonic0E
                offsetTableEntry.w AniSonic0F
                offsetTableEntry.w AniSonic10
                offsetTableEntry.w AniSonic11
                offsetTableEntry.w AniSonic12
                offsetTableEntry.w AniSonic13
                offsetTableEntry.w AniSonic14
                offsetTableEntry.w AniSonic15
                offsetTableEntry.w AniSonic16
                offsetTableEntry.w AniSonic17
                offsetTableEntry.w AniSonic18
                offsetTableEntry.w AniSonic1A
                offsetTableEntry.w AniSonic1A
                offsetTableEntry.w AniSonic1B
                offsetTableEntry.w AniSonic1C
                offsetTableEntry.w AniSonic1D
                offsetTableEntry.w AniSonic1E
                offsetTableEntry.w AniSonic1F
                offsetTableEntry.w AniSonic20
                offsetTableEntry.w AniSonic21
                offsetTableEntry.w AniSonic22
                offsetTableEntry.w AniSonic23
                offsetTableEntry.w AniSonic24
AniSonic00:     dc.b  $FF,  $F, $10, $11, $12, $13, $14,  $D,  $E, $FF ; ...  walking
AniSonic01:     dc.b  $FF, $2D, $2E, $2F, $30, $FF, $FF, $FF, $FF, $FF ; ...  running
AniSonic02:     dc.b  $FE, $3D, $41, $3E, $41, $3F, $41, $40, $41, $FF ; ...  rolling
AniSonic03:     dc.b  $FE, $3D, $41, $3E, $41, $3F, $41, $40, $41, $FF ; ...  rolling 2
AniSonic04:     dc.b  $FD, $48, $49, $4A, $4B, $FF, $FF, $FF, $FF, $FF ; ...  ;pushing
AniSonic05:     dc.b    5,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1 ; ...
                dc.b    1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   1,   2
                dc.b    3,   3,   3,   3,   3,   4,   4,   4,   5,   5,   5,   4,   4,   4,   5,   5
                dc.b    5,   4,   4,   4,   5,   5,   5,   4,   4,   4,   5,   5,   5,   6,   6,   6
                dc.b    6,   6,   6,   6,   6,   6,   6,   4,   4,   4,   5,   5,   5,   4,   4,   4
                dc.b    5,   5,   5,   4,   4,   4,   5,   5,   5,   4,   4,   4,   5,   5,   5,   6
                dc.b    6,   6,   6,   6,   6,   6,   6,   6,   6,   4,   4,   4,   5,   5,   5,   4
                dc.b    4,   4,   5,   5,   5,   4,   4,   4,   5,   5,   5,   4,   4,   4,   5,   5
                dc.b    5,   6,   6,   6,   6,   6,   6,   6,   6,   6,   6,   4,   4,   4,   5,   5
                dc.b    5,   4,   4,   4,   5,   5,   5,   4,   4,   4,   5,   5,   5,   4,   4,   4
                dc.b    5,   5,   5,   6,   6,   6,   6,   6,   6,   6,   6,   6,   6,   7,   8,   8
                dc.b    8,   9,   9,   9, $FE,   6
AniSonic06:     dc.b    9, $CC, $CD, $CE, $CD, $FF ; ...
AniSonic07:     dc.b    5,  $B,  $C, $FE,   1 ; ...
AniSonic08:     dc.b    5, $4C, $4D, $FE,   1 ; ...
AniSonic09:     dc.b    0, $42, $43, $42, $44, $42, $45, $42, $46, $42, $47, $FF ; ...
AniSonic0A:     dc.b    1,   2, $FD,   0 ; ...
AniSonic0B:     dc.b    3,  $A, $FD,   0 ; ...
AniSonic0C:     dc.b    3, $C8, $C9, $CA, $CB, $FF ; ...
AniSonic0D:     dc.b    5, $D2, $D3, $D4, $D5, $FD,   0 ; ...
AniSonic0E:     dc.b    7, $54, $59, $FF ; ...
AniSonic0F:     dc.b    7, $54, $55, $56, $57, $58, $FF ; ...
AniSonic10:     dc.b  $2F, $5B, $FD,   0 ; ...
AniSonic11:     dc.b    1, $50, $51, $FF ; ...
AniSonic12:     dc.b   $F, $43, $43, $43, $FE,   1 ; ...
AniSonic13:     dc.b   $F, $43, $44, $FE,   1 ; ...
AniSonic14:     dc.b  $13, $6B, $6C, $FF ; ...
AniSonic15:     dc.b   $B, $5A, $5A, $11, $12, $FD,   0 ; ...
AniSonic16:     dc.b  $20, $5E, $FF     ; ...
AniSonic17:     dc.b  $20, $5D, $FF     ; ...
AniSonic18:     dc.b  $20, $5C, $FF     ; ...
AniSonic1A:     dc.b  $40, $4E, $FF     ; ...
AniSonic1B:     dc.b    9, $4E, $4F, $FF ; ...
AniSonic1C:     dc.b  $77,   0, $FF     ; ...
AniSonic1D:     dc.b  $13, $D0, $D1, $FF ; ...
AniSonic1E:     dc.b    3, $CF, $C8, $C9, $CA, $CB, $FE,   4 ; ...
AniSonic20:     dc.b    9,   8,   9, $FF ; ...
AniSonic21:     dc.b    3,   7, $FD,   0 ; ...
AniSonic22:     dc.b   $B, $ED, $EE, $EF, $F0, $F1, $F0, $EF, $EE, $FF ; ...
AniSonic23:     dc.b   $B, $ED, $EE, $EF, $F0, $F1, $FD,   0 ; ...
AniSonic24:     dc.b   7, $F2, $F3, $F4, $F5, $F6, $F7, $F8, $F9, $FA, $FB, $FC, $FF
                even
AniSuperSonic:  dc.w AniSuperSonic00-AniSuperSonic  ; 0 ; ...
                dc.w AniSuperSonic01-AniSuperSonic  ; 1
                dc.w AniSonic02-AniSuperSonic
                dc.w AniSonic03-AniSuperSonic
                dc.w AniSuperSonic04-AniSuperSonic
                dc.w AniSuperSonic05-AniSuperSonic
                dc.w AniSuperSonic06-AniSuperSonic
                dc.w AniSonic07-AniSuperSonic
                dc.w AniSuperSonic08-AniSuperSonic
                dc.w AniSonic09-AniSuperSonic
                dc.w AniSonic0A-AniSuperSonic
                dc.w AniSonic0B-AniSuperSonic
                dc.w AniSonic0C-AniSuperSonic
                dc.w AniSonic0D-AniSuperSonic
                dc.w AniSonic0E-AniSuperSonic
                dc.w AniSonic0F-AniSuperSonic
                dc.w AniSonic10-AniSuperSonic
                dc.w AniSonic11-AniSuperSonic
                dc.w AniSonic12-AniSuperSonic
                dc.w AniSonic13-AniSuperSonic
                dc.w AniSonic14-AniSuperSonic
                dc.w AniSonic15-AniSuperSonic
                dc.w AniSonic16-AniSuperSonic
                dc.w AniSonic17-AniSuperSonic
                dc.w AniSonic18-AniSuperSonic
                dc.w AniSonic1A-AniSuperSonic
                dc.w AniSonic1A-AniSuperSonic
                dc.w AniSonic1B-AniSuperSonic
                dc.w AniSonic1C-AniSuperSonic
                dc.w AniSonic1D-AniSuperSonic
                dc.w AniSonic1E-AniSuperSonic
                dc.w AniSonic1F-AniSuperSonic
AniSuperSonic00:dc.b  $FF, $77, $78, $79, $7A, $7B, $7C, $75, $76, $FF ; ...
AniSuperSonic01:dc.b  $FF, $B5, $B9, $FF, $FF, $FF, $FF, $FF, $FF, $FF ; ...
AniSuperSonic04:dc.b  $FD, $BD, $BE, $BF, $C0, $FF, $FF, $FF, $FF, $FF ; ...
AniSuperSonic05:dc.b    7, $72, $73, $74, $73, $FF ; ...
AniSuperSonic06:dc.b    9, $C2, $C3, $C4, $C3, $C5, $C6, $C7, $C6, $FF ; ...
AniSuperSonic08:dc.b    5, $C1, $FF     ; ...
AniSonic1F:     dc.b    2, $6D, $6D, $6E, $6E, $6F, $70, $71, $70, $71, $70, $71, $70, $71, $FD,   0 ; ...
                even
; ---------------------------------------------------------------------------
; Animation script - Super Sonic
; (many of these point to the data above this)
; ---------------------------------------------------------------------------
SuperSonicAniData: offsetTable
	offsetTableEntry.w SupSonAni_Walk	;  0 ;   0
	offsetTableEntry.w SupSonAni_Run	;  1 ;   1
	offsetTableEntry.w SonAni_Roll		;  2 ;   2
	offsetTableEntry.w SonAni_Roll2		;  3 ;   3
	offsetTableEntry.w SupSonAni_Push	;  4 ;   4
	offsetTableEntry.w SupSonAni_Stand	;  5 ;   5
	offsetTableEntry.w SupSonAni_Balance	;  6 ;   6
	offsetTableEntry.w SonAni_LookUp	;  7 ;   7
	offsetTableEntry.w SupSonAni_Duck	;  8 ;   8
	offsetTableEntry.w SonAni_Null ;SonAni_Spindash	;  9 ;   9
	offsetTableEntry.w SonAni_Null;SonAni_Blink		; 10 ;  $A
	offsetTableEntry.w SonAni_Null;SonAni_GetUp		; 11 ;  $B
	offsetTableEntry.w SonAni_Balance2	; 12 ;  $C
	offsetTableEntry.w SonAni_Stop		; 13 ;  $D
	offsetTableEntry.w SonAni_Null ;SonAni_Float		; 14 ;  $E
	offsetTableEntry.w SonAni_Null ;SonAni_Float2	; 15 ;  $F
	offsetTableEntry.w SonAni_SpringInit	; 16 ; $10
	offsetTableEntry.w SonAni_hanging		; 17 ; $11
	offsetTableEntry.w SonAni_Null ;SonAni_Dash2		; 18 ; $12
	offsetTableEntry.w SonAni_Null ;SonAni_Dash3		; 19 ; $13
	offsetTableEntry.w SonAni_hanging		; 20 ; $14
	offsetTableEntry.w SonAni_Null ;SonAni_Bubble	; 21 ; $15
	offsetTableEntry.w SonAni_Null ;SonAni_DeathBW	; 22 ; $16
	offsetTableEntry.w SonAni_Null  ;SonAni_Drown		; 23 ; $17
	offsetTableEntry.w SonAni_Death		; 24 ; $18
	offsetTableEntry.w SonAni_Hurt		; 25 ; $19
	offsetTableEntry.w SonAni_Hurt		; 26 ; $1A
	offsetTableEntry.w SonAni_Null;SonAni_Slide		; 27 ; $1B
	offsetTableEntry.w SonAni_Null ;SonAni_Blank		; 28 ; $1C
	offsetTableEntry.w SonAni_Balance3	; 29 ; $1D
	offsetTableEntry.w SonAni_Balance4	; 30 ; $1E
	offsetTableEntry.w SupSonAni_Transform	; 31 ; $1F

SupSonAni_Walk:	 dc.b  $FF,   1,   2,   3,   4,   5,   6,   7,   8, $FF
	rev02even
SupSonAni_Run:   dc.b  $FF, $21, $22, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	rev02even
SupSonAni_Push:dc.b  $FD, $B6, $B7, $B8, $B9, $FF, $FF, $FF, $FF, $FF
	rev02even
SupSonAni_Stand:	dc.b    7, $BA, $BB, $FF
	rev02even
SupSonAni_Balance:	dc.b    9, $A1, $A2, $A3, $FF
	rev02even
SupSonAni_Duck:		dc.b    5, $9B, $FF
	rev02even
SupSonAni_Transform:	dc.b    2, $D2, $D2, $D3, $D3, $D4, $D5, $D6, $D5, $D6, $D5, $D6, $D5, $D6, $FD,   0
         even

               
DPLCSetsAddresses:
         dc.l 0
         dc.l MapRUnc_Sonic ; 4
         dc.l DPLCSet2SonicHpzAnimation ; 8
         dc.l DPLCSonicAnimationTransition ; C
SonicKepIsOnPrevFrame:
           rts

Sonic_Load_PLC:
                tst.w    UpdateDPLCFlags.w ; disable these checks to kill cycles
                beq.s    SonicKepIsOnPrevFrame
                clr.w    UpdateDPLCFlags.w
                lea      CharactersAnimBuffer.w,a1
                move.b   character_id(a0),d0
                beq.s    +
                addq.w   #$2,a1 ; advance buffer to tails buffer when its not sonic
+
                move.w  (a1),d0


                lea      UncFileAddresses.l,a1
                lea      (a1,d0.w),a1  ;$E per entry
PreformDplcChecks:
                tst.w    (a1)+   ; is dplc flag set?
                bne.s     PreformDPLCReSet ; if yes branch
                move.l    (a1)+,d1
                move.l    (a1)+,mappings(a0)
                move.w    (a1)+,d2
                move.w    (a1)+,d3

                jmp    (Add_To_DMA_Queue).l
PreformDPLCReSet:
                tst.b     DPLCFlagResett.w   ; so if this is 0 then
                bne.s     SonicPLCLoadOld    ; do not change dplc settings to another set
                addq.b     #1,DPLCFlagResett.w
                subq.w    #2,a1
                moveq     #0,d0
                move.b    (a1)+,d0
                add.w     d0,d0
                move.w    d0,mapping_frame(a0) ; get frame before flag
                moveq     #0,d0
                move.b    (a1)+,d0
                move.l     DPLCSetsAddresses(pc,d0.w),SonicDPlcSetsAddresses.w
                move.l    (a1)+,SonicDplcSetsArtAddr.w
                move.l    (a1)+,mappings(a0)

SonicPLCLoadOld:

		move.w	mapping_frame(a0),d0

Sonic_Load_PLC2:

		movea.l	SonicDPlcSetsAddresses.w,a2

loc_12CD6:
                move.l  SonicDplcSetsArtAddr.w,a3
              	move.w	#tiles_to_bytes(ArtTile_Player_1),d4		; Source address of art
		adda.w	(a2,d0.w),a2	; Apply offset to script
		move.w	(a2)+,d5		; Get number of DMA transactions
		moveq	#0,d3
		move.w  #$FFF0,d6

loc_12CF8:
		move.w	(a2)+,d3		; Art source offset
		move.l	d3,d1
		and.w	d6,d1		; Isolate all but lower 4 bits
		add.w	d1,d1
		add.l	a3,d1			; Get final source address of art
		move.w	d4,d2			; Destination VRAM address
		and.w	#$F,d3
		addq.w	#1,d3
		lsl.w	#4,d3			; d3 is the total number of words to transfer (maximum 16 tiles per transaction)
		add.w	d3,d4
		add.w	d3,d4
		jsr	(Add_To_DMA_Queue).l
		dbf	d5,loc_12CF8

locret_12D20:
		rts
; End of function Sonic_Load_PLC

;LastFrameValue = UncAddrLast-UncFileAddresses  ; used to veiw number from .lst
                        ;byte 1 ,byte 0
UncFileAddresses:       ;frame,flag
                dc.w    $0004  ;DPLC flag  ;0
                dc.l    ArtUnc_Sonic   ; frame addr
                dc.l    Mapunc_Sonic   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w    $20*$10 ; sprite limit

                dc.w    $000C  ;DPLC flag  ;$E  ; if you want to use something like this you would at least have to skip 1 frame because map frame is 00
                dc.l    ArtUnc_SonicAnimationTransitions   ; frame addr
                dc.l    MapSonicAnimTransitions   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w    $170 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$1C
                dc.l    ArtUnc_SonicRollFrame1   ; frame addr
                dc.l    MapRollFrame1   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w    $170 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$2A
                dc.l    ArtUnc_SonicRollFrame2   ; frame addr
                dc.l    MapRollFrame2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w    $170 ; sprite limit

                 dc.w    0000  ;DPLC flag  ;$38
                dc.l    ArtUnc_SonicRollFrame3   ; frame addr
                dc.l    MapRollFrame3   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w    $170 ; sprite limit

                 dc.w    0000  ;DPLC flag  ;$46
                dc.l    ArtUnc_SonicRollFrame4   ; frame addr
                dc.l    MapRollFrame4   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w    $170 ; sprite limit

                 dc.w    0000  ;DPLC flag  ;$54
                dc.l    ArtUnc_SonicRollBlanked   ; frame addr
                dc.l    MapRollBlanked   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w    $170 ; sprite limit

                 dc.w    0000  ;DPLC flag  ;$62
                dc.l    ArtUnc_SonicRollFrame5   ; frame addr
                dc.l    MapRollFrame5   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w    $170 ; sprite limit
                                ; running
                 dc.w    0000  ;DPLC flag  ;$70
                dc.l    ArtUnc_SonicRunFrame1   ; frame addr
                dc.l    MapRunFrame1   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                 dc.w    0000  ;DPLC flag  ;$7E
                dc.l    ArtUnc_SonicRunFrame2   ; frame addr
                dc.l    MapRunFrame2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                 dc.w    0000  ;DPLC flag  ;$8c
                dc.l    ArtUnc_SonicRunFrame3   ; frame addr
                dc.l    MapRunFrame3   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                  dc.w    $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$9A
                dc.l    ArtUnc_SonicRunFrame4   ; frame addr
                dc.l    MapRunFrame4   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit    \

                ;SonicRunningIn 45degree       ; no celling
                  dc.w    0000  ;DPLC flag  ;$A8
                dc.l    ArtUnc_SonicRunDegree45Frame1   ; frame addr
                dc.l    MapRun45DegreeFrame1   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $20*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$B6
                dc.l    ArtUnc_SonicRunDegree45Frame2   ; frame addr
                dc.l    MapRun45DegreeFrame2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $20*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$C4
                dc.l    ArtUnc_SonicRunDegree45Frame3   ; frame addr
                dc.l    MapRun45DegreeFrame3   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $20*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$D2
                dc.l    ArtUnc_SonicRunDegree45Frame4   ; frame addr
                dc.l    MapRun45DegreeFrame4   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $20*$10 ; sprite limit

                ;SonicRunningIn 90degree
                  dc.w    0000  ;DPLC flag  ;$E0
                dc.l    ArtUnc_SonicRunDegree90Frame1   ; frame addr
                dc.l    MapRunDegree90Frame1   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1A*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$EE
                dc.l    ArtUnc_SonicRunDegree90Frame2   ; frame addr
                dc.l    MapRunDegree90Frame2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1A*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$FC
                dc.l    ArtUnc_SonicRunDegree90Frame3   ; frame addr
                dc.l    MapRunDegree90Frame3   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1A*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$10A
                dc.l    ArtUnc_SonicRunDegree90Frame4   ; frame addr
                dc.l    MapRunDegree90Frame4   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1A*$10 ; sprite limit

                ;SonicRunningIn 45 degree with celling
                  dc.w    0000  ;DPLC flag  ;$118
                dc.l    ArtUnc_Sonic45CellingRunFrame1   ; frame addr
                dc.l    MapRun45CellingFrame1   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$126
                dc.l    ArtUnc_Sonic45CellingRunFrame2   ; frame addr
                dc.l    MapRun45CellingFrame2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1B*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$134
                dc.l    ArtUnc_Sonic45CellingRunFrame3   ; frame addr
                dc.l    MapRun45CellingFrame3   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $16*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$142
                dc.l    ArtUnc_Sonic45CellingRunFrame4   ; frame addr
                dc.l    MapRun45CellingFrame4   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$150
                dc.l    ArtUnc_SonicHurt   ; frame addr
                dc.l    MapSonicHurt   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit


                dc.w    0000  ;DPLC flag  ;$15E
                dc.l    ArtUnc_SonicDeath   ; frame addr
                dc.l    MapSonicDeath   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit


                dc.w    0000  ;DPLC flag  ;$16C
                dc.l    ArtUnc_SonicDeath2   ; frame addr
                dc.l    MapSonicDeath2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit

                ; push listing
                dc.w    0000  ;DPLC flag  ;$17A
                dc.l    ArtUnc_SonicPush1   ; frame addr
                dc.l    MapSonicPush1   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$188
                dc.l    ArtUnc_SonicPush2   ; frame addr
                dc.l    MapSonicPush2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$196
                dc.l    ArtUnc_SonicPush3   ; frame addr
                dc.l    MapSonicPush3   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$1A4
                dc.l    ArtUnc_SonicPush4   ; frame addr
                dc.l    MapSonicPush4   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit

                ; hpz custom animation
                dc.w    $0008  ;DPLC flag  ;$1B2
                dc.l    ArtUnc_SonicHPZAnimationSet   ; frame addr
                dc.l    MapSonicHPZAnimationMapping   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit

                dc.w    $0108  ;DPLC flag  ;$1C0
                dc.l    ArtUnc_SonicHPZAnimationSet   ; frame addr
                dc.l    MapSonicHPZAnimationMapping   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit
                dc.w    $0208  ;DPLC flag  ;$1CE
                dc.l    ArtUnc_SonicHPZAnimationSet   ; frame addr
                dc.l    MapSonicHPZAnimationMapping   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit
                dc.w    $0308  ;DPLC flag  ;$1DC
                dc.l    ArtUnc_SonicHPZAnimationSet   ; frame addr
                dc.l    MapSonicHPZAnimationMapping   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit
                dc.w    $0408  ;DPLC flag  ;$1EA
                dc.l    ArtUnc_SonicHPZAnimationSet   ; frame addr
                dc.l    MapSonicHPZAnimationMapping   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit
                dc.w    $0508  ;DPLC flag  ;$1F8
                dc.l    ArtUnc_SonicHPZAnimationSet   ; frame addr
                dc.l    MapSonicHPZAnimationMapping   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit
                dc.w    $0608  ;DPLC flag  ;$206
                dc.l    ArtUnc_SonicHPZAnimationSet   ; frame addr
                dc.l    MapSonicHPZAnimationMapping   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit
                dc.w    $0708  ;DPLC flag  ;$214
                dc.l    ArtUnc_SonicHPZAnimationSet   ; frame addr
                dc.l    MapSonicHPZAnimationMapping   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit

                dc.w    $0808  ;DPLC flag  ;$222
                dc.l    ArtUnc_SonicHPZAnimationSet   ; frame addr
                dc.l    MapSonicHPZAnimationMapping   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)

                dc.w     $1E*$10 ; sprite limit
                dc.w    $0204  ;DPLC flag  ;$230
                dc.l    ArtUnc_Sonic   ; frame addr
                dc.l    Mapunc_Sonic   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w    $20*$10 ; sprite limit
                dc.w    $0104  ;DPLC flag  ;23E
                dc.l    ArtUnc_Sonic   ; frame addr
                dc.l    Mapunc_Sonic   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w    $20*$10 ; sprite limit
                 ; Walking

                  dc.w    0000  ;DPLC flag  ;$24C
                dc.l    ArtUnc_SonicWalkFrame1   ; frame addr
                dc.l    MapWalkFrame1   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$25A
                dc.l    ArtUnc_SonicWalkFrame2   ; frame addr
                dc.l    MapWalkFrame2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$268
                dc.l    ArtUnc_SonicWalkFrame3   ; frame addr
                dc.l    MapWalkFrame3   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                 dc.w    0000  ;DPLC flag  ;$276
                dc.l    ArtUnc_SonicWalkFrame4   ; frame addr
                dc.l    MapWalkFrame4   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                  dc.w    0000  ;DPLC flag  ;$284
                dc.l    ArtUnc_SonicWalkFrame5   ; frame addr
                dc.l    MapWalkFrame5   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                 dc.w    0000  ;DPLC flag  ;$292
                dc.l    ArtUnc_SonicWalkFrame6   ; frame addr
                dc.l    MapWalkFrame6   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$2A0
                dc.l    ArtUnc_SonicWalkFrame1_45   ; frame addr
                dc.l    MapWalkFrame1_45   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$2AE
                dc.l    ArtUnc_SonicWalkFrame2_45   ; frame addr
                dc.l    MapWalkFrame2_45   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1F*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$2BC
                dc.l    ArtUnc_SonicWalkFrame3_45   ; frame addr
                dc.l    MapWalkFrame3_45   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1A*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$2CA
                dc.l    ArtUnc_SonicWalkFrame4_45   ; frame addr
                dc.l    MapWalkFrame4_45   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1D*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$2d8
                dc.l    ArtUnc_SonicWalkFrame5_45   ; frame addr
                dc.l    MapWalkFrame5_45   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$2E6
                dc.l    ArtUnc_SonicWalkFrame6_45   ; frame addr
                dc.l    MapWalkFrame6_45   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$2F4
                dc.l    ArtUnc_SonicWalkFrame1_90   ; frame addr
                dc.l    MapWalkFrame1_90   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$302
                dc.l    ArtUnc_SonicWalkFrame2_90   ; frame addr
                dc.l    MapWalkFrame2_90   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$310
                dc.l    ArtUnc_SonicWalkFrame3_90   ; frame addr
                dc.l    MapWalkFrame3_90   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$31E
                dc.l    ArtUnc_SonicWalkFrame4_90   ; frame addr
                dc.l    MapWalkFrame4_90   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$32C
                dc.l    ArtUnc_SonicWalkFrame5_90   ; frame addr
                dc.l    MapWalkFrame5_90   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$33A
                dc.l    ArtUnc_SonicWalkFrame6_90   ; frame addr
                dc.l    MapWalkFrame6_90   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$348
                dc.l    ArtUnc_SonicWalkFrame1_45C   ; frame addr
                dc.l    MapWalkFrame1_45C   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$356
                dc.l    ArtUnc_SonicWalkFrame2_45C   ; frame addr
                dc.l    MapWalkFrame2_45C   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$364
                dc.l    ArtUnc_SonicWalkFrame3_45C   ; frame addr
                dc.l    MapWalkFrame3_45C   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$372
                dc.l    ArtUnc_SonicWalkFrame4_45C   ; frame addr
                dc.l    MapWalkFrame4_45C   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$380
                dc.l    ArtUnc_SonicWalkFrame5_45C   ; frame addr
                dc.l    MapWalkFrame5_45C   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit

                dc.w    0000  ;DPLC flag  ;$38E
                dc.l    ArtUnc_SonicWalkFrame6_45C   ; frame addr
                dc.l    MapWalkFrame6_45C   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1C*$10 ; sprite limit
                
                dc.w    0000  ;DPLC flag  ;$39C
                dc.l    ArtUnc_SonicHurt2   ; frame addr
                dc.l    MapSonicHurt2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $1E*$10 ; sprite limit
SuperRunAnimation: 				
				; super run 
				dc.w    0000  ;DPLC flag  ;$3A8
                dc.l    ArtUnc_SuperRunSonic1   ; frame addr
                dc.l    Map_SuperRunSonic1   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $17*$10 ; sprite limit
				
				dc.w    0000  ;DPLC flag  ;$3B4
                dc.l    ArtUnc_SuperRunSonic2   ; frame addr
                dc.l    Map_SuperRunSonic2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $16*$10 ; sprite limit
				
				dc.w    0000  ;DPLC flag  ;$3C0
                dc.l    ArtUnc_SuperRunSonic3   ; frame addr
                dc.l    Map_SuperRunSonic3   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $19*$10 ; sprite limit
				
				dc.w    0000  ;DPLC flag  ;$3CC
                dc.l    ArtUnc_SuperRunSonic4   ; frame addr
                dc.l    Map_SuperRunSonic4   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $13*$10 ; sprite limit
QuickDashAnimation:
                dc.w    0000  ;DPLC flag  ;$3CC
                dc.l    ArtUnc_QuickDashFrame1   ; frame addr
                dc.l    Map_QuickDashFrame1   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $16*$10 ; sprite limit
				
                dc.w    0000  ;DPLC flag  ;$3CC
                dc.l    ArtUnc_QuickDashFrame2   ; frame addr
                dc.l    Map_QuickDashFrame2   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $15*$10 ; sprite limit
				
                dc.w    0000  ;DPLC flag  ;$3CC
                dc.l    ArtUnc_QuickDashFrame3   ; frame addr
                dc.l    Map_QuickDashFrame3   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $17*$10 ; sprite limit
				
                dc.w    0000  ;DPLC flag  ;$3CC
                dc.l    ArtUnc_QuickDashFrame4   ; frame addr
                dc.l    Map_QuickDashFrame4   ; frame mappings
                dc.w    tiles_to_bytes(ArtTile_Player_1)
                dc.w     $16*$10 ; sprite limit
               				
UncFileAddresses_End


; ===========================================================================

JmpTo_KillCharacter
	jmp	(KillCharacter).l

    if ~~removeJmpTos
	align 4
    endif



