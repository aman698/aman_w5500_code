   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.13.3 - 22 May 2025
   3                     ; Generator (Limited) V4.6.6 - 07 Jan 2026
 311                     ; 6 void GPIO_Init(GPIO_TypeDef* GPIOx, GPIO_Pin_TypeDef GPIO_Pin, GPIO_Mode_TypeDef GPIO_Mode)
 311                     ; 7 {
 313                     	switch	.text
 314  0000               _GPIO_Init:
 316  0000 89            	pushw	x
 317       00000000      OFST:	set	0
 320                     ; 12   assert_param(IS_GPIO_MODE_OK(GPIO_Mode));
 322                     ; 13   assert_param(IS_GPIO_PIN_OK(GPIO_Pin));
 324                     ; 16   GPIOx->CR2 &= (uint8_t)(~(GPIO_Pin));
 326  0001 7b05          	ld	a,(OFST+5,sp)
 327  0003 43            	cpl	a
 328  0004 e404          	and	a,(4,x)
 329  0006 e704          	ld	(4,x),a
 330                     ; 22   if ((((uint8_t)(GPIO_Mode)) & (uint8_t)0x80) != (uint8_t)0x00) /* Output mode */
 332  0008 7b06          	ld	a,(OFST+6,sp)
 333  000a a580          	bcp	a,#128
 334  000c 271d          	jreq	L751
 335                     ; 24     if ((((uint8_t)(GPIO_Mode)) & (uint8_t)0x10) != (uint8_t)0x00) /* High level */
 337  000e 7b06          	ld	a,(OFST+6,sp)
 338  0010 a510          	bcp	a,#16
 339  0012 2706          	jreq	L161
 340                     ; 26       GPIOx->ODR |= (uint8_t)GPIO_Pin;
 342  0014 f6            	ld	a,(x)
 343  0015 1a05          	or	a,(OFST+5,sp)
 344  0017 f7            	ld	(x),a
 346  0018 2007          	jra	L361
 347  001a               L161:
 348                     ; 30       GPIOx->ODR &= (uint8_t)(~(GPIO_Pin));
 350  001a 1e01          	ldw	x,(OFST+1,sp)
 351  001c 7b05          	ld	a,(OFST+5,sp)
 352  001e 43            	cpl	a
 353  001f f4            	and	a,(x)
 354  0020 f7            	ld	(x),a
 355  0021               L361:
 356                     ; 33     GPIOx->DDR |= (uint8_t)GPIO_Pin;
 358  0021 1e01          	ldw	x,(OFST+1,sp)
 359  0023 e602          	ld	a,(2,x)
 360  0025 1a05          	or	a,(OFST+5,sp)
 361  0027 e702          	ld	(2,x),a
 363  0029 2009          	jra	L561
 364  002b               L751:
 365                     ; 38     GPIOx->DDR &= (uint8_t)(~(GPIO_Pin));
 367  002b 1e01          	ldw	x,(OFST+1,sp)
 368  002d 7b05          	ld	a,(OFST+5,sp)
 369  002f 43            	cpl	a
 370  0030 e402          	and	a,(2,x)
 371  0032 e702          	ld	(2,x),a
 372  0034               L561:
 373                     ; 45   if ((((uint8_t)(GPIO_Mode)) & (uint8_t)0x40) != (uint8_t)0x00) /* Pull-Up or Push-Pull */
 375  0034 7b06          	ld	a,(OFST+6,sp)
 376  0036 a540          	bcp	a,#64
 377  0038 270a          	jreq	L761
 378                     ; 47     GPIOx->CR1 |= (uint8_t)GPIO_Pin;
 380  003a 1e01          	ldw	x,(OFST+1,sp)
 381  003c e603          	ld	a,(3,x)
 382  003e 1a05          	or	a,(OFST+5,sp)
 383  0040 e703          	ld	(3,x),a
 385  0042 2009          	jra	L171
 386  0044               L761:
 387                     ; 51     GPIOx->CR1 &= (uint8_t)(~(GPIO_Pin));
 389  0044 1e01          	ldw	x,(OFST+1,sp)
 390  0046 7b05          	ld	a,(OFST+5,sp)
 391  0048 43            	cpl	a
 392  0049 e403          	and	a,(3,x)
 393  004b e703          	ld	(3,x),a
 394  004d               L171:
 395                     ; 58   if ((((uint8_t)(GPIO_Mode)) & (uint8_t)0x20) != (uint8_t)0x00) /* Interrupt or Slow slope */
 397  004d 7b06          	ld	a,(OFST+6,sp)
 398  004f a520          	bcp	a,#32
 399  0051 270a          	jreq	L371
 400                     ; 60     GPIOx->CR2 |= (uint8_t)GPIO_Pin;
 402  0053 1e01          	ldw	x,(OFST+1,sp)
 403  0055 e604          	ld	a,(4,x)
 404  0057 1a05          	or	a,(OFST+5,sp)
 405  0059 e704          	ld	(4,x),a
 407  005b 2009          	jra	L571
 408  005d               L371:
 409                     ; 64     GPIOx->CR2 &= (uint8_t)(~(GPIO_Pin));
 411  005d 1e01          	ldw	x,(OFST+1,sp)
 412  005f 7b05          	ld	a,(OFST+5,sp)
 413  0061 43            	cpl	a
 414  0062 e404          	and	a,(4,x)
 415  0064 e704          	ld	(4,x),a
 416  0066               L571:
 417                     ; 66 }
 420  0066 85            	popw	x
 421  0067 81            	ret
 468                     ; 68 void GPIO_WriteHigh(GPIO_TypeDef* GPIOx, GPIO_Pin_TypeDef PortPins)
 468                     ; 69 {
 469                     	switch	.text
 470  0068               _GPIO_WriteHigh:
 472  0068 89            	pushw	x
 473       00000000      OFST:	set	0
 476                     ; 70   GPIOx->ODR |= (uint8_t)PortPins;
 478  0069 f6            	ld	a,(x)
 479  006a 1a05          	or	a,(OFST+5,sp)
 480  006c f7            	ld	(x),a
 481                     ; 71 }
 484  006d 85            	popw	x
 485  006e 81            	ret
 532                     ; 73 void GPIO_WriteLow(GPIO_TypeDef* GPIOx, GPIO_Pin_TypeDef PortPins)
 532                     ; 74 {
 533                     	switch	.text
 534  006f               _GPIO_WriteLow:
 536  006f 89            	pushw	x
 537       00000000      OFST:	set	0
 540                     ; 75   GPIOx->ODR &= (uint8_t)(~PortPins);
 542  0070 7b05          	ld	a,(OFST+5,sp)
 543  0072 43            	cpl	a
 544  0073 f4            	and	a,(x)
 545  0074 f7            	ld	(x),a
 546                     ; 76 }
 549  0075 85            	popw	x
 550  0076 81            	ret
 618                     ; 78 BitStatus GPIO_ReadInputPin(GPIO_TypeDef* GPIOx, GPIO_Pin_TypeDef GPIO_Pin)
 618                     ; 79 {
 619                     	switch	.text
 620  0077               _GPIO_ReadInputPin:
 622  0077 89            	pushw	x
 623       00000000      OFST:	set	0
 626                     ; 80   return ((BitStatus)(GPIOx->IDR & (uint8_t)GPIO_Pin));
 628  0078 e601          	ld	a,(1,x)
 629  007a 1405          	and	a,(OFST+5,sp)
 632  007c 85            	popw	x
 633  007d 81            	ret
 646                     	xdef	_GPIO_ReadInputPin
 647                     	xdef	_GPIO_WriteLow
 648                     	xdef	_GPIO_WriteHigh
 649                     	xdef	_GPIO_Init
 668                     	end
