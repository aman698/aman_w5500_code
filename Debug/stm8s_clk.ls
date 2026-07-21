   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.13.3 - 22 May 2025
   3                     ; Generator (Limited) V4.6.6 - 07 Jan 2026
 157                     ; 3 void CLK_HSIPrescalerConfig(CLK_Prescaler_TypeDef HSIPrescaler)
 157                     ; 4 {
 159                     	switch	.text
 160  0000               _CLK_HSIPrescalerConfig:
 162  0000 88            	push	a
 163       00000000      OFST:	set	0
 166                     ; 6   assert_param(IS_CLK_HSIPRESCALER_OK(HSIPrescaler));
 168                     ; 9   CLK->CKDIVR &= (uint8_t)(~CLK_CKDIVR_HSIDIV);
 170  0001 c650c6        	ld	a,20678
 171  0004 a4e7          	and	a,#231
 172  0006 c750c6        	ld	20678,a
 173                     ; 12   CLK->CKDIVR |= (uint8_t)HSIPrescaler;
 175  0009 c650c6        	ld	a,20678
 176  000c 1a01          	or	a,(OFST+1,sp)
 177  000e c750c6        	ld	20678,a
 178                     ; 13 }
 181  0011 84            	pop	a
 182  0012 81            	ret
 216                     ; 18 uint32_t CLK_GetClockFreq(void)
 216                     ; 19 {
 217                     	switch	.text
 218  0013               _CLK_GetClockFreq:
 220  0013 88            	push	a
 221       00000001      OFST:	set	1
 224                     ; 20   uint8_t hsidiv = (uint8_t)((CLK->CKDIVR & CLK_CKDIVR_HSIDIV) >> 3);
 226  0014 c650c6        	ld	a,20678
 227  0017 44            	srl	a
 228  0018 44            	srl	a
 229  0019 44            	srl	a
 230  001a a403          	and	a,#3
 231  001c 6b01          	ld	(OFST+0,sp),a
 233                     ; 22   return (uint32_t)(HSI_VALUE >> hsidiv);
 235  001e ae2400        	ldw	x,#9216
 236  0021 bf02          	ldw	c_lreg+2,x
 237  0023 ae00f4        	ldw	x,#244
 238  0026 bf00          	ldw	c_lreg,x
 239  0028 7b01          	ld	a,(OFST+0,sp)
 240  002a cd0000        	call	c_lursh
 244  002d 84            	pop	a
 245  002e 81            	ret
 258                     	xdef	_CLK_GetClockFreq
 259                     	xdef	_CLK_HSIPrescalerConfig
 260                     	xref.b	c_lreg
 279                     	xref	c_lursh
 280                     	end
