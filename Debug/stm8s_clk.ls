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
 195                     	xdef	_CLK_HSIPrescalerConfig
 214                     	end
