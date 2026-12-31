; inserts into a list so you wont call objects every frame 
; you can execute an object through this method so you can skip run object entierly 
; much more stable than s3k 
; removes an issue with s3k that being when an object is deleted sometimes its displayed at the same frame which flickers every sprite by 1 frame 
; its unnoticable most of the time but its not present here 
; its done to be stable not fast as it lacks to delete the loops of finding a new sprite slotter 
; next build ill improve only the find new slot bit do hit me in dms if you think otherwise 
InitSpriterManager:       ; routine that clears this part of chunk table ram
             ;clearRAM Sprite_Lister_Table,Sprite_Lister_Table_End
             lea       Sprite_Lister_Table.l,a1
             moveq     #$7,d1

             moveq     #0,d2
             moveq     #0,d3
             moveq     #0,d4
             moveq     #0,d5
             moveq     #0,d6
             movea.l   #0,a2
             movea.l   #0,a3
  .LoopSpriteListLevel:
             moveq     #$4F,d0
  .LoopClearSpriteList:
             movem.w   d2-d6/a2-a3,(a1)
             adda.l    #$C,a1
             dbf       d0,.LoopClearSpriteList
             dbf       d1,.LoopSpriteListLevel



            ; move.l   #'Team',HexLettersRam.w
             lea       Sprite_Lister_Table.l,a4
             move.l    a4,LinkListTail.w
             move.l    a4,LinkedListHead.w

             adda.l   #SpriteQeueSize,a4
             move.l    a4,LinkListTail2.w
             move.l    a4,LinkedListHead2.w

             adda.l   #SpriteQeueSize,a4

             move.l    a4,LinkListTail3.w
             move.l    a4,LinkedListHead3.w

             adda.l   #SpriteQeueSize,a4

             move.l    a4,LinkListTail4.w
             move.l    a4,LinkedListHead4.w
                adda.l   #SpriteQeueSize,a4

             move.l    a4,LinkListTail5.w
             move.l    a4,LinkedListHead5.w
             adda.l   #SpriteQeueSize,a4

             move.l    a4,LinkListTail6.w
             move.l    a4,LinkedListHead6.w

             adda.l   #SpriteQeueSize,a4

             move.l    a4,LinkListTail7.w
             move.l    a4,LinkedListHead7.w

             adda.l   #SpriteQeueSize,a4

             move.l    a4,LinkListTail8.w
             move.l    a4,LinkedListHead8.w
			 move.w  #ObRamLostRingsBuffer,ObAddrLostRings.w ; remembers first entry of set rings
             ;clr.w     SpriteEnableFlag.w

             rts
             ; assume a0 points to the new sprite
    ; assume a3 points to the sprite list head



InitDrawingSprites: ; routine that inserts object in SpritesListTable which contains sprites for next and previous routine and the object ram addr
                   
                 tst.w  prioritylist(a0)
                 bne.s   .fail

                 tst.l  mappings(a0)
                 beq.w  .fail


                ; what this basically does 
				; checks if head has something 
                ; if it does then this is an already set level 
                ; if it doesnt it sets the first object into a location 				

                 lea       HeadAndTailListIndex(pc,d1.w),a6
                 move.l    (a6),a4 ; load SpriteList location
                 move.l    $4(a6),a5
                 move.l    (a5),a5
                 tst.b     (a5)  ; this doesnt test only for the level it tests if the head contains anything too ( checks if head has something)
                 beq.s     .SpriteStartsLevel

                 move.l    $8(a6),a5 ; use tail
                 move.l    a5,a6
                 move.l    (a5),a5 ; get the last entry addr 

                 moveq     #$4F,d0
.loopFindGap:
                 tst.w     SpriteInUse(a4)  ; Check if the slot is in use
                 beq.s     .Found           ; If not, we found our slot

                 adda.w    #SpriteRenderSize, a4 ; Move to the next slot
                 dbf       d0, .loopFindGap      ; Decrement counter and loop

                  rts                             ; Return if no empty slot is found (should not happen if the list has free slots)

.Found:


                           ; inserts priority level id
                 move.b    d1,SpriteInUse(a4) ; same with SpriteBit set as used   (d1 is later used to delete from the right head and tail)
                
                 move.b    d2,SpriteBit(a4)
                 move.w    a0,SpriteObAddr(a4)   ; connect object ram

                 move.l  a4,SpriteNextOb(a5) ; link new slot to old slot ; connect the new object to last object in this frame 
                 move.l  a5,SpritePrevOb(a4) ; link a1 to new slot
                 move.l     a4,(a6) ; update this for next objects ; insert in tail (updates tail)
                 move.w    a4,prioritylist(a0)   ; an addr that contains the used entry which you can re use from objects code
   .fail:
                 rts
 .SpriteStartsLevel:
                 move.l    a6,-(sp)
                 move.l    $8(a6),a5 ; use tail
                 move.l    a5,a6
                 move.b    d1,SpriteInUse(a4) ; same with SpriteBit set as used   (d1 is later used to delete from the right head and tail)
              
                 move.b    d2,SpriteBit(a4)  ; sprite render id
                 move.w    a0,SpriteObAddr(a4)   ; connect object ram
                 move.l     a4,(a6) ; update this for next objects ; insert in tail 
                 move.w    a4,prioritylist(a0)   ; an addr that contains the used entry which you can re use from objects code
                 move.l    (sp)+,a6
                 move.l    $4(a6),a6
                 move.l    a4,(a6) ; set up this priority level in head * ( insert entry at head 
                 rts

HeadAndTailListIndex: dc.l 0      ; blank because if these are set the object will never count as used
                      dc.l 0
                      dc.l 0 ;0 

                      dc.l Sprite_Lister_Table
                      dc.l LinkedListHead
                      dc.l LinkListTail ;0 

                      dc.l Sprite_Lister_Table2
                      dc.l LinkedListHead2 ;$80 
                      dc.l LinkListTail2

                      dc.l Sprite_Lister_Table3
                      dc.l LinkedListHead3 ;$100
                      dc.l LinkListTail3


                      dc.l Sprite_Lister_Table4
                      dc.l LinkedListHead4 ; $180 
                      dc.l LinkListTail4


                      dc.l Sprite_Lister_Table5
                      dc.l LinkedListHead5 ; $200 
                      dc.l LinkListTail5


                      dc.l Sprite_Lister_Table6
                      dc.l LinkedListHead6 ; $280 
                      dc.l LinkListTail6


                      dc.l Sprite_Lister_Table7
                      dc.l LinkedListHead7 ; $300 
                      dc.l LinkListTail7

                      ; $380  
                      dc.l Sprite_Lister_Table8
                      dc.l LinkedListHead8
                      dc.l LinkListTail8



ObjDisableDisplay:
          lea     RAM_Start.l,a3
          move.w  prioritylist(a0),d5
          beq.s   .return
          adda.w  d5,a3
          tst.b   SpriteBit(a3)
          bmi.s   .return
          neg.b   SpriteBit(a3)

  .return:
         rts
ObjEnableDisplay:
          lea     RAM_Start.l,a3
          move.w  prioritylist(a0),d5
          beq.s   .return
          adda.w  d5,a3
          tst.b   SpriteBit(a3)
          bpl.s   .return
          neg.b   SpriteBit(a3)

 .return:
          rts
ObjDisplayFlickered:
     
	   moveq  #-$1,d5 
       move.w prioritylist(a0), d5
       beq.s  .return
       move.l d5,a3
       neg.b  SpriteBit(a3)
  .return:
       rts


InsetObjSpriteQeue2:
                    rts


RenderSpritesHeads: dc.l  LinkedListHead
                  dc.l  LinkedListHead2
                  dc.l  LinkedListHead3
                  dc.l  LinkedListHead4
                  dc.l  LinkedListHead5
                  dc.l  LinkedListHead6
                  dc.l  LinkedListHead7
                  dc.l  LinkedListHead8
; not much of an optimization here really 
; besides tailing and heading 
; and mostly some objects dont btst or check irrelevent checks so its still a wip but its better than the shc 2023 build 
; sonic uses a worded mapping frame here 
; the worded frame feature was added after the animation engine for sonic 
; the animation engine for sonic only ever optimizes not needing dplc sometimes which is mathed and takes a few cycles 				  
BuildSprites:
Render_Sprites:   
		;KDebug.WriteLine "Entered BuildSprites..."
         
		moveq	#$4F,d7
		moveq	#0,d6

		lea	(Sprite_Table).w,a6
                tst.b	(Level_started_flag).w
		beq.s	.SkipHUDLoad
		jsr	(BuildHUD).l ; ;these still work because they are raw
		jsr	(BuildRings).l
 .SkipHUDLoad:
                  
                movea.l    #0,a3


loc_1AD4A:

                 lea      RenderSpritesHeads(pc,a3.w),a1
                 move.l   (a1),a1

                 move.l   (a1),a5 ; get head addr 
                 tst.b     SpriteInUse(a5)  ; this doesnt test only for the level it tests if the head contains anything to
                 beq.w    Render_Sprites_NextLevel
                 movea.w  SpriteObAddr(a5),a0 ; load first entry
				 

          ;       subq.w   #1,UpdateDebugReport.w
           ;      bmi.s    .DisplaySpriteObject
  ; KDebug.WriteLine "Got sprite: %<.l a0 sym> (ptr=%<.l (a0) sym>)"


   .DisplaySpriteObject:


                moveq   #0,d6
                move.b  SpriteBit(a5),d6
                bmi.s   Render_Sprites_NextObj
                jsr     DiffrentDrawIndex(pc,d6.w)

Render_Sprites_NextObj: ; a5 is sprite list and it updates to nodes in that sprite list

                movea.l  SpriteNextOb(a5),d0 ; is there anext node ?
                beq.w    Render_Sprites_NextLevel   ; if not then stop list from going further
                movea.l  d0,a5  ; update to next ; update to next node

                movea.w  SpriteObAddr(a5),a0 ; load object ram
                bra.w    loc_1AD4A.DisplaySpriteObject    ; go to routine responsible for function after that routine is done it comes back to Render_Sprites_NextObj after the function is done

  DiffrentDrawIndex:
                ;bra.w 0  ; $0
                nop     ; 2 bytes
                rts     ; 2 bytes
                bra.w DrawNormSprites    ;$4
                bra.w DrawPlayerSprite   ;$8
     DrawNormSprites:
     
		andi.b 	#$7F,render_flags(a0)	; clear on-screen flag
		move.b	render_flags(a0),d6
		move.w	x_pos(a0),d0
		move.w	y_pos(a0),d1

		btst	#6,d6		; is the multi-draw flag set?
		bne.w	loc_1AE58	; if it is, branch
		btst	#2,d6		; is this to be positioned by screen coordinates?
		beq.s	loc_1ADB2	; if it is, branch
		moveq	#0,d2
		move.b	width_pixels(a0),d2

		sub.w	Camera_X_pos_copy.w,d0
		move.w	d0,d3
		add.w	d2,d3		; is the object right edge to the left of the screen?
		bmi.w	ReturnFromRender	; if it is, branch
		move.w	d0,d3
		sub.w	d2,d3
		cmp.w	#320,d3		; is the object left edge to the right of the screen?
		bge.w	ReturnFromRender	; if it is, branch
		addi.w	#128,d0
		sub.w	Camera_Y_pos_copy.w,d1
		move.b	height_pixels(a0),d2

		add.w	d2,d1
		and.w	(Screen_Y_wrap_value).w,d1
		move.w	d2,d3
		add.w	d2,d2
		addi.w	#224,d2
		cmp.w	d2,d1
		bhs.w	ReturnFromRender	; if the object is below the screen
		addi.w	#128,d1
		sub.w	d3,d1
loc_1ADB2:
		ori.b	#$80,render_flags(a0)	; set on-screen flag
		tst.w	d7
		bmi.s	ReturnFromRender
                movea.l	mappings(a0),a1


		moveq	#0,d4
		btst	#5,d6		; is the static mappings flag set?
		bne.s	loc_1ADD8	; if it is, branch
		move.b	mapping_frame(a0),d4
		add.w	d4,d4
                adda.w  (a1,d4.w),a1

		move.w	(a1)+,d4
		subq.w	#1,d4		; get number of pieces
		bmi.s	ReturnFromRender	; if there are 0 pieces, branch

loc_1ADD8:
	;	KDebug.WriteLine "Drawing sprite"
		move.w	art_tile(a0),d5
		jmp	sub_1AF6C(pc)


ReturnFromRender:
                rts


Render_Sprites_NextLevel:
                lea      Render_SpriteTailIndex(pc,a3.w),a1
                move.l   (a1),a1
                move.l   a5,(a1)  ; memeorize this so we dont have to loop  ( tail) ( the node that doesnt have a next node) (a4 is theram varable that stores it)
                adda.w   #$4,a3 ; davance head and list
                cmpa.w   #$1C,a3
                blo.w    loc_1AD4A
                moveq    #0,d5
	;	lea     SpriteQeueSize(a4),a5
	;	move.l   a5,a4

         ;       cmpi.l  #Sprite_Lister_Table+(SpriteQeueSize*$7),a5
          ;      blo.w   loc_1AD4A
RenderSpriteCleanInputTable:

		move.w	d7,d6
		bmi.s	loc_1AE18
		moveq	#0,d0

loc_1AE10:
		move.w	d0,(a6)
		addq.w	#8,a6
		dbf	d7,loc_1AE10

loc_1AE18:
		subi.w	#$4F,d6
		neg.w	d6
		move.b	d6,(Sprites_drawn).w
		tst.w	(Spritemask_flag).w
		beq.s	locret_1AE56
		cmpi.b	#6,(Player_1+routine).w
		bhs.s	loc_1AE34
		clr.w	(Spritemask_flag).w

loc_1AE34:
		lea	(Sprite_Table-4).w,a0
		move.w	#$7C0,d0
		moveq	#$4E,d1

loc_1AE3E:
		addq.w	#8,a0  ;add 8 so that you are at um sprite table +4 meaning next sprite is at $C
		cmp.w	(a0),d0 ; is what ever in a0 = $7C,00
		dbeq	d1,loc_1AE3E
		bne.s	locret_1AE56   ; if not do nothing
		move.w	#1,2(a0) ; set $2 in sprite table 1
		clr.w	$A(a0)   ; clear $A
		subq.w	#1,d1       ; subtract from d1
		bpl.s	loc_1AE3E  ; if there is sptill sprites in qeue then branch

locret_1AE56:
		rts
Render_SpriteTailIndex:
                        dc.l   LinkListTail
                        dc.l   LinkListTail2
                        dc.l   LinkListTail3
                        dc.l   LinkListTail4
                        dc.l   LinkListTail5
                        dc.l   LinkListTail6
                        dc.l   LinkListTail7
                        dc.l   LinkListTail8
DrawPlayerSprite:
                     ; sonic is always on screen thats why we dont update render flags here
		move.b	render_flags(a0),d6
		move.w	x_pos(a0),d0
		move.w	y_pos(a0),d1
        

		move.w	Pwdith_pixels(a0),d2

		sub.w	Camera_X_pos_copy.w,d0
		move.w	d0,d3
		add.w	d2,d3		; is the object right edge to the left of the screen?
		bmi.w	ReturnFromRender	; if it is, branch
		move.w	d0,d3
		sub.w	d2,d3
		cmp.w	#320,d3		; is the object left edge to the right of the screen?
		bge.w	ReturnFromRender	; if it is, branch
		addi.w	#128,d0
        	sub.w	Camera_Y_pos_copy.w,d1
		move.w	Pheight_pixels(a0),d2

		add.w	d2,d1
		and.w	(Screen_Y_wrap_value).w,d1
		move.w	d2,d3
		addi.w	#$E0,d2  ; we dont need this amount too
		cmp.w	d2,d1
		bhs.w	ReturnFromRender	; if the object is below the screen
		addi.w	#128,d1
		sub.w	d3,d1

.BuildPlayerSpriteAnyWay:
		tst.w	d7
		bmi.s	.playerreturnDraw
                movea.l	mappings(a0),a1



		move.w	mapping_frame(a0),d4

                adda.w  (a1,d4.w),a1

		move.w	(a1)+,d4
		subq.w	#1,d4		; get number of pieces
		bmi.s	.playerreturnDraw	; if there are 0 pieces, branch


		move.w	art_tile(a0),d5
		jmp	sub_1AF6C(pc)
                .playerreturnDraw:
                         rts
; ---------------------------------------------------------------------------

loc_1AE58:
              ;  lea	(Camera_X_pos_copy).w,a3
		btst	#2,d6		; is this to be positioned by screen coordinates?
		bne.s	loc_1AEA2	; if it is, branch
		moveq	#0,d2

		; check if object is within X bounds
		move.b	width_pixels(a0),d2
		subi.w	#128,d0
		move.w	d0,d3
		add.w	d2,d3
		bmi.w	ReturnFromRender
		move.w	d0,d3
		sub.w	d2,d3
		cmpi.w	#320,d3
		bge.w	ReturnFromRender
		addi.w	#128,d0

		; check if object is within Y bounds
		move.b	height_pixels(a0),d2
		subi.w	#128,d1
		move.w	d1,d3
		add.w	d2,d3
		bmi.w	ReturnFromRender
		move.w	d1,d3
		sub.w	d2,d3
		cmpi.w	#224,d3
		bge.w	ReturnFromRender
		addi.w	#128,d1
		bra.s	loc_1AEE4
; ---------------------------------------------------------------------------

loc_1AEA2:
		moveq	#0,d2
		move.b	width_pixels(a0),d2
		sub.w	Camera_X_pos_copy.w,d0
		move.w	d0,d3
		add.w	d2,d3
		bmi.w	ReturnFromRender
		move.w	d0,d3
		sub.w	d2,d3
		cmpi.w	#$140,d3
		bge.w	ReturnFromRender
		addi.w	#$80,d0
		sub.w	Camera_Y_pos_copy.w,d1 ;???????
		move.b	height_pixels(a0),d2
		add.w	d2,d1
		and.w	(Screen_Y_wrap_value).w,d1
		move.w	d2,d3
		add.w	d2,d2
		addi.w	#$E0,d2
		cmp.w	d2,d1
		bhs.w	ReturnFromRender
		addi.w	#$80,d1
		sub.w	d3,d1

loc_1AEE4:
		ori.b	#$80,render_flags(a0)
		tst.w	d7
		bmi.w	ReturnFromRender
		move.w	art_tile(a0),d5
		movea.l	mappings(a0),a2
		moveq	#0,d4
		move.b	mapping_frame(a0),d4
		beq.s	loc_1AF1C
		add.w	d4,d4
		lea	(a2),a1
		adda.w	(a1,d4.w),a1
		move.w	(a1)+,d4
		subq.w	#1,d4
		bmi.s	loc_1AF1C
		move.w	d6,d3
		jsr	sub_1B070(pc)
		move.w	d3,d6
		tst.w	d7
		bmi.s	SubSpritReturn

loc_1AF1C:
		move.w	mainspr_childsprites(a0),d3
		subq.w	#1,d3
		bcs.s	SubSpritReturn
		lea	sub2_x_pos(a0),a0

loc_1AF2A:
		move.w	(a0)+,d0
		move.w	(a0)+,d1
		btst	#2,d6
		beq.s	loc_1AF46
		sub.w	Camera_X_pos_copy.w,d0
		addi.w	#$80,d0
		sub.w	Camera_Y_pos_copy.w,d1
		addi.w	#$80,d1
		and.w	(Screen_Y_wrap_value).w,d1

loc_1AF46:
		addq.w	#1,a0
		moveq	#0,d4
		move.b	(a0)+,d4  ; get mapping frame
		add.w	d4,d4
		lea	(a2),a1
		adda.w	(a1,d4.w),a1
		move.w	(a1)+,d4
		subq.w	#1,d4
		bmi.s	loc_1AF62
		move.w	d6,-(sp)
		jsr	sub_1B070(pc)
		move.w	(sp)+,d6

loc_1AF62:
		tst.w	d7
		dbmi	d3,loc_1AF2A
SubSpritReturn:
		rts
		;bra.w	Render_Sprites_NextObj
; End of function Render_Sprites


; =============== S U B R O U T I N E =======================================


sub_1AF6C:
	        lsr.b	#1,d6
		bcs.s	loc_1AF9E
		lsr.b	#1,d6
		bcs.w	loc_1B038

loc_1AF76:
		move.b	(a1)+,d2 ; get mappping first byte
		ext.w	d2
		add.w	d1,d2
		move.w	d2,(a6)+
		move.b	(a1)+,(a6)+
		addq.w	#1,a6
		move.w	(a1)+,d2
		add.w	d5,d2  ; add in v ram vest
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		add.w	d0,d2  ; x pos
		andi.w	#$1FF,d2 ; if this goes byond screen
		bne.s	loc_1AF94
		addq.w	#1,d2

loc_1AF94:
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1AF76
		rts
; ---------------------------------------------------------------------------

loc_1AF9E:
		lsr.b	#1,d6
		bcs.s	loc_1AFE8

loc_1AFA2:
		move.b	(a1)+,d2
		ext.w	d2
		add.w	d1,d2
		move.w	d2,(a6)+
		move.b	(a1)+,d6
		move.b	d6,(a6)+
		addq.w	#1,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		eori.w	#$800,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		neg.w	d2
		move.b	byte_1AFD8(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d0,d2
		andi.w	#$1FF,d2
		bne.s	loc_1AFCE
		addq.w	#1,d2

loc_1AFCE:
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1AFA2
		rts
; ---------------------------------------------------------------------------
byte_1AFD8:	dc.b 8
		dc.b 8
		dc.b 8
		dc.b 8
		dc.b $10
		dc.b $10
		dc.b $10
		dc.b $10
		dc.b $18
		dc.b $18
		dc.b $18
		dc.b $18
		dc.b $20
		dc.b $20
		dc.b $20
		dc.b $20
; ---------------------------------------------------------------------------

loc_1AFE8:
		move.b	(a1)+,d2
		ext.w	d2
		neg.w	d2
		move.b	(a1),d6
		move.b	byte_1B028(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d1,d2
		move.w	d2,(a6)+
		move.b	(a1)+,d6
		move.b	d6,(a6)+
		addq.w	#1,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		eori.w	#$1800,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		neg.w	d2
		move.b	byte_1AFD8(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d0,d2
		andi.w	#$1FF,d2
		bne.s	loc_1B01E
		addq.w	#1,d2

loc_1B01E:
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1AFE8
		rts
; ---------------------------------------------------------------------------
byte_1B028:	dc.b 8
		dc.b $10
		dc.b $18
		dc.b $20
		dc.b 8
		dc.b $10
		dc.b $18
		dc.b $20
		dc.b 8
		dc.b $10
		dc.b $18
		dc.b $20
		dc.b 8
		dc.b $10
		dc.b $18
		dc.b $20
; ---------------------------------------------------------------------------

loc_1B038:
		move.b	(a1)+,d2
		ext.w	d2
		neg.w	d2
		move.b	(a1)+,d6
		move.b	d6,2(a6)
		move.b	byte_1B028(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d1,d2
		move.w	d2,(a6)+
		addq.w	#2,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		eori.w	#$1000,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		add.w	d0,d2
		andi.w	#$1FF,d2
		bne.s	loc_1B066
		addq.w	#1,d2

loc_1B066:
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1B038
		rts
; End of function sub_1AF6C


; =============== S U B R O U T I N E =======================================


sub_1B070:
		lsr.b	#1,d6
		bcs.s	loc_1B0C2
		lsr.b	#1,d6
		bcs.w	loc_1B19C

loc_1B07A:
		move.b	(a1)+,d2
		ext.w	d2
		add.w	d1,d2
		cmpi.w	#$60,d2
		bls.s	loc_1B0BA
		cmpi.w	#$160,d2
		bhs.s	loc_1B0BA
		move.w	d2,(a6)+
		move.b	(a1)+,(a6)+
		addq.w	#1,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		add.w	d0,d2
		cmpi.w	#$60,d2
		bls.s	loc_1B0B2
		cmpi.w	#$1C0,d2
		bhs.s	loc_1B0B2
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1B07A
		rts
; ---------------------------------------------------------------------------

loc_1B0B2:
		subq.w	#6,a6
		dbf	d4,loc_1B07A
		rts
; ---------------------------------------------------------------------------

loc_1B0BA:
		addq.w	#5,a1
		dbf	d4,loc_1B07A
		rts
; ---------------------------------------------------------------------------

loc_1B0C2:
		lsr.b	#1,d6
		bcs.s	loc_1B12C

loc_1B0C6:
		move.b	(a1)+,d2
		ext.w	d2
		add.w	d1,d2
		cmpi.w	#$60,d2
		bls.s	loc_1B114
		cmpi.w	#$160,d2
		bhs.s	loc_1B114
		move.w	d2,(a6)+
		move.b	(a1)+,d6
		move.b	d6,(a6)+
		addq.w	#1,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		eori.w	#$800,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		neg.w	d2
		move.b	byte_1B11C(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d0,d2
		cmpi.w	#$60,d2
		bls.s	loc_1B10C
		cmpi.w	#$1C0,d2
		bhs.s	loc_1B10C
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1B0C6
		rts
; ---------------------------------------------------------------------------

loc_1B10C:
		subq.w	#6,a6
		dbf	d4,loc_1B0C6
		rts
; ---------------------------------------------------------------------------

loc_1B114:
		addq.w	#5,a1
		dbf	d4,loc_1B0C6
		rts
; ---------------------------------------------------------------------------
byte_1B11C:	dc.b 8
		dc.b 8
		dc.b 8
		dc.b 8
		dc.b $10
		dc.b $10
		dc.b $10
		dc.b $10
		dc.b $18
		dc.b $18
		dc.b $18
		dc.b $18
		dc.b $20
		dc.b $20
		dc.b $20
		dc.b $20
; ---------------------------------------------------------------------------

loc_1B12C:
		move.b	(a1)+,d2
		ext.w	d2
		neg.w	d2
		move.b	(a1),d6
		move.b	byte_1B18C(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d1,d2
		cmpi.w	#$60,d2
		bls.s	loc_1B184
		cmpi.w	#$160,d2
		bhs.s	loc_1B184
		move.w	d2,(a6)+
		move.b	(a1)+,d6
		move.b	d6,(a6)+
		addq.w	#1,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		eori.w	#$1800,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		neg.w	d2
		move.b	byte_1B11C(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d0,d2
		cmpi.w	#$60,d2
		bls.s	loc_1B17C
		cmpi.w	#$1C0,d2
		bhs.s	loc_1B17C
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1B12C
		rts
; ---------------------------------------------------------------------------

loc_1B17C:
		subq.w	#6,a6
		dbf	d4,loc_1B12C
		rts
; ---------------------------------------------------------------------------

loc_1B184:
		addq.w	#5,a1
		dbf	d4,loc_1B12C
		rts
; ---------------------------------------------------------------------------
byte_1B18C:	dc.b 8
		dc.b $10
		dc.b $18
		dc.b $20
		dc.b 8
		dc.b $10
		dc.b $18
		dc.b $20
		dc.b 8
		dc.b $10
		dc.b $18
		dc.b $20
		dc.b 8
		dc.b $10
		dc.b $18
		dc.b $20
; ---------------------------------------------------------------------------

loc_1B19C:
		move.b	(a1)+,d2
		ext.w	d2
		neg.w	d2
		move.b	(a1)+,d6
		move.b	d6,2(a6)
		move.b	byte_1B18C(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d1,d2
		cmpi.w	#$60,d2
		bls.s	loc_1B1EC
		cmpi.w	#$160,d2
		bhs.s	loc_1B1EC
		move.w	d2,(a6)+
		addq.w	#2,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		eori.w	#$1000,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		add.w	d0,d2
		cmpi.w	#$60,d2
		bls.s	loc_1B1E4
		cmpi.w	#$1C0,d2
		bhs.s	loc_1B1E4
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1B19C
		rts
; ---------------------------------------------------------------------------

loc_1B1E4:
		subq.w	#6,a6
		dbf	d4,loc_1B19C
		rts
; ---------------------------------------------------------------------------

loc_1B1EC:
		addq.w	#4,a1
		dbf	d4,loc_1B19C
		rts
; End of function sub_1B070

; ---------------------------------------------------------------------------


Render_Sprites_CompetitionMode:

nullsub_2:
		rts
; End of function sub_DB3C					