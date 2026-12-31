; ===========================================================================
; left overs from code that was getting made 
; ---------------------------------------------------------------------------
; Objects Manager
; Subroutine that keeps track of any objects that need to remember
; their state, such as monitors or enemies.
;
; input variables:
;  -none-
;
; writes:
;  d0, d1
;  d2 = respawn index of object to load
;  d6 = camera position
;
;  a0 = address in object placement list
;  a2 = respawn table
; ---------------------------------------------------------------------------
ObjManagerUseLoadAtAnyY = 1 ; include the bit from ( clearly not used in here this option is here in case we end up using it )
Load_SpriteCustom:
          move.w   ObManagerObjsAmount.w,d7

          lea          (ObjectLayoutBuff).l,a3

          move.w	(Camera_Y_pos).w,d3
          andi.w	#$FF80,d3
          cmp.w	       (CameraPrevious_Y_pos).w,d3
          beq.w	       ObManagerCheckIfXisupdated
          move.w       d3,CameraPrevious_Y_pos.w
          bra.s        ObManagerCycleLayout

 ObManagerCheckIfXisupdated:

  	  move.w	(Camera_X_pos).w,d3
	  andi.w	#$FF80,d3
	  cmp.w	(CameraPrevious_X_pos).w,d3	; is the X range the same as last time?
	  beq.w	ObjectsManager_SameXRange	; if yes, branch (rts)
	  ;bge.s	ObManagerGoForward	; if new pos is greater than old pos, branch
	  ;nop  ;delay here because 2 cycles is better than wasting 12 (stops manager)
ObManagerGoForward:
	  move.w   d3,CameraPrevious_X_pos.w

ObManagerCycleLayout:
          tst.b   $9(a3) ; has the obj been loaded ?
          bne.w   ObManagerCycleObjs ; if so ignore respawning it
          movem.w  (a3),d1/d2 ; load x pos  and y post at d2
          if      ObjManagerUseLoadAtAnyY = 1 ; is this asm bult option set ?
          move.b   d2,d3    ; y pos is #V,#X,#Y,#Z  get only V and X
          and.w   #7,d3     ; ingore #X
          tst.b   d3    ; make it ingore ;  do we have something in V ?
          bne.s   .ObManagerCheckXCords  ; if so ingore y pos
          endif        ; if not ignore this checking we dont need this  feature
          and.w   Screen_Y_wrap_value.w,d2 ; align to y bounds
          sub.w   (Player_1+y_pos).w,d2  ; get objects y range from players y range
          bpl.s   .ObManagerYlevel     ; if its positice branch
          neg.w   d2              ; if its negative reverse it to positive
 .ObManagerYlevel:
          cmp.w  #$100,d2  ; is object away from sonic 100 pixels from screen ?
          bhs.s   ObManagerCycleObjs ;.ObManagerCheckXCords;.ObjSetOffScreen ; if not check other objs
 .ObManagerCheckXCords:
          sub.w   (Player_1+x_pos).w,d1
          bpl.s   ObManagerPlayerlvlDirection
          neg.w   d1
 ObManagerPlayerlvlDirection:
          cmp.w   #$128,d1  ; is object away from sonic 128 pixels from screen ?
          bhs.s   ObManagerCycleObjs;.ObjSetOffScreen ; if not check other objs
ObManagerLoadObjVertical:
 ObManagerSpawnObj:
          lea	  (Dynamic_Object_RAM).w,a1
          jsr      Create_New_Sprite ; cycle until you read the locker at the end of ram
       ;   movem.l   a1/d0,-(sp)
       ;   jsr      DeleteObject2
       ;   movem.l   (sp)+,a1/d0
          move.w   $0(a3),x_pos(a1) ; get x pos into object
          move.w   $2(a3),d1 ;2,3
          move.w   d1,d5
          andi.w   #$FFF,d1
          rol.w	   #3,d5
    	  andi.w   #3,d5
	  move.b   d5,render_flags(a1) ; get render for object
	  move.b   d5,status(a1)
          move.w   d1,y_pos(a1)  ; get y pos
          movea.l  (Object_index_addr).w,a4 ; faster than the other method by 2 cycles ig
          adda.w   4(a3),a4  ;4,5  ; object list +id *$4
          move.l   (a4)+,(a1)        ; get object pointer
          move.w   6(a3),subtype(a1)  ; get subtype
          ori.b    #1,$9(a3)        ; set spawned flag
          move.l   a3,d6           ; copy layout range
          subi.l   #RAM_Start,d6   ; subtract it from ram start example $FF3800 leaving $3800 and we can store that number in a word
          move.w   d6,respawn_addr(a1); get our location in layout RAM
          subi.w   #ObjectLayoutBuff-RAM_start,d6
          ;move.w   d6,ObjLayoutAddrNumbers.w

    ObjManagerCheckTheRestOfSprites:
           move.l   a5,d6
           bne.s    ObManagerCycleObjs
           movea.l  a3,a5
           moveq    #$6,d7
           bra.s    ChkObjsFrontandBehind
    ; this bit doesnt work lol :P
 ;         move.w   $0(a3),d1
  ;        sub.w   (Player_1+x_pos).w,d1
   ;       bpl.s   .MirrorXPixels
    ;      neg.w    d1
 ;; .MirrorXPixels:
   ;       cmpi.w  #$200,d1  ; is object less than 328 pixles ahead ?
    ;      blo.s   ObManagerCycleObjs;.if so keep checking
     ;     move.w  ObManagerObjsAmount.w,d6  ; get entries amount
      ;    sub.w   d7,d6  ; subtract the amount from entries left
       ;   bpl.s   ObManagerCycleObjs   ; if it has a value then countinue
           ; if value is 0 or less than 0 then cancle the obj cycle
       ;   moveq    #0,d7 ;cancel searching   ; dont bother with other 200 entries

 ObManagerCycleObjs:
          lea     ObManagerRamLayoutSize(a3),a3      ; advance the objects layout to the next $A bytes
          dbf     d7,ObManagerCycleLayout
          rts
 ChkObjsFrontandBehind:
          lea     ObManagerRamLayoutSize(a3),a3      ; advance the objects layout to the next $A bytes
          dbf     d7,ObManagerCycleLayout
          move.l  a5,d6
          beq.w   ObjectsManager_SameXRange
          movea.l  d6,a3
          moveq    #$6,d7
          suba.w  #ObManagerRamLayoutSize*$6,a3

          dbf     d7,ObManagerCycleLayout
 ObjectsManager_SameXRange:
          rts
LoadChunkedSprites:
         
          lea     (ObjectLayoutBuff).l,a3 ; x pos layout  
          move.w  (Player_1+x_pos).w,d0 

		 move.w	d0,-(sp) ; chunk size $80 every 80 pixels is a chunk of objects 
		move.b	(sp)+,d0
		ext.w	d0
		 ; asr.w   #$8,d0
		 
		  move.w  (Player_1+y_pos).w,d1 
		 move.w	d1,-(sp) ; chunk size $80 every 80 pixels is a chunk of objects 
		move.b	(sp)+,d1
		ext.w	d1
		;  asr.w   #$8,d1 ; chunk size $80 every 80 pixels is a chunk of objects 
		  move.w  d1,d6 
		  mulu.w  #$C0,d6 ; devide by this amount ( ram slot amount 
		  
		  ; so this format is $80x$80 
		  move.w   d0,DebugCamX1.w
		  move.w   d1,DebugCamX2.w
		
		  lea      ObjectChunkCount.l,a0  ; contains how objects are ordered horizontally 
		  adda.w   d6,a0 ; chunk amount 
		  lea      ObjectBuffChunkSize.l,a2 
		  adda.w   d6,a2 ; advance by $C0 the amount of  ram in a chunk layer 
		  
		  moveq    #0,d2

		  move.b   (a0,d0.w),d2 ; how many object this layer has 
		  move.b   d2,DebugCamY1.w
		  beq.w    .SkipNextChunkLoad
		 
		  add.w    d0,d0 
		  move.b   -1(a2,d0.w),DebugCamY2.w; if we are at chunk 0 this will give error result in debug mode 
		  moveq    #0,d3  
		  tst.w    d0 
		  bne.s    .NotFirstChunk 
		   ; this is chunk 0 its always located at the start of buffer 
		  bra.s     .LoopChkObjects ; spawn it we dont need to give it sizes 
	.NotFirstChunk: 
 	;	  moveq    #0,d3; D3 was already cleared
		  move.b   -1(a2,d0.w),d3 ; get previous chunk size 

		move.w	d3,d0
		add.w	d0,d3
		add.w	d0,d3
		add.w	d3,d3
		add.w	d3,d3

	      	;  mulu.w   #$C,d3 
		  adda.w   d3,a3 
		  
		  
		  
		  
	.LoopChkObjects:	
	      tst.b   9(a3) ; has object been loaded ? 
		  bne.s    .LoadSpriteNextLoo ; if so go to next 
		  ; no need to check x pos here just load the entier chunk :3
		
          jsr      Create_New_Sprite ; cycle until you read the locker at the end of ram
		  move.w   (a3),x_pos(a1) ; get x pos into object
          move.w   2(a3),d3 ;2,3
          andi.w   #$FFF,d3
		  move.w   d3,y_pos(a1)  ; get y pos
		  move.w   2(a3),d3 ;2,3 ( the original  copied this in a register we are not doing that optimization to use d5)
          rol.w	   #3,d3
    	  andi.w   #3,d3
	      move.b   d3,render_flags(a1) ; get render for object
	      move.b   d3,status(a1)
		  
          
          movea.l  (Object_index_addr).w,a4 ; faster than the other method by 2 cycles ig
          adda.w   $4(a3),a4  ;4,5  ; object list +id *$4
          move.l   (a4)+,(a1)        ; get object pointer
		  
          move.w   6(a3),subtype(a1)  ; get subtype
	.NotRight:   
		  move.b   #$1,9(a3) ; command it to stop calling this object 
		  move.w   a3,respawn_addr(a1)
		;  bpl.s    .NotRight ; what how did we get here if it was negative before make sure its negative (safety check remove later)
		  move.b	#sfx_ChainRise,(v_snddriver_ram+v_soundqueue1).w
 .LoadSpriteNextLoo:		  
		  
		  lea      $C(a3),a3 ; that should do it ?
		  dbf      d2,.LoopChkObjects 
    .SkipNextChunkLoad:		  
		 ; addi.w   #$80,d6 ; set it as if sonic is 80 pixel further than this 
		 ; dbf      d7,.LoopLoadAnotherChunk 
		  ; at a6 store layer ids 1 byte layer  
		  
		  rts
		  ; routine to take layout and cap it into an x only buffer and y only buffer 
		  
ObjectManagerReArrangeFormat:  ; re arranges object format from C,s3,s2,s1 to final conquest 	
ArrangeChunksToXandYlocation: ; this is a test for 1 levle loads only top chunks 
         
	     lea    ObjectChunkCount.l,a2
		 lea     ObjectBuffChunkSize.l,a6 
		 moveq  #$12,d5 ; load $12 chunks downwards meaning load $1200 pixels of a level 
	
		 moveq	#0,d4
		 movea.l d4,a4 ; chunk locatiors ; in x 
		 movea.l d4,a5 ; in y 
	.RepeateArrangingY:	 
		 move.w  #$C0,d4 ; amount of horizontal chunks ahead  in this level 
    .RepeateArrangingX:	
	     move.l  d6,a3  ; get layout rom location 
		 lea    ObjectLayoutBuff.l,a0  ; chunk table ram that has the new filtered layout 
		 move.w ObManagerObjsAmount.w,d0 ; get amount of entiers in this layout file 
		 moveq   #0,d7 
 .LoopLayoutArrangeVertihoriz:
         move.w  (a3),d1 ; get x pos 
         move.w  2(a3),d2 ; get y pos of object
         andi.w  #$FFF,d2 ; align this 		 
		 sub.w   a4,d1  ; subtract a multiple of $100 
		 sub.w   a5,d2  ; subtract a multiple $100 

		move.w	d1,-(sp) ; devide x		by $100 
		move.b	(sp)+,d1
		ext.w	d1

		move.w	d2,-(sp)  ;$100 
		move.b	(sp)+,d2
		ext.w	d2

;         asr.w   #8,d1 ; devide x		by $100 
 ;        asr.w   #8,d2  ;$100 
		 tst.b  d1 ; is this the chunk targetted horizontally ? 
		 bne.s  .SkipInclusion
		 tst.b  d2 ; is this the chunk targetted vertically  ? 
		 bne.s  .SkipInclusion
		 cmp.b   d1,d2 ; is this chunk matching and both of them are 0 ? 
		 bne.s  .SkipInclusion
		 move.w  (a3),(a0); get x pos ; in ram 
         move.w  2(a3),2(a0) ; get y pos of object 
		 move.l 4(a3),4(a0); get subtype1,2,addr (ID,LayoutSubtype,LayoutSubtypeSecondary)
; d7 was alreaey cleared before, so we can reuse it because is faster.
		 addq.w  #$1,d7 
		 clr.w   $8(a0) ; clear visable flag 
 .SkipInclusion:		
		 lea    $8(a3),a3 
		 lea    $C(a0),a0 
		 dbf    d0,.LoopLayoutArrangeVertihoriz
		 move.b  d7,(a6)+ ; amount of objects and chunk size in a layer 		 
		 move.b  d7,(a2)+
		 adda.w #$100,a4 ; add 100 to x 
		 dbf    d4,.RepeateArrangingX ; repeats code for $C0 chunks for a single y level 
		 adda.w #$100,a5 ; add $100 to x 
		 dbf    d5,.RepeateArrangingY ; repeats code this time on a new y chunk 
		 rts
		 
		 
		 
       		 
; loc_17AA4
Load_Sprites: 
          move.w Obj_placement_routine.w,d0
          if     PosEditorModeAndSramSave = 0
          jmp    ObManagerSettingTable(pc,d0.w)
          endif
          jsr    ObManagerSettingTable(pc,d0.w)
          tst.w  SramPosEditorToggle.w
          beq.w  ObjectsManager_SameXRange
          clr.w  SramPosEditorToggle.w
          lea	(RamEndingLocation).l,a0		; Save game SRAM  RamEndingLocation = $2003FF ; and we use the $2800 bytes after it
	  lea	(ObjectLayoutBuff).l,a2	; Save game RAM
	  move.w	#(ObjectLayoutBuff_End-ObjectLayoutBuff)/2-1,d0

	  move	#$2700,sr

	  move.b  #1, (SRAM_access_flag).l
 .loop:
          move.w	(a2)+,d2
  	  movep.w	d2,0(a0)	; Copy data to SRAM
          addq.w	#4,a0
          dbf     d0,.loop

          move.b  #0, (SRAM_access_flag).l
          move	#$2300,sr
          rts

	 ; jmp	Write_SRAM
ObManagerSettingTable: bra.w Load_Sprites_Init  ;0
                      
                       bra.w LoadChunkedSprites ;Load_SpriteCustom   ;4
					   ; unused for now was used for a layout editor before pausing at s ram 
                       bra.w LoadingSpritesDisabled ;8
                       bra.w LoadSpritesLostRings  ; $C
                       bra.w ProccesLinkedLostRings  ; $10
                       bra.w ObjManagePositionsEditor ; $14

LostRingAttribute:   dc.w  0
                     dc.l  Obj25_MapUnc_12382
                     dc.w  make_art_tile(ArtTile_ArtNem_Ring,1,0)
                     dc.b  $84 ; render
                     dc.b  $47 ; collsion

ObRamAddrList:
           dc.w   ObRamLostRingsBuffer
           dc.w   LostRingsSize
           dc.w   ObRamLostRingsBuffer+LostRingsSize
           dc.w   LostRingsSize
           dc.w   ObRamLostRingsBuffer+LostRingsSize*$2
           dc.w   LostRingsSize
           dc.w   ObRamLostRingsBuffer+LostRingsSize*$3
           dc.w   LostRingsSize
           dc.w   ObRamLostRingsBuffer+LostRingsSize*$4
           dc.w   LostRingsSize
           dc.w   ObRamLostRingsBuffer+LostRingsSize*$5
           dc.w   LostRingsSize

LoadSpritesLostRings:

          clearRAM ObRamLostRingsBuffer,ObRamLostRingsBuffer_End
          lea     (SpillRingData).l,a3       ; spill data
          movea.w  ObAddrLostRings.w,a5
	  lea     ObRamLostRingsBuffer.w,a1
	  move.w  #$4EF9,LostRingsjmp(a1)
 	  move.l  #LostRingsLossLinked,LostRingsPointer(a1)
          move.w  x_pos(a5),x_pos(a1)
          move.w  y_pos(a5),y_pos(a1)
          move.l  (a3)+,x_vel(a1)
 	  move.b  #-1,(Ring_spill_anim_counter).w
 	  clr.w   LostRingsNextAddr(a1)  ; clear for a single frame  ( clears out a bit of lag from clear ram command :'P)
          clr.w   LostRingPrevAddr(a1)
          move.w  #$10,Obj_placement_routine.w
          bra.w   Load_SpriteCustom
ProccesLinkedLostRings:
          lea     ObRamLostRingsBuffer.w,a0
          moveq   #0,d7

 .loopEntries:
          addq.w  #1,d7
          jsr     LostRingsjmp(a0)
          move.w  LostRingsNextAddr(a0),d0
          move.w  d0,a0
          bne.s   .loopEntries  ; if we dont have an addr then we have reached the end
          bra.w   Load_SpriteCustom
PossibleZoneIndexChange:
         dc.b    green_hill_zone
         dc.b    hidden_palace_zone
         dc.b    casino_night_zone
         dc.b    FlameFactory
         dc.b    labyrinth_zone
         dc.b    $F0
         even
; loc_17AB8
Load_Sprites_Init:

        move.l	#Obj_Index,d0
        tst.b   (s3k_level_mode).w
        beq.s   loc_1B6CA
        move.b   Current_Zone.w,d5
        moveq   #0,d4
        moveq   #0,d3
 .LoopChkLvl:
        move.b   PossibleZoneIndexChange(pc,d4.w),d2
        move.b   d2,d3
        cmp.b    d2,d5
        beq.s    loc_1B6CA
        addq.b   #1,d4
        tst.b    d3
        bpl.s    .LoopChkLvl


NormalS3kList:
        move.l	#Sprite_ListingK,d0


loc_1B6CA:
        move.l	d0,(Object_index_addr).w  ; get objects listing (this is leftover but since mainmemory wont fix sonlvl to suppport custom format it sticks .fuck you main memory))
	addq.w	#4,(Obj_placement_routine).w
	clr.w    ObjLayoutAddrNumbers.w
        clr.w   ObManagerLoadAddr.w

	move.w	(Current_ZoneAndAct).w,d0 ; If level == $0F01 (ARZ 2)...
	ror.b	#1,d0
	lsr.w	#5,d0
        tst.b   (s3k_level_mode).w
        beq.s   +
	lea	(Off_S3ObjLayout).l,a0
        bra.s  ++
+
	lea	(Off_Objects).l,a0	; Next, we load the first pointer in the object layout list pointer index,  Off_S3ObjLayout

+
        movea.l	(a0,d0.w),a0
		neg.b    s3k_level_mode.w ; enable debug visablity flag 
        clr.w    ObManagerObjsAmount.w
        move.w   #-$1,CameraPrevious_X_pos.w
        tst.w    ObjPosEditorMode.w
        bne.s    LoadSpriteFromEditor
        moveq    #0,d0 ; clear zone calculations
        move.w  (a0)+,d1    ;+2
        move.w  (a0)+,d0 ; get our header thanks object file +2
        move.w  d0,ObManagerObjsAmount.w

        lea     (ObjectLayoutBuff).l,a4   ; this is the Ram buffer
        move.l   a4,ObjAddrLayoutFrontOrBack.w
		move.l   a0,d6

        bra.w   ObjectManagerReArrangeFormat  
LoadingSpritesDisabled:

        rts
LoadSpriteFromEditor:
  ;      move.w   SavedObManagerObjsAmount.w,d0
 ;       beq.s    .Return
;        move.w   d0,ObManagerObjsAmount.w
; .LoopClearSpawnFlag:
;        clr.w   $8(a4)
;        lea     ObManagerRamLayoutSize(a4),a4
;        dbf     d0,.LoopClearSpawnFlag ; loop
;		bsr.w   ObjectManagerReArrangeFormat  
  ;.Return:
        
           
        rts
        ;lea     (ObjectLayoutBuff).l,a0 ; load level layout
        ;
	;move.l	a0,(Object_load_addr_front).w
	;move.l	a0,(Object_load_addr_back).w
;------------------------------------V these change in s3 ----------------------------------------

;	lea	(Object_Respawn_Table).w,a3

 .NotBounsStage:
	move.w	(Camera_X_pos).w,d6
	subi.w	#$80,d6
	bcc.s	+
	moveq	#0,d6

+
        andi.w	#$FF80,d6
	movea.l	(Object_load_addr_front).w,a0

-	; at the beginning of a level this gives respawn table entries to any object that is one chunk
	; behind the left edge of the screen that needs to remember its state (Monitors, Badniks, etc.)
		cmp.w	(a0),d6
		bls.s	loc_1B7AC
		addq.w	#8,a0
		addq.w	#1,a3
		bra.s	-
; ---------------------------------------------------------------------------

loc_1B7AC:
		move.l	a0,(Object_load_addr_front).w
		move.w	a3,(Object_respawn_index_front).w
		;lea	(Object_Respawn_Table).w,a3

loc_1B7C4:
		movea.l	(Object_load_addr_back).w,a0
		subi.w	#$80,d6
		bcs.s	loc_1B7D8

loc_1B7CE:
		cmp.w	(a0),d6
		bls.s	loc_1B7D8
		addq.w	#8,a0
		addq.w	#1,a3
		bra.s	loc_1B7CE
; ---------------------------------------------------------------------------

loc_1B7D8:
		move.l	a0,(Object_load_addr_back).w
		move.w	a3,(Object_respawn_index_back).w
		move.w	#-1,(Camera_X_pos_coarse).w
		move.w	(Camera_Y_pos).w,d0
		andi.w	#$FF80,d0
		move.w	d0,(Camera_Y_pos_coarse).w

Load_Sprites_Main:
		move.w	(Camera_Y_pos).w,d1
		subi.w	#$80,d1
		andi.w	#$FF80,d1
		move.w	d1,(Camera_Y_pos_coarse_back).w
		move.w	(Camera_X_pos).w,d1
		subi.w	#$80,d1
		andi.w	#$FF80,d1
		move.w	d1,(Camera_X_pos_coarse_back).w
		movea.l	(Object_index_addr).w,a4
		tst.w	(Camera_Min_Y_pos).w
		bpl.s	loc_1B84A
		lea	loc_1BA40(pc),a6
		move.w	(Camera_Y_pos).w,d3
		andi.w	#$FF80,d3
		move.w	d3,d4
		addi.w	#$200,d4
		subi.w	#$80,d3
		bpl.s	loc_1B83A
		and.w	(Screen_Y_wrap_value).w,d3
		bra.s	loc_1B864
; ---------------------------------------------------------------------------

loc_1B83A:
		move.w	(Screen_Y_wrap_value).w,d0
		addq.w	#1,d0
		cmp.w	d0,d4
		bls.s	loc_1B860
		and.w	(Screen_Y_wrap_value).w,d4
		bra.s	loc_1B864
; ---------------------------------------------------------------------------

loc_1B84A:
		move.w	(Camera_Y_pos).w,d3
		andi.w	#$FF80,d3
		move.w	d3,d4
		addi.w	#$200,d4
		subi.w	#$80,d3
		bpl.s	loc_1B860
		moveq	#0,d3

loc_1B860:
		lea	loc_1BA92(pc),a6

loc_1B864:
		move.w	#$FFF,d5
		move.w	(Camera_X_pos).w,d6
		andi.w	#$FF80,d6
		cmp.w	(Camera_X_pos_coarse).w,d6
 		beq.w	loc_1B91A
		bge.s	loc_1B8D2
		move.w	d6,(Camera_X_pos_coarse).w
		movea.l	(Object_load_addr_back).w,a0
		movea.w	(Object_respawn_index_back).w,a3
		subi.w	#$80,d6
		bcs.s	loc_1B8A8
		jsr	(Create_New_Sprite).l
		bne.s	loc_1B8A8

loc_1B892:
		cmp.w	-8(a0),d6
		bge.s	loc_1B8A8
		subq.w	#8,a0
		subq.w	#1,a3
		jsr	(a6)
		bne.s	loc_1B8A4
		subq.w	#8,a0
		bra.s	loc_1B892
; ---------------------------------------------------------------------------

loc_1B8A4:
		addq.w	#8,a0
		addq.w	#1,a3

loc_1B8A8:
		move.l	a0,(Object_load_addr_back).w
		move.w	a3,(Object_respawn_index_back).w
		movea.l	(Object_load_addr_front).w,a0
		movea.w	(Object_respawn_index_front).w,a3
		addi.w	#$300,d6

loc_1B8BC:
		cmp.w	-8(a0),d6
		bgt.s	loc_1B8C8
		subq.w	#8,a0
		subq.w	#1,a3
		bra.s	loc_1B8BC
; ---------------------------------------------------------------------------

loc_1B8C8:
		move.l	a0,(Object_load_addr_front).w
		move.w	a3,(Object_respawn_index_front).w
		bra.s	loc_1B91A
; ---------------------------------------------------------------------------

loc_1B8D2:
		move.w	d6,(Camera_X_pos_coarse).w
		movea.l	(Object_load_addr_front).w,a0
		movea.w	(Object_respawn_index_front).w,a3
		addi.w	#$280,d6
		jsr	(Create_New_Sprite).l
		bne.s	loc_1B8F2

loc_1B8E8:
		cmp.w	(a0),d6
		bls.s	loc_1B8F2
		jsr	(a6)
		addq.w	#1,a3
		beq.s	loc_1B8E8

loc_1B8F2:
		move.l	a0,(Object_load_addr_front).w
		move.w	a3,(Object_respawn_index_front).w
		movea.l	(Object_load_addr_back).w,a0
		movea.w	(Object_respawn_index_back).w,a3
		subi.w	#$300,d6
		bcs.s	loc_1B912

loc_1B908:
		cmp.w	(a0),d6
		bls.s	loc_1B912
		addq.w	#8,a0
		addq.w	#1,a3
		bra.s	loc_1B908
; ---------------------------------------------------------------------------

loc_1B912:
		move.l	a0,(Object_load_addr_back).w
		move.w	a3,(Object_respawn_index_back).w

loc_1B91A:
		move.w	(Camera_Y_pos).w,d6
		andi.w	#$FF80,d6
		move.w	d6,d3
		cmp.w	(Camera_Y_pos_coarse).w,d6
		beq.w	loc_1B9FA
		bge.s	loc_1B956
		tst.w	(Camera_min_Y_pos).w
		bpl.s	loc_1B94C
		tst.w	d6
		bne.s	loc_1B940
		cmpi.w	#$80,(Camera_Y_pos_coarse).w
		bne.s	loc_1B968

loc_1B940:
		subi.w	#$80,d3
		bpl.s	loc_1B982
		and.w	(Screen_Y_wrap_value).w,d3
		bra.s	loc_1B982
; ---------------------------------------------------------------------------

loc_1B94C:
		subi.w	#$80,d3
		bmi.w	loc_1B9FA
		bra.s	loc_1B982
; ---------------------------------------------------------------------------

loc_1B956:
		tst.w	(Camera_min_Y_pos).w
		bpl.s	loc_1B978
		tst.w	(Camera_Y_pos_coarse).w
		bne.s	loc_1B968
		cmpi.w	#$80,d6
		bne.s	loc_1B940

loc_1B968:
		addi.w	#$180,d3
		cmp.w	(Screen_Y_wrap_value).w,d3
		blo.s	loc_1B982
		and.w	(Screen_Y_wrap_value).w,d3
		bra.s	loc_1B982
; ---------------------------------------------------------------------------

loc_1B978:
		addi.w	#$180,d3
		cmp.w	(Screen_Y_wrap_value).w,d3
		bhi.w	loc_1B9FA

loc_1B982:
		jsr	(Create_New_Sprite).l
		bne.s	loc_1B9FA
		move.w	d3,d4
		addi.w	#$80,d4
		move.w	#$FFF,d5
		movea.l	(Object_load_addr_back).w,a0
		movea.w	(Object_respawn_index_back).w,a3
		move.l	(Object_load_addr_front).w,d7
		sub.l	a0,d7
		beq.s	loc_1B9FA
		addq.w	#2,a0

loc_1B9A4:
		tst.w   2(a0) ; if ID  is set to despawn objects
		bmi.s	loc_1B9F2 ; branch here and loop
		move.w	(a0),d1 ; get y post ??????
		and.w	d5,d1  ; limit to $FFF
		cmp.w	d3,d1
		blo.s	loc_1B9F2
		cmp.w	d4,d1 ; does d4 = d1
		bhi.s	loc_1B9F2
		;-2 x pos ; 0 y post ,2 id ,4,5 load at any flag ,6,7 subtype 1 and 2
		move.w	-2(a0),x_pos(a1)  ; get x post
		move.w	(a0),d1 ; get y post
		move.w	d1,d2
		and.w	d5,d1
		move.w	d1,y_pos(a1)
		rol.w	#3,d2
		andi.w	#3,d2
		move.b	d2,render_flags(a1)
		move.b	d2,status(a1)
                ;clr.w   (a0)
		move.w	2(a0),d2 ; get ID


		move.l	(a4,d2.w),(a1)
		move.w	4(a0),subtype(a1)
		move.w	a0,respawn_addr(a1)
		addq.w	#8-2,respawn_addr(a1)
		bset	#7,2(a0) ; bset ID  for remember state
		jsr	(CreateNewSprite4).l
		bne.s	loc_1B9FA

loc_1B9F2:
		addq.w	#8,a0
		addq.w	#1,a3
		subq.w	#8,d7
		bne.s	loc_1B9A4

loc_1B9FA:
		move.w	d6,(Camera_Y_pos_coarse).w
		rts
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================


sub_1BA0C:
		move.w	(a0)+,x_pos(a1) ;01
		move.w	(a0)+,d1  ;2,3
		move.w	d1,d2
		andi.w	#$FFF,d1
		move.w	d1,y_pos(a1)
		rol.w	#3,d2
		andi.w	#3,d2
		move.b	d2,render_flags(a1)
		move.b	d2,status(a1)
		movea.l  a0,a3
		move.w	(a0)+,d2
		bset	#7,(a3)
	;	add.w	d2,d2
		;add.w	d2,d2
		move.l	(a4,d2.w),(a1)
		move.w	(a0)+,subtype(a1)

		move.w	a0,respawn_addr(a1)
		bra.w	CreateNewSprite4
; ---------------------------------------------------------------------------

loc_1BA40:
		tst.w	4(a0) ; is ID word present ? 0 = x ,2 = y ,4 = ID
		bpl.s	loc_1BA4A ; if so branch here
		addq.w	#8,a0   ; if not branch to next object in layout
		moveq	#0,d1
		rts
; ---------------------------------------------------------------------------

loc_1BA4A:
		move.w	(a0)+,d7
		move.w	(a0)+,d1
		move.w	d1,d2
		bmi.s	loc_1BA62
		and.w	d5,d1
		cmp.w	d3,d1
		bhs.s	loc_1BA64
		cmp.w	d4,d1
		bls.s	loc_1BA64
		addq.w	#4,a0
		moveq	#0,d1
		rts
; ---------------------------------------------------------------------------

loc_1BA62:
		and.w	d5,d1

loc_1BA64:
		move.w	d7,x_pos(a1)
		move.w	d1,y_pos(a1)
		rol.w	#3,d2
		andi.w	#3,d2
		move.b	d2,render_flags(a1)
		move.b	d2,status(a1)
		movea.l  a0,a3 ; lower byte of ID
		move.w	(a0)+,d2
	;	add.w	d2,d2
		;add.w	d2,d2
		move.l	(a4,d2.w),(a1)
		move.w	(a0)+,subtype(a1)

		move.w	a0,respawn_addr(a1)
		bset	#7,(a3)
		bra.s	CreateNewSprite4
; ---------------------------------------------------------------------------

loc_1BA92:
		tst.w	4(a0)
		bpl.s	loc_1BA9C
		addq.w	#8,a0
		moveq	#0,d1
		rts
; ---------------------------------------------------------------------------

loc_1BA9C:
		move.w	(a0)+,d7
		move.w	(a0)+,d1
		move.w	d1,d2
		bmi.s	loc_1BAB4
		and.w	d5,d1
		cmp.w	d3,d1
		blo.s	loc_1BAAE
		cmp.w	d4,d1
		bls.s	loc_1BAB6

loc_1BAAE:
		addq.w	#4,a0
		moveq	#0,d1
		rts
; ---------------------------------------------------------------------------

loc_1BAB4:
		and.w	d5,d1

loc_1BAB6:
		move.w	d7,x_pos(a1)
		move.w	d1,y_pos(a1)
		rol.w	#3,d2
		andi.w	#3,d2
		move.b	d2,render_flags(a1)
		move.b	d2,status(a1)
		lea     (a0),a3 ; lower byte of ID
		move.w	(a0)+,d2
	;	add.w	d2,d2
		;add.w	d2,d2
		move.l	(a4,d2.w),(a1)
		move.w	(a0)+,subtype(a1)

		move.w	a0,respawn_addr(a1)
		bset	#7,(a3)
CreateNewSprite4:
		subq.w	#1,d0
		bmi.s	locret_1BAF0

loc_1BAE6:
		lea	next_object(a1),a1
		tst.l	(a1)
		dbeq	d0,loc_1BAE6

locret_1BAF0:
		rts

; ===========================================================================
; ---------------------------------------------------------------------------
; Single object loading subroutine
; Find an empty object array
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||
SingleObjLoad_s1:
		lea	(Dynamic_Object_RAM).w,a1 ; a1=object
         	move.w	#(Dynamic_Object_RAM_End-Dynamic_Object_RAM)/object_size-1,d0

loc_DA94:
		                   ;new format ;v
                lea	next_object(a1),a1
		tst.l	(a1)
		dbeq	d0,loc_DA94	; repeat until end

locret_DAA0:
		rts
; End of function SingleObjLoad


; ---------------------------------------------------------------------------
; Single object loading subroutine
; Find an empty object at or within < 12 slots after a3
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; loc_18016:

; ===========================================================================

;---------------------------------------------------------------------------------------
; CNZ object layouts for 2-player mode (various objects were deleted)
;---------------------------------------------------------------------------------------

; Macro for marking the boundaries of an object layout file
ObjectLayoutBoundary macro
	dc.w	$FFFF, $0000, $0000
    endm
even
PlayerObjPlacer:
      move.w	(Ctrl_1).w,d0	; copy new held buttons, to enable joypad control
      move.w    d0,(Ctrl_1_logical).w
      move.w    d0,PreviousControl.w
      move.w    d0,-(sp)
      bsr.w     ObjPosEditor
      move.w    (sp)+,d0
      bsr.w     PlaceAnObjectAndCycle
      cmp.w     PreviousControl.w,d0
      beq.s     .MoveOn
      move.w    d0,PreviousControl.w
      clr.w     x_vel(a0)
      clr.w     y_vel(a0)
 .MoveOn:

      jsr	(ObjectMove).l
      lea      (ObjEditorAVZDefinition).l,a4
      move.l    a4,-(sp)
      lea      (ObjEditorAVZDefinition_End).l,a6
      adda.w   ObjPosCycleFrame.w,a4
      movea.l  a4,a5
      suba.l   a6,a5    ; end - a5
      move.l   a5,d6
      bne.s    .Countinue
      movea.l  (sp)+,a4
      clr.w    ObjPosCycleFrame.w
      subq.w   #4,sp
 .Countinue:
      addq.w   #4,sp
      lea      (ObjPosEditorData).l,a5
      move.w   (a4)+,(a5)+
      move.l  (a4)+,mappings(a0)
      move.w   (a4)+,(a5)+
      move.w  (a4)+,art_tile(a0)
      jmp    Draw_Sprite
ObjPlacerSetControls:
      btst	#button_up,d0; is up being pressed?
      beq.s	.NotUp			; if not, branch
      subi.w     #$10,y_vel(a0)
 .NotUp:
      btst	#button_down,d0	; is down being pressed?
      beq.s	.NotDown			; if not, branch
      addi.w     #$10,y_vel(a0)
  .NotDown:
      btst	#button_left,d0	; is up being pressed?
      beq.s	.Notleft			; if not, branch
      subi.w     #$10,x_vel(a0)
 .Notleft:
      btst	#button_right,d0	; is down being pressed?
      beq.s	.NotRight			; if not, branch
      addi.w     #$10,x_vel(a0)
 .NotRight:

      rts

      ; pressing A and then putting data into chunk table ........... you would also have to use dynamic ram ...
PlaceAnObjectAndCycle:
      btst	#button_B,d0; is B being pressed?
      bne.w	.PlacerUnDo
      btst	#button_C,d0; is C being pressed?
      bne.w	.PlacerObjectCycle
      btst	#button_A,d0; is A being pressed?
      beq.w	.Return
      lea      ObjPosEditorPrevObRam.l,a6
      lea      (Dynamic_Object_RAM).w,a1
      jsr      Create_New_Sprite3.loop ; cycle until you read the locker at the end of ram
      move.l   #PosEditorFlickerOb,(a1)
      move.l   mappings(a0),mappings(a1)
      move.w   art_tile(a0),art_tile(a1)
      move.b   render_flags(a0),render_flags(a1)
      move.w   priority(a0),priority(a1)
      lea     (ObjectLayoutBuff).l,a3
      lea      ObjPosEditorData.l,a5
      move.w  #(ObjPosEditorData_End-ObjPosEditorData)/ObManagerRamLayoutSize-1,d6
 .loopFindSlots:
      tst.w    (a3)  ; is something here ?
      bne.s    .HasSlot     ; if yes check next
      move.w   x_pos(a0),Layoutx_pos(a3)
      move.w   y_pos(a0),Layouty_pos(a3)
      move.w   (a5),ID(a3)
      clr.b    $9(a3)
      move.w   $2(a5),LayoutSubtype(a3)
      moveq    #0,d6 ; cancle searching ram
      addq.w   #1,ObManagerObjsAmount.w
      move.w   a1,(a6)+
      move.l   a3,(a6)+
      st      SramPosEditorToggle.w
      move.w   ObManagerObjsAmount.w,SavedObManagerObjsAmount.w
  .HasSlot:
      lea     ObManagerRamLayoutSize(a3),a3

      dbf      d6,.loopFindSlots
      move.w   x_pos(a0),x_pos(a1)
      move.w   y_pos(a0),y_pos(a1)
   .Return:
      rts
  .PlacerObjectCycle:
      addi.w  #$A,ObjPosCycleFrame.w
      rts
.PlacerUnDo:
      lea   ObjPosEditorPrevObRam.l,a6
      movea.w (a6)+,a1
      jsr      DeleteObject2
      movea.l (a6)+,a2
      clr.l   (a2)+
      clr.l   (a2)+
      clr.w   (a2)+
      rts
PosEditorFlickerOb:
      tst.b    render_flags(a0)
      bpl.s    ++
      bchg	#0,routine(a0)
      bne.s   +
      rts
+
      jmp    Draw_Sprite
+
      jmp    DeleteObject
ObjEditorAVZDefinition:
       dc.w $94*$4 ; ID
       dc.l Map_Skorp  ;Map
       dc.b   $C0    ; subtype
       dc.b    0   ; subtype 2
       dc.w   make_art_tile(ArtTile_ArtKosM_Skorp,1,0) ; art addr

       dc.w $95*$4 ; ID
       dc.l Map_Sandworm  ;Map
       dc.b   $0    ; subtype
       dc.b    0   ; subtype 2
       dc.w   make_art_tile(ArtTile_ArtKosM_SandWorm,1,0) ; art addr
ObjEditorAVZDefinition_End
ObjManagePositionsEditor:

      lea     (ObjectLayoutBuff).l,a3
      move.w  SavedObManagerObjsAmount.w,d7
  .loop:
     ; tst.w    (a3)  ; is something here ?
      ;beq.s    .NoObjHere     ; if yes check next
      tst.b     $9(a3)
      bne.s     .NoObjHere
      movem.w  (a3),d1/d2 ; load x pos  and y post at d2
      and.w   Screen_Y_wrap_value.w,d2 ; align to y bounds
      sub.w   (Player_1+y_pos).w,d2  ; get objects y range from players y range
      bpl.s   .ObManagerYlevel     ; if its positice branch
      neg.w   d2              ; if its negative reverse it to positive
  .ObManagerYlevel:
      cmpi.w  #$E0,d2  ; is object away from sonic 100 pixels from screen ?
      bhs.s   .NoObjHere ;.ObManagerCheckXCords;.ObjSetOffScreen ; if not check other objs
  .ObManagerCheckXCords:
      sub.w   (Player_1+x_pos).w,d1
      bpl.s   .MirrorXLevel
      neg.w   d1
   .MirrorXLevel:
      cmpi.w  #$128,d1  ; is object away from sonic 128 pixels from screen ?
      bhs.s   .NoObjHere;.ObjSetOffScreen ; if not check other objs
      lea	  (Dynamic_Object_RAM).w,a1
      jsr      Create_New_Sprite3.loop ; cycle until you read the locker at the end of ram
      move.w   $0(a3),x_pos(a1) ; get x pos into object
      move.w   $2(a3),d1 ;2,3
      move.w   d1,d5
      andi.w   #$FFF,d1
      rol.w	   #3,d5
      andi.w   #3,d5
      move.b   d5,render_flags(a1) ; get render for object
      move.b   d5,status(a1)
      move.w   d1,y_pos(a1)  ; get y pos
      movea.l  (Object_index_addr).w,a4 ; faster than the other method by 2 cycles ig
      adda.w   4(a3),a4  ;4,5  ; object list +id *$4
      move.l   (a4)+,(a1)        ; get object pointer
      move.w   6(a3),subtype(a1)  ; get subtype
      ori.b    #1,$9(a3)        ; set spawned flag
      move.l   a3,d6           ; copy layout range
      subi.l   #RAM_Start,d6   ; subtract it from ram start example $FF3800 leaving $3800 and we can store that number in a word
      move.w   d6,respawn_addr(a1); get our location in layout RAM
      moveq    #0,d7 ; cancle searching ram

 .NoObjHere:
      lea     ObManagerRamLayoutSize(a3),a3
      dbf      d7,.loop

      rts

 ObjPosEditor:
		moveq	#0,d4
		move.w	#1,d1
		move.b	(Ctrl_1_pressed).w,d4
		andi.w	#$F,d4
		bne.s	.IsntZero
		move.b	(Ctrl_1).w,d0
		andi.w	#$F,d0
		bne.s	.InControll
		move.b	#$C,(Debug_camera_delay).w
		move.b	#$F,(Debug_camera_speed).w
		rts
; ---------------------------------------------------------------------------

 .InControll:
		subq.b	#1,(Debug_camera_delay).w
		bne.s	.Delay
		move.b	#1,(Debug_camera_delay).w
		addq.b	#1,(Debug_camera_speed).w
		bne.s	.IsntZero
		move.b	#-1,(Debug_camera_speed).w

 .IsntZero:
		move.b	(Ctrl_1).w,d4

 .Delay:
		moveq	#0,d1
		move.b	(Debug_camera_speed).w,d1
		addq.w	#1,d1
		swap	d1
		asr.l	#4,d1
		move.l	y_pos(a0),d2
		move.l	x_pos(a0),d3
		btst	#0,d4
		beq.s	.UppeyYBound
		sub.l	d1,d2
		moveq	#0,d0
		move.w	(Camera_min_Y_pos).w,d0
		swap	d0
		cmp.l	d0,d2
		bge.s	.UppeyYBound
		move.l	d0,d2

 .UppeyYBound:
		btst	#button_down,d4
		beq.s	.AroundCamY
		add.l	d1,d2
		moveq	#0,d0
		move.w	(Camera_Max_Y_pos).w,d0
		addi.w	#$DF,d0
		swap	d0
		cmp.l	d0,d2
		blt.s	.AroundCamY
		move.l	d0,d2

 .AroundCamY:
		btst	#button_left,d4
		beq.s	.NotLeftMove
		sub.l	d1,d3
		bcc.s	.NotLeftMove
		moveq	#0,d3

 .NotLeftMove:
		btst	#button_right,d4
		beq.s	.NotRight
		add.l	d1,d3

 .NotRight:
		move.l	d2,y_pos(a0)
		move.l	d3,x_pos(a0)
                rts



