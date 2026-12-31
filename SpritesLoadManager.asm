            ;   move.w Obj_placement_routine.w,d0
			;   jmp    SpritesLayoutRoutines(pc,d0.w) ; pshhh who needs a table 
;	SpritesLayoutRoutines:
	    ;       bra.w   SpritesLoadObjectIndex
        ;;     
		;	   bra.w   SpriteLayoutprocess 
		 rts 
	 
;==============================================================================================
;Routine that sets up object index and sets up layout location and re arranges layout into ram 
;----------------------------------------------------------------------------------------------		
SpritesLayoutSetup:		; this routine is accsessed through level code 
		;a0 object file in ROM  
		;a4 Object file rearranged in ram 
		; a5 ;each $C0 bytes is a row of chunks  *12 times $100 pixels downward each row 
        ; d2 ( how many objects in previous H chunk 
        ;ManagerLastYLevel.l ; current y row 
        ;d6 unused 
        		

	 
		 movea.l  Previous_LayoutBuffOb.l,a4  ; get sections 

	     
		 move.w  #ObLevelXLimit,d6 
		 move.w  d6,ObjectHorizChunkAmount.w 
		 moveq   #0,d7
		 
		 moveq   #0,d5 
		 move.b  ManagerLastYLevel.l,d5 
		
         mulu.w  #(ObLevelXLimit*$2),d5 ;  
	 
		 lea     (a5,d5.w),a3 ; get counters addresses 
		 
		 moveq   #0,d5 
		 move.b  ManagerLastYLevel.l,d5 
		 mulu.w  #(ObLevelXLimit),d5
		 lea     (a6,d5.w),a6
		 move.l  a4,a2 ; get NEXT horiz chunk ( previous chunk after the enries of horiz chunks were setteled in ram) 
	.LoopChkAllHoriz:	 
		 movea.l   SpritesLayoutAddress.w,a0
		
		 move.w    (a0)+,d0  
		 
; flaw found where it actually loops the same data :>
		 
	
	     moveq     #0,d3 ; level counted sizes
		 
		.LoopLayoutInsert:
		
		 moveq   #$0,d1 
		 move.b   0(a0),d1 ; get x pos if its within range $3FFF to 0 then insert it 
		 andi.b  #$3F,d1 
		 cmp.b   d7,d1 
		 bne.s   .NotCurrentVertichunk
		 
		 
		 
         moveq   #$0F,d1 
		 and.b   2(a0),d1 
	
		 
		 cmp.b   ManagerLastYLevel.l,d1  ; does object y match the current layer 
		 bne.s   .NotCurrentVertichunk ; no then branch 
		 ; if say this is in region y and region y is 0 then insert this anyway its in the right data region 
		 ; this has to be inserted even if cords are wrong but within y range find a chunk for it 
		 
		 
		
		 
                                       ; yes include in data 
		 move.w  (a0),(a4) ; get x pos of object 
		 move.w  2(a0),2(a4)	 

         moveq   #0,d1 		 
		 move.b  4(a0),d1 
		 lsl.w   #2,d1 
		 move.w  d1,4(a4)
		 move.b  $5(a0),$6(a4)   
		 movea.l   SpritesLayoutAddress.w,a1
		 moveq    #$0,d1 
		 move.b   -2(a1),d1  
		 cmpi.b  #$8,d1 
		 bne.s    .ItsSonic2and3Format
		 ; overwrites previous stuff to the custom one
         clr.l    $4(a4)		 
		 move.l   $4(a0),$4(a4) ; get subtype1,2,addr (ID,LayoutSubtype,LayoutSubtypeSecondary)
		 
		 .ItsSonic2and3Format:
		 move.l  #'MDDC',8(a4) 
		 clr.b   9(a4)
		 
		
		 addq.w  #$1,d3 ; there is an object in this y level ( count an object in here)
		 

		 lea     LiveMapObjectSize(a4),a4 
		 
    .NotCurrentVertichunk:	
         movea.l   SpritesLayoutAddress.w,a1 
	     cmpi.b  #$8,-2(a1) 
		 bne.s    .ItsSonic2and3Format_Next
		 lea     $8(a0),a0 
		 bra.s    .CountinueToLoopAndFind
	.ItsSonic2and3Format_Next:	
         lea     $6(a0),a0 	
		 .CountinueToLoopAndFind:

		 dbf      d0,.LoopLayoutInsert

         move.w  d7,d4 ; current horiz chunk 
		 add.w   d4,d4 ; by 2 because each $c0 cycle throgh it 
        
		 ; ok so this needs to be $C0 per layout sections  $c0*$12 = $D80
          
		 move.w  a2,(a3,d4.w) ; addresses location for each chunk

		 
         move.b  d3,(a6,d7.w) ; amount of object in a chunk ( no way paasses $7F )		 
		 moveq   #0,d3 
		 move.l  a4,a2 
		 addq.w  #$1,d7 ; horiz chunk 
		 
		 move.w  #'DZ',$A-$C(a4)  ; mark end of horiz chunk 
		 cmp.w   #ObLevelXLimit,d7 
		 blo.w   .LoopChkAllHoriz 
		 
		 
		 
	
		
		 

		 
		 move.l  a4,Previous_LayoutBuffOb.l ; contains y secting for ram addresses 
		 
		 lea     LayoutYHeadAddress+$4.l,a0 ; get sections 
		 move.w  d2,d5 
		 lsl.w   #2,d5  ; multiply by $4 
		 
		 move.l  a4,(a0,d5.w) ; memorize addresses
		 
		 move.b  #'F',$8-$C(a4) 

		 ; this is pretty movable 
		 
		 move.w	#Vint_Level-Vint_SwitchTbl	,(Vint_routine).w; create frames this is done $12 times 
   	     jsr  	WaitForVint
	;	 PlaySfxSpecial  sfx_Lamppost ; this means a level with $C0 chunks is finished 
		 
.return:	
	    
		rts 
ObManageLayerCleanUp:
            lea   ObjectLayoutBuff.l,a4 
            move.w #(ObjectLayoutBuff_End-ObjectLayoutBuff)/$C-1,d0 
			.LoopWriteWordsInRam:
			;move.l #'BANN',(a4)+ 
			;move.l #'BANN',(a4)+ 
			;move.l #'BANN',(a4)+ 
			clr.l  (a4)+
			clr.l  (a4)+
			clr.l  (a4)+
            dbf    d0,.LoopWriteWordsInRam
			
	  	    move.w	#Vint_Level-Vint_SwitchTbl	,(Vint_routine).w; create frames this is done $12 times 
   	        jsr  	WaitForVint
	   	    lea    (YLayerObjectAmount).l,a5 ; only $24 bytes i think  
		 
			move.w   #(ObLevelXLimit*ObLevelYLimit),d0
-			
			clr.w   (a5)+ 
			dbf     d0,- 
			;move.l  #"HI",(a5)
			

			clearRAM ObManagerLoopAmountPerX,ObManagerLoopAmountPerX_End
            rts 		
ROOMLoadIDIndex:	dc.b -$1,$0,-$1,$0,-$1,$0
                    dc.b $0,$0,$1,$0,$1,$0 ; $B0 
					dc.b $1,$0,$1,$1
                    even 
ROOMLoadFrontBack:
                    dc.b -$1,$0,$1,$0
                    even 		
StripsSizes: 
            dc.w  0 
            dc.w  (ObLevelXLimit*$2)
            dc.w  (ObLevelXLimit*$2)*2
            dc.w  (ObLevelXLimit*$2)*$3
            dc.w  (ObLevelXLimit*$2)*$4 
            dc.w  (ObLevelXLimit*$2)*$5 
            dc.w  (ObLevelXLimit*$2)*$6 
            dc.w  (ObLevelXLimit*$2)*$7 
            dc.w  (ObLevelXLimit*$2)*$8 
            dc.w  (ObLevelXLimit*$2)*$9 
            dc.w  (ObLevelXLimit*$2)*$A 
            dc.w  (ObLevelXLimit*$2)*$B 
            dc.w  (ObLevelXLimit*$2)*$C 
            dc.w  (ObLevelXLimit*$2)*$D 
            dc.w  (ObLevelXLimit*$2)*$E 
            dc.w  (ObLevelXLimit*$2)*$F 
			
            even   			
SpriteLayoutprocess:
         ;  move.w	(Camera_X_pos).w,d0
	     ;  andi.w	#$FF80,d0
	     ;  cmp.w	(CameraPrevious_X_pos).w,d0	; is the X range the same as last time?
	     ;  beq.w	.return	; if yes, branch (rts)
	     ;  move.w   d0,CameraPrevious_X_pos.w 

		 
		 ;moveq   #-1,d6
		 move.b  #-$1,ObTempRoomFrontBackID.l 
		 move.b  #-$1,ObTempRoomVertiLowID.l 
         move.b  #$3,ObAmountOfFroontRooms.l 
         move.b  #$3,ObAmountOfVertiRooms.l  		 
		 .LoadAllRooms:
		 
		 moveq   #0,d0
		 move.b (Player_1+y_pos).w,d0
		 add.b   ObTempRoomVertiLowID.l,d0 
	;	 bpl.s   .Positive
	;	 moveq   #0,d0 
	;.Positive:	 
         andi.b  #$0F,d0
	;	cmpi.w  #$F,d0 
	;	blo.s   .NotHigher
	;	moveq   #$F,d0 
	;.NotHigher:	
		 
		 
         add.w   d0,d0 	   
	     move.w  StripsSizes(pc,d0.w),d0 ; for d0 every $BE is a 100 horiz chunks in in front with their prespective bytes that contains the loop amount of objects in a chunk 
		 move.w  d0,d6 
		 asr.w   d6 
		
		 
		 
         moveq   #$0,d1		 
         move.b (Player_1+x_pos).w,d1 
		 add.b   ObTempRoomFrontBackID.l,d1 
		 andi.b  #$3F,d1
		 
	
         
		 
         lea     ObManagerLoopAmountPerX.l,a6 
 		 
		 moveq  #0,d7 
		 lea     (a6,d6.w),a6 
		 move.b  (a6,d1.w),d7 ; get amount of loop in this chunk 
		
		 add.w  d1,d1 

		
		 lea    (YLayerObjectAmount).l,a5 ; horiz chunks addresses 
		 lea    (a5,d0.w),a5 ; ( every (ObLevelXLimit*$2) is a new chunk vertically 
		 moveq   #-$1,d3 
		 move.w (a5,d1.w),d3 ; get addr of chunk ;( in the future this will contains a word that loops moved in map objects the feature is there but not used in this demo 
		 
		 
		 move.l d3,a4 ; get addr 
		
		 

 .ChkObjectYLevel:		 
          tst.b   9(a4) ; has object been loaded ? 
		  bne.s    .LoadSpriteNextLoo ; if so go to next 
		  move.w   (a4),d3 ; even further optimization by removing this and adding horiz chunks 
		  sub.w    Player_1+x_pos.w,d3 
		  bpl.s    .Mirrnot
		  neg.w    d3 
	.Mirrnot:	  
	      cmpi.w   #$128,d3 
		  bhs.s    .LoadSpriteNextLoo


          jsr      Create_New_Sprite ; cycle until you read the locker at the end of ram
		  bne.s    .LoadSpriteNextLoo 
		  move.w   (a4),x_pos(a1) ; get x pos into object
          move.w   $2(a4),d1 ;2,3
          move.w   d1,d5
          andi.w   #$FFF,d1
          rol.w	   #3,d5
    	  andi.w   #3,d5
	      move.b   d5,render_flags(a1) ; get render for object
	      move.b   d5,status(a1)
          move.w   d1,y_pos(a1)  ; get y pos
		  
          

		  movea.l  (Object_index_addr).w,a5 ; faster than the other method by 2 cycles ig
          adda.w   4(a4),a5  ;4,5  ; object list +id *$4
          move.l   (a5)+,(a1)        ; get object pointer
		  
          move.w   6(a4),subtype(a1)  ; get subtype
	 
		  move.b   #$1,9(a4) ; command it to stop calling this object 
		  move.w   a4,respawn_addr(a1)
		;  PlaySfxSpecial  sfx_Lamppost 
 .LoadSpriteNextLoo:		  
		  
		  lea     LiveMapObjectSize(a4),a4 ; that should do it ?
		  dbf     d7,.ChkObjectYLevel
	 ; .return:
	      addq.b  #1,ObTempRoomFrontBackID.l  
	      subq.b   #1,ObAmountOfFroontRooms.l
          bpl.w     .LoadAllRooms
		  
		  move.b  #-$1,ObTempRoomFrontBackID.l 
		  move.b  #$3,ObAmountOfFroontRooms.l
		  
		  addq.b  #1,ObTempRoomVertiLowID.l  
          subq.b   #1,ObAmountOfVertiRooms.l
          bpl.w     .LoadAllRooms		  
		  
          ;dbf     d4,.LoadAllRooms	
 .return:		  
          rts  
     		
;=====================================================================================================================
; routine that keeps the layout index for selected zones as sonic 2's and alters it to sonic 3's if not the right zone 
;=====================================================================================================================		
PossibleZoneIndexChange:
         dc.b    green_hill_zone
         dc.b    hidden_palace_zone
         dc.b    casino_night_zone
         dc.b    FlameFactory
         dc.b    labyrinth_zone
         dc.b    $F0
         even		
		   
SpritesLoadObjectIndex:
        move.l	#Obj_Index,d0
        tst.b   (s3k_level_mode).w
        beq.s   NormalS3kList.MatchesZone
        move.b   Current_Zone.w,d5
        moveq   #0,d4
        moveq   #0,d3
 .LoopChkLvl:
        move.b   PossibleZoneIndexChange(pc,d4.w),d2
        move.b   d2,d3
        cmp.b    d2,d5
        beq.s    NormalS3kList.MatchesZone
        addq.b   #1,d4
        tst.b    d3
        bpl.s    .LoopChkLvl


NormalS3kList:
        move.l	#Sprite_ListingK,d0


 .MatchesZone:
        move.l	d0,(Object_index_addr).w  ; get objects listing (this is leftover but since mainmemory wont fix sonlvl to suppport custom format it sticks .fuck you main memory))
        
		move.w	(Current_ZoneAndAct).w,d0 ; If level == $0F01 (ARZ 2)...
	    ror.b	#1,d0
	    lsr.w	#5,d0
        tst.b   (s3k_level_mode).w
        beq.s   .Sonic2ObFile
    	lea	(Off_S3ObjLayout).l,a0
        bra.s   .Sonic3ObFile
 .Sonic2ObFile:
	    lea	(Off_Objects).l,a0	; Next, we load the first pointer in the object layout list pointer index,  Off_S3ObjLayout

 .Sonic3ObFile:
		move.l	(a0,d0.w),a0 
		tst.b    CurrentIndoorSection.w
		beq.s    .NotPointActs
		move.b    CurrentIndoorSection.w,d0 
		subq.b   #1,d0 
		lea	     (OffIndoorSelections).l,a0
		lsl.w    #2,d0 
		move.l	 (a0,d0.w),a0 
		
	 .NotPointActs:	
		moveq    #0,d0 ; clear zone calculations
        move.w  (a0)+,d1    ;+2
		move.l  a0,SpritesLayoutAddress.w 
        move.w  (a0)+,d0 ; get our header thanks object file +2
        move.w  d0,ObManagerObjsAmount.w
		
		
		
		addq.w  #$4,Obj_placement_routine.w ; goes to next routine 
		move.w  #$C0,ObjectHorizChunkAmount.w  ; amount to loop 
		rts	
	OffIndoorSelections:	
	   dc.l 0  ; avz norm 
		dc.l Objects_AVZ_1_Point1 
	
		ObjectLayoutTest:
		dc.w   $4 ; header 
		
	    dc.w   $40,$40 
		dc.w   $FF,'I' ; subtype1,2 and id  
		
		dc.w   $90,$10
		dc.w   $FF,'S' ; subtype1,2 and id
		
        dc.w   $90,$20
		dc.w   $FF,'J' ; subtype1,2 and id 
		
        dc.w   $56B0,$26C
		dc.w   $FF,'Z' ; subtype1,2 and id 
 
        dc.w   $10,$40 
		dc.w   $FF,'Q' ; subtype1,2 and id  
		 
