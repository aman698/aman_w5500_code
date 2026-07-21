   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.13.3 - 22 May 2025
   3                     ; Generator (Limited) V4.6.6 - 07 Jan 2026
  14                     	bsct
  15  0000               _uart_rx_head:
  16  0000 00            	dc.b	0
  17  0001               _uart_rx_tail:
  18  0001 00            	dc.b	0
  19  0002               _relay_state:
  20  0002 30            	dc.b	48
  21  0003 30            	dc.b	48
  22  0004 30            	dc.b	48
  23  0005 30            	dc.b	48
  24  0006 30            	dc.b	48
  25  0007 30            	dc.b	48
  77                     ; 21 void build_status_frame(uint8_t *buf, uint8_t *instate)
  77                     ; 22 {
  79                     	switch	.text
  80  0000               _build_status_frame:
  82  0000 89            	pushw	x
  83       00000000      OFST:	set	0
  86                     ; 23     buf[0]='I';  buf[1]='N';  buf[2]=':';
  88  0001 a649          	ld	a,#73
  89  0003 f7            	ld	(x),a
  92  0004 a64e          	ld	a,#78
  93  0006 e701          	ld	(1,x),a
  96  0008 a63a          	ld	a,#58
  97  000a e702          	ld	(2,x),a
  98                     ; 24     buf[3]=instate[0]; buf[4]=instate[1]; buf[5]=instate[2]; buf[6]=instate[3];
 100  000c 1e05          	ldw	x,(OFST+5,sp)
 101  000e f6            	ld	a,(x)
 102  000f 1e01          	ldw	x,(OFST+1,sp)
 103  0011 e703          	ld	(3,x),a
 106  0013 1e05          	ldw	x,(OFST+5,sp)
 107  0015 e601          	ld	a,(1,x)
 108  0017 1e01          	ldw	x,(OFST+1,sp)
 109  0019 e704          	ld	(4,x),a
 112  001b 1e05          	ldw	x,(OFST+5,sp)
 113  001d e602          	ld	a,(2,x)
 114  001f 1e01          	ldw	x,(OFST+1,sp)
 115  0021 e705          	ld	(5,x),a
 118  0023 1e05          	ldw	x,(OFST+5,sp)
 119  0025 e603          	ld	a,(3,x)
 120  0027 1e01          	ldw	x,(OFST+1,sp)
 121  0029 e706          	ld	(6,x),a
 122                     ; 25     buf[7]=' ';
 124  002b 1e01          	ldw	x,(OFST+1,sp)
 125  002d a620          	ld	a,#32
 126  002f e707          	ld	(7,x),a
 127                     ; 26     buf[8]='O';  buf[9]='U'; buf[10]='T'; buf[11]=':';
 129  0031 1e01          	ldw	x,(OFST+1,sp)
 130  0033 a64f          	ld	a,#79
 131  0035 e708          	ld	(8,x),a
 134  0037 1e01          	ldw	x,(OFST+1,sp)
 135  0039 a655          	ld	a,#85
 136  003b e709          	ld	(9,x),a
 139  003d 1e01          	ldw	x,(OFST+1,sp)
 140  003f a654          	ld	a,#84
 141  0041 e70a          	ld	(10,x),a
 144  0043 1e01          	ldw	x,(OFST+1,sp)
 145  0045 a63a          	ld	a,#58
 146  0047 e70b          	ld	(11,x),a
 147                     ; 27     buf[12]=relay_state[0];
 149  0049 1e01          	ldw	x,(OFST+1,sp)
 150  004b b602          	ld	a,_relay_state
 151  004d e70c          	ld	(12,x),a
 152                     ; 28     buf[13]=relay_state[1];
 154  004f 1e01          	ldw	x,(OFST+1,sp)
 155  0051 b603          	ld	a,_relay_state+1
 156  0053 e70d          	ld	(13,x),a
 157                     ; 29     buf[14]=relay_state[2];
 159  0055 1e01          	ldw	x,(OFST+1,sp)
 160  0057 b604          	ld	a,_relay_state+2
 161  0059 e70e          	ld	(14,x),a
 162                     ; 30     buf[15]=relay_state[3];
 164  005b 1e01          	ldw	x,(OFST+1,sp)
 165  005d b605          	ld	a,_relay_state+3
 166  005f e70f          	ld	(15,x),a
 167                     ; 31     buf[16]=relay_state[4];
 169  0061 1e01          	ldw	x,(OFST+1,sp)
 170  0063 b606          	ld	a,_relay_state+4
 171  0065 e710          	ld	(16,x),a
 172                     ; 32     buf[17]=relay_state[5];
 174  0067 1e01          	ldw	x,(OFST+1,sp)
 175  0069 b607          	ld	a,_relay_state+5
 176  006b e711          	ld	(17,x),a
 177                     ; 33     buf[18]='\r';
 179  006d 1e01          	ldw	x,(OFST+1,sp)
 180  006f a60d          	ld	a,#13
 181  0071 e712          	ld	(18,x),a
 182                     ; 34     buf[19]='\n';
 184  0073 1e01          	ldw	x,(OFST+1,sp)
 185  0075 a60a          	ld	a,#10
 186  0077 e713          	ld	(19,x),a
 187                     ; 35 }
 190  0079 85            	popw	x
 191  007a 81            	ret
 243                     ; 37 void delay_ms(uint16_t ms)
 243                     ; 38 {
 244                     	switch	.text
 245  007b               _delay_ms:
 247  007b 89            	pushw	x
 248  007c 5204          	subw	sp,#4
 249       00000004      OFST:	set	4
 252                     ; 41     for(i=0;i<ms;i++)
 254  007e 5f            	clrw	x
 255  007f 1f01          	ldw	(OFST-3,sp),x
 258  0081 2018          	jra	L56
 259  0083               L16:
 260                     ; 43         for(j=0;j<500;j++);
 262  0083 5f            	clrw	x
 263  0084 1f03          	ldw	(OFST-1,sp),x
 265  0086               L17:
 269  0086 1e03          	ldw	x,(OFST-1,sp)
 270  0088 1c0001        	addw	x,#1
 271  008b 1f03          	ldw	(OFST-1,sp),x
 275  008d 1e03          	ldw	x,(OFST-1,sp)
 276  008f a301f4        	cpw	x,#500
 277  0092 25f2          	jrult	L17
 278                     ; 41     for(i=0;i<ms;i++)
 280  0094 1e01          	ldw	x,(OFST-3,sp)
 281  0096 1c0001        	addw	x,#1
 282  0099 1f01          	ldw	(OFST-3,sp),x
 284  009b               L56:
 287  009b 1e01          	ldw	x,(OFST-3,sp)
 288  009d 1305          	cpw	x,(OFST+1,sp)
 289  009f 25e2          	jrult	L16
 290                     ; 45 }
 293  00a1 5b06          	addw	sp,#6
 294  00a3 81            	ret
 321                     ; 48 void UART1_Config(void)
 321                     ; 49 {
 322                     	switch	.text
 323  00a4               _UART1_Config:
 327                     ; 50     GPIO_Init(UART1_TX_PORT, UART1_TX_PIN, GPIO_MODE_OUT_PP_HIGH_FAST);
 329  00a4 4bf0          	push	#240
 330  00a6 4b20          	push	#32
 331  00a8 ae500f        	ldw	x,#20495
 332  00ab cd0000        	call	_GPIO_Init
 334  00ae 85            	popw	x
 335                     ; 51     GPIO_Init(UART1_RX_PORT, UART1_RX_PIN, GPIO_MODE_IN_FL_NO_IT);
 337  00af 4b00          	push	#0
 338  00b1 4b40          	push	#64
 339  00b3 ae500f        	ldw	x,#20495
 340  00b6 cd0000        	call	_GPIO_Init
 342  00b9 85            	popw	x
 343                     ; 53     UART1_Init((uint32_t)UART_BAUDRATE, UART1_WORDLENGTH_8D, UART1_STOPBITS_1,
 343                     ; 54                UART1_PARITY_NO, UART1_SYNCMODE_CLOCK_DISABLE, UART1_MODE_TXRX_ENABLE);
 345  00ba 4b0c          	push	#12
 346  00bc 4b80          	push	#128
 347  00be 4b00          	push	#0
 348  00c0 4b00          	push	#0
 349  00c2 4b00          	push	#0
 350  00c4 aec200        	ldw	x,#49664
 351  00c7 89            	pushw	x
 352  00c8 ae0001        	ldw	x,#1
 353  00cb 89            	pushw	x
 354  00cc cd0000        	call	_UART1_Init
 356  00cf 5b09          	addw	sp,#9
 357                     ; 56     UART1_Cmd(ENABLE);
 359  00d1 a601          	ld	a,#1
 360  00d3 cd0000        	call	_UART1_Cmd
 362                     ; 58     UART1_ITConfig(UART1_IT_RXNE_OR, ENABLE);
 364  00d6 4b01          	push	#1
 365  00d8 ae0205        	ldw	x,#517
 366  00db cd0000        	call	_UART1_ITConfig
 368  00de 84            	pop	a
 369                     ; 59 }
 372  00df 81            	ret
 408                     ; 61 void uart_send_byte(uint8_t b)
 408                     ; 62 {
 409                     	switch	.text
 410  00e0               _uart_send_byte:
 412  00e0 88            	push	a
 413       00000000      OFST:	set	0
 416  00e1               L721:
 417                     ; 63     while(UART1_GetFlagStatus(UART1_FLAG_TXE) == RESET);
 419  00e1 ae0080        	ldw	x,#128
 420  00e4 cd0000        	call	_UART1_GetFlagStatus
 422  00e7 4d            	tnz	a
 423  00e8 27f7          	jreq	L721
 424                     ; 64     UART1_SendData8(b);
 426  00ea 7b01          	ld	a,(OFST+1,sp)
 427  00ec cd0000        	call	_UART1_SendData8
 429                     ; 65 }
 432  00ef 84            	pop	a
 433  00f0 81            	ret
 487                     ; 67 void uart_send_buf(uint8_t *buf, uint8_t len)
 487                     ; 68 {
 488                     	switch	.text
 489  00f1               _uart_send_buf:
 491  00f1 89            	pushw	x
 492  00f2 88            	push	a
 493       00000001      OFST:	set	1
 496                     ; 70     for(i=0; i<len; i++) uart_send_byte(buf[i]);
 498  00f3 0f01          	clr	(OFST+0,sp)
 501  00f5 200c          	jra	L561
 502  00f7               L161:
 505  00f7 7b01          	ld	a,(OFST+0,sp)
 506  00f9 5f            	clrw	x
 507  00fa 97            	ld	xl,a
 508  00fb 72fb02        	addw	x,(OFST+1,sp)
 509  00fe f6            	ld	a,(x)
 510  00ff addf          	call	_uart_send_byte
 514  0101 0c01          	inc	(OFST+0,sp)
 516  0103               L561:
 519  0103 7b01          	ld	a,(OFST+0,sp)
 520  0105 1106          	cp	a,(OFST+5,sp)
 521  0107 25ee          	jrult	L161
 522                     ; 71 }
 525  0109 5b03          	addw	sp,#3
 526  010b 81            	ret
 551                     ; 74 uint8_t uart_rx_count(void)
 551                     ; 75 {
 552                     	switch	.text
 553  010c               _uart_rx_count:
 557                     ; 76     return (uint8_t)((uart_rx_head + UART_RXBUF_SIZE - uart_rx_tail) % UART_RXBUF_SIZE);
 559  010c a600          	ld	a,#0
 560  010e 97            	ld	xl,a
 561  010f a620          	ld	a,#32
 562  0111 bb00          	add	a,_uart_rx_head
 563  0113 2401          	jrnc	L02
 564  0115 5c            	incw	x
 565  0116               L02:
 566  0116 b001          	sub	a,_uart_rx_tail
 567  0118 2401          	jrnc	L22
 568  011a 5a            	decw	x
 569  011b               L22:
 570  011b 02            	rlwa	x,a
 571  011c a620          	ld	a,#32
 572  011e cd0000        	call	c_smodx
 574  0121 9f            	ld	a,xl
 577  0122 81            	ret
 613                     ; 79 uint8_t uart_rx_pop(void)
 613                     ; 80 {
 614                     	switch	.text
 615  0123               _uart_rx_pop:
 617  0123 88            	push	a
 618       00000001      OFST:	set	1
 621                     ; 81     uint8_t c = uart_rxbuf[uart_rx_tail];
 623  0124 b601          	ld	a,_uart_rx_tail
 624  0126 5f            	clrw	x
 625  0127 97            	ld	xl,a
 626  0128 e600          	ld	a,(_uart_rxbuf,x)
 627  012a 6b01          	ld	(OFST+0,sp),a
 629                     ; 82     uart_rx_tail = (uint8_t)((uart_rx_tail + 1) % UART_RXBUF_SIZE);
 631  012c b601          	ld	a,_uart_rx_tail
 632  012e 5f            	clrw	x
 633  012f 97            	ld	xl,a
 634  0130 5c            	incw	x
 635  0131 a620          	ld	a,#32
 636  0133 cd0000        	call	c_smodx
 638  0136 9f            	ld	a,xl
 639  0137 b701          	ld	_uart_rx_tail,a
 640                     ; 83     return c;
 642  0139 7b01          	ld	a,(OFST+0,sp)
 645  013b 5b01          	addw	sp,#1
 646  013d 81            	ret
 669                     ; 87 void IWDG_Config(void)
 669                     ; 88 {
 670                     	switch	.text
 671  013e               _IWDG_Config:
 675                     ; 89     IWDG->KR  = 0xCC; /* start the independent watchdog */
 677  013e 35cc50e0      	mov	20704,#204
 678                     ; 90     IWDG->KR  = 0x55; /* unlock PR/RLR */
 680  0142 355550e0      	mov	20704,#85
 681                     ; 91     IWDG->PR  = 0x06; /* /256 prescaler */
 683  0146 350650e1      	mov	20705,#6
 684                     ; 92     IWDG->RLR = 0xFF; /* ~2s timeout: last-resort recovery if the loop ever truly wedges */
 686  014a 35ff50e2      	mov	20706,#255
 687                     ; 93 }
 690  014e 81            	ret
 714                     ; 94 void GPIO_Config(void)
 714                     ; 95 {
 715                     	switch	.text
 716  014f               _GPIO_Config:
 720                     ; 97     GPIO_Init(GPIOB, GPIO_PIN_3, GPIO_MODE_OUT_PP_LOW_FAST); // R1
 722  014f 4be0          	push	#224
 723  0151 4b08          	push	#8
 724  0153 ae5005        	ldw	x,#20485
 725  0156 cd0000        	call	_GPIO_Init
 727  0159 85            	popw	x
 728                     ; 98     GPIO_Init(GPIOB, GPIO_PIN_2, GPIO_MODE_OUT_PP_LOW_FAST); // R2
 730  015a 4be0          	push	#224
 731  015c 4b04          	push	#4
 732  015e ae5005        	ldw	x,#20485
 733  0161 cd0000        	call	_GPIO_Init
 735  0164 85            	popw	x
 736                     ; 99     GPIO_Init(GPIOB, GPIO_PIN_1, GPIO_MODE_OUT_PP_LOW_FAST); // R3
 738  0165 4be0          	push	#224
 739  0167 4b02          	push	#2
 740  0169 ae5005        	ldw	x,#20485
 741  016c cd0000        	call	_GPIO_Init
 743  016f 85            	popw	x
 744                     ; 100     GPIO_Init(GPIOB, GPIO_PIN_0, GPIO_MODE_OUT_PP_LOW_FAST); // R4
 746  0170 4be0          	push	#224
 747  0172 4b01          	push	#1
 748  0174 ae5005        	ldw	x,#20485
 749  0177 cd0000        	call	_GPIO_Init
 751  017a 85            	popw	x
 752                     ; 101     GPIO_Init(GPIOC, GPIO_PIN_3, GPIO_MODE_OUT_PP_LOW_FAST); // R5
 754  017b 4be0          	push	#224
 755  017d 4b08          	push	#8
 756  017f ae500a        	ldw	x,#20490
 757  0182 cd0000        	call	_GPIO_Init
 759  0185 85            	popw	x
 760                     ; 102     GPIO_Init(GPIOC, GPIO_PIN_4, GPIO_MODE_OUT_PP_LOW_FAST); // R6
 762  0186 4be0          	push	#224
 763  0188 4b10          	push	#16
 764  018a ae500a        	ldw	x,#20490
 765  018d cd0000        	call	_GPIO_Init
 767  0190 85            	popw	x
 768                     ; 105     GPIO_Init(GPIOD, GPIO_PIN_2, GPIO_MODE_IN_PU_NO_IT); // DI1
 770  0191 4b40          	push	#64
 771  0193 4b04          	push	#4
 772  0195 ae500f        	ldw	x,#20495
 773  0198 cd0000        	call	_GPIO_Init
 775  019b 85            	popw	x
 776                     ; 106     GPIO_Init(GPIOD, GPIO_PIN_3, GPIO_MODE_IN_PU_NO_IT); // DI2
 778  019c 4b40          	push	#64
 779  019e 4b08          	push	#8
 780  01a0 ae500f        	ldw	x,#20495
 781  01a3 cd0000        	call	_GPIO_Init
 783  01a6 85            	popw	x
 784                     ; 107     GPIO_Init(GPIOD, GPIO_PIN_4, GPIO_MODE_IN_PU_NO_IT); // DI3
 786  01a7 4b40          	push	#64
 787  01a9 4b10          	push	#16
 788  01ab ae500f        	ldw	x,#20495
 789  01ae cd0000        	call	_GPIO_Init
 791  01b1 85            	popw	x
 792                     ; 108     GPIO_Init(GPIOD, GPIO_PIN_7, GPIO_MODE_IN_PU_NO_IT); // DI4
 794  01b2 4b40          	push	#64
 795  01b4 4b80          	push	#128
 796  01b6 ae500f        	ldw	x,#20495
 797  01b9 cd0000        	call	_GPIO_Init
 799  01bc 85            	popw	x
 800                     ; 109 }
 803  01bd 81            	ret
 830                     ; 113 void boot_relay_indicator(void)
 830                     ; 114 {
 831                     	switch	.text
 832  01be               _boot_relay_indicator:
 836                     ; 115     GPIO_WriteHigh(GPIOB, GPIO_PIN_3);
 838  01be 4b08          	push	#8
 839  01c0 ae5005        	ldw	x,#20485
 840  01c3 cd0000        	call	_GPIO_WriteHigh
 842  01c6 84            	pop	a
 843                     ; 116     GPIO_WriteHigh(GPIOB, GPIO_PIN_2);
 845  01c7 4b04          	push	#4
 846  01c9 ae5005        	ldw	x,#20485
 847  01cc cd0000        	call	_GPIO_WriteHigh
 849  01cf 84            	pop	a
 850                     ; 117     GPIO_WriteHigh(GPIOB, GPIO_PIN_1);
 852  01d0 4b02          	push	#2
 853  01d2 ae5005        	ldw	x,#20485
 854  01d5 cd0000        	call	_GPIO_WriteHigh
 856  01d8 84            	pop	a
 857                     ; 118     GPIO_WriteHigh(GPIOB, GPIO_PIN_0);
 859  01d9 4b01          	push	#1
 860  01db ae5005        	ldw	x,#20485
 861  01de cd0000        	call	_GPIO_WriteHigh
 863  01e1 84            	pop	a
 864                     ; 119     GPIO_WriteHigh(GPIOC, GPIO_PIN_3);
 866  01e2 4b08          	push	#8
 867  01e4 ae500a        	ldw	x,#20490
 868  01e7 cd0000        	call	_GPIO_WriteHigh
 870  01ea 84            	pop	a
 871                     ; 120     GPIO_WriteHigh(GPIOC, GPIO_PIN_4);
 873  01eb 4b10          	push	#16
 874  01ed ae500a        	ldw	x,#20490
 875  01f0 cd0000        	call	_GPIO_WriteHigh
 877  01f3 84            	pop	a
 878                     ; 122     delay_ms(3000);
 880  01f4 ae0bb8        	ldw	x,#3000
 881  01f7 cd007b        	call	_delay_ms
 883                     ; 124     GPIO_WriteLow(GPIOB, GPIO_PIN_3);
 885  01fa 4b08          	push	#8
 886  01fc ae5005        	ldw	x,#20485
 887  01ff cd0000        	call	_GPIO_WriteLow
 889  0202 84            	pop	a
 890                     ; 125     GPIO_WriteLow(GPIOB, GPIO_PIN_2);
 892  0203 4b04          	push	#4
 893  0205 ae5005        	ldw	x,#20485
 894  0208 cd0000        	call	_GPIO_WriteLow
 896  020b 84            	pop	a
 897                     ; 126     GPIO_WriteLow(GPIOB, GPIO_PIN_1);
 899  020c 4b02          	push	#2
 900  020e ae5005        	ldw	x,#20485
 901  0211 cd0000        	call	_GPIO_WriteLow
 903  0214 84            	pop	a
 904                     ; 127     GPIO_WriteLow(GPIOB, GPIO_PIN_0);
 906  0215 4b01          	push	#1
 907  0217 ae5005        	ldw	x,#20485
 908  021a cd0000        	call	_GPIO_WriteLow
 910  021d 84            	pop	a
 911                     ; 128     GPIO_WriteLow(GPIOC, GPIO_PIN_3);
 913  021e 4b08          	push	#8
 914  0220 ae500a        	ldw	x,#20490
 915  0223 cd0000        	call	_GPIO_WriteLow
 917  0226 84            	pop	a
 918                     ; 129     GPIO_WriteLow(GPIOC, GPIO_PIN_4);
 920  0227 4b10          	push	#16
 921  0229 ae500a        	ldw	x,#20490
 922  022c cd0000        	call	_GPIO_WriteLow
 924  022f 84            	pop	a
 925                     ; 130 }
 928  0230 81            	ret
 931                     .const:	section	.text
 932  0000               L742_curr_state:
 933  0000 30            	dc.b	48
 934  0001 30            	dc.b	48
 935  0002 30            	dc.b	48
 936  0003 30            	dc.b	48
 937  0004               L152_prev_state:
 938  0004 30            	dc.b	48
 939  0005 30            	dc.b	48
 940  0006 30            	dc.b	48
 941  0007 30            	dc.b	48
 942  0008               L352_raw_state:
 943  0008 30            	dc.b	48
 944  0009 30            	dc.b	48
 945  000a 30            	dc.b	48
 946  000b 30            	dc.b	48
 947  000c               L552_last_raw:
 948  000c 30            	dc.b	48
 949  000d 30            	dc.b	48
 950  000e 30            	dc.b	48
 951  000f 30            	dc.b	48
1094                     ; 132 void main(void)
1094                     ; 133 {
1095                     	switch	.text
1096  0231               _main:
1098  0231 5238          	subw	sp,#56
1099       00000038      OFST:	set	56
1102                     ; 137     uint8_t curr_state[4] = {'0','0','0','0'};
1104  0233 96            	ldw	x,sp
1105  0234 1c0020        	addw	x,#OFST-24
1106  0237 90ae0000      	ldw	y,#L742_curr_state
1107  023b a604          	ld	a,#4
1108  023d cd0000        	call	c_xymov
1110                     ; 138     uint8_t prev_state[4] = {'0','0','0','0'};
1112  0240 96            	ldw	x,sp
1113  0241 1c0017        	addw	x,#OFST-33
1114  0244 90ae0004      	ldw	y,#L152_prev_state
1115  0248 a604          	ld	a,#4
1116  024a cd0000        	call	c_xymov
1118                     ; 139     uint8_t raw_state[4]  = {'0','0','0','0'};
1120  024d 96            	ldw	x,sp
1121  024e 1c0024        	addw	x,#OFST-20
1122  0251 90ae0008      	ldw	y,#L352_raw_state
1123  0255 a604          	ld	a,#4
1124  0257 cd0000        	call	c_xymov
1126                     ; 140     uint8_t last_raw[4]   = {'0','0','0','0'};
1128  025a 96            	ldw	x,sp
1129  025b 1c001b        	addw	x,#OFST-29
1130  025e 90ae000c      	ldw	y,#L552_last_raw
1131  0262 a604          	ld	a,#4
1132  0264 cd0000        	call	c_xymov
1134                     ; 143     uint16_t send_timer = 0;
1136  0267 5f            	clrw	x
1137  0268 1f01          	ldw	(OFST-55,sp),x
1139                     ; 147     CLK_HSIPrescalerConfig(CLK_PRESCALER_HSIDIV1);
1141  026a 4f            	clr	a
1142  026b cd0000        	call	_CLK_HSIPrescalerConfig
1144                     ; 149     UART1_Config();
1146  026e cd00a4        	call	_UART1_Config
1148                     ; 150     GPIO_Config();
1150  0271 cd014f        	call	_GPIO_Config
1152                     ; 151     boot_relay_indicator();
1154  0274 cd01be        	call	_boot_relay_indicator
1156                     ; 152     IWDG_Config();
1158  0277 cd013e        	call	_IWDG_Config
1160                     ; 154     enableInterrupts();
1163  027a 9a            rim
1165  027b               L163:
1166                     ; 158         IWDG->KR = 0xAA;   /* refresh: proves the loop is still alive */
1168  027b 35aa50e0      	mov	20704,#170
1169                     ; 161         avail = uart_rx_count();
1171  027f cd010c        	call	_uart_rx_count
1173  0282 6b1f          	ld	(OFST-25,sp),a
1175                     ; 163         if(avail >= 4)
1177  0284 7b1f          	ld	a,(OFST-25,sp)
1178  0286 a104          	cp	a,#4
1179  0288 2403          	jruge	L011
1180  028a cc0455        	jp	L563
1181  028d               L011:
1182                     ; 165             if(avail > sizeof(rxbuf)) avail = sizeof(rxbuf);
1184  028d 7b1f          	ld	a,(OFST-25,sp)
1185  028f a111          	cp	a,#17
1186  0291 2504          	jrult	L763
1189  0293 a610          	ld	a,#16
1190  0295 6b1f          	ld	(OFST-25,sp),a
1192  0297               L763:
1193                     ; 167             for(i=0; i<avail; i++) rxbuf[i] = uart_rx_pop();
1195  0297 0f38          	clr	(OFST+0,sp)
1198  0299 2014          	jra	L573
1199  029b               L173:
1202  029b 96            	ldw	x,sp
1203  029c 1c0028        	addw	x,#OFST-16
1204  029f 9f            	ld	a,xl
1205  02a0 5e            	swapw	x
1206  02a1 1b38          	add	a,(OFST+0,sp)
1207  02a3 2401          	jrnc	L63
1208  02a5 5c            	incw	x
1209  02a6               L63:
1210  02a6 02            	rlwa	x,a
1211  02a7 89            	pushw	x
1212  02a8 cd0123        	call	_uart_rx_pop
1214  02ab 85            	popw	x
1215  02ac f7            	ld	(x),a
1218  02ad 0c38          	inc	(OFST+0,sp)
1220  02af               L573:
1223  02af 7b38          	ld	a,(OFST+0,sp)
1224  02b1 111f          	cp	a,(OFST-25,sp)
1225  02b3 25e6          	jrult	L173
1226                     ; 170                 uint8_t idx = 0;
1228  02b5 0f38          	clr	(OFST+0,sp)
1231  02b7 ac3e043e      	jpf	L304
1232  02bb               L104:
1233                     ; 173                     if(rxbuf[idx]=='R' && rxbuf[idx+2]==',')
1235  02bb 96            	ldw	x,sp
1236  02bc 1c0028        	addw	x,#OFST-16
1237  02bf 9f            	ld	a,xl
1238  02c0 5e            	swapw	x
1239  02c1 1b38          	add	a,(OFST+0,sp)
1240  02c3 2401          	jrnc	L04
1241  02c5 5c            	incw	x
1242  02c6               L04:
1243  02c6 02            	rlwa	x,a
1244  02c7 f6            	ld	a,(x)
1245  02c8 a152          	cp	a,#82
1246  02ca 2703          	jreq	L211
1247  02cc cc043c        	jp	L704
1248  02cf               L211:
1250  02cf 96            	ldw	x,sp
1251  02d0 1c002a        	addw	x,#OFST-14
1252  02d3 9f            	ld	a,xl
1253  02d4 5e            	swapw	x
1254  02d5 1b38          	add	a,(OFST+0,sp)
1255  02d7 2401          	jrnc	L24
1256  02d9 5c            	incw	x
1257  02da               L24:
1258  02da 02            	rlwa	x,a
1259  02db f6            	ld	a,(x)
1260  02dc a12c          	cp	a,#44
1261  02de 2703          	jreq	L411
1262  02e0 cc043c        	jp	L704
1263  02e3               L411:
1264                     ; 175                         switch(rxbuf[idx+1])
1266  02e3 96            	ldw	x,sp
1267  02e4 1c0029        	addw	x,#OFST-15
1268  02e7 9f            	ld	a,xl
1269  02e8 5e            	swapw	x
1270  02e9 1b38          	add	a,(OFST+0,sp)
1271  02eb 2401          	jrnc	L44
1272  02ed 5c            	incw	x
1273  02ee               L44:
1274  02ee 02            	rlwa	x,a
1275  02ef f6            	ld	a,(x)
1277                     ; 205                                 break;
1278  02f0 a031          	sub	a,#49
1279  02f2 271c          	jreq	L752
1280  02f4 4a            	dec	a
1281  02f5 274c          	jreq	L162
1282  02f7 4a            	dec	a
1283  02f8 277c          	jreq	L362
1284  02fa 4a            	dec	a
1285  02fb 2603          	jrne	L611
1286  02fd cc03a9        	jp	L562
1287  0300               L611:
1288  0300 4a            	dec	a
1289  0301 2603          	jrne	L021
1290  0303 cc03d8        	jp	L762
1291  0306               L021:
1292  0306 4a            	dec	a
1293  0307 2603          	jrne	L221
1294  0309 cc0407        	jp	L172
1295  030c               L221:
1296  030c ac340434      	jpf	L314
1297  0310               L752:
1298                     ; 177                             case '1':
1298                     ; 178                                 if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_3); relay_state[0]='1'; }
1300  0310 96            	ldw	x,sp
1301  0311 1c002b        	addw	x,#OFST-13
1302  0314 9f            	ld	a,xl
1303  0315 5e            	swapw	x
1304  0316 1b38          	add	a,(OFST+0,sp)
1305  0318 2401          	jrnc	L64
1306  031a 5c            	incw	x
1307  031b               L64:
1308  031b 02            	rlwa	x,a
1309  031c f6            	ld	a,(x)
1310  031d a131          	cp	a,#49
1311  031f 2611          	jrne	L514
1314  0321 4b08          	push	#8
1315  0323 ae5005        	ldw	x,#20485
1316  0326 cd0000        	call	_GPIO_WriteHigh
1318  0329 84            	pop	a
1321  032a 35310002      	mov	_relay_state,#49
1323  032e ac340434      	jpf	L314
1324  0332               L514:
1325                     ; 179                                 else { GPIO_WriteLow(GPIOB,GPIO_PIN_3); relay_state[0]='0'; }
1327  0332 4b08          	push	#8
1328  0334 ae5005        	ldw	x,#20485
1329  0337 cd0000        	call	_GPIO_WriteLow
1331  033a 84            	pop	a
1334  033b 35300002      	mov	_relay_state,#48
1335  033f ac340434      	jpf	L314
1336  0343               L162:
1337                     ; 182                             case '2':
1337                     ; 183                                 if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_2); relay_state[1]='1'; }
1339  0343 96            	ldw	x,sp
1340  0344 1c002b        	addw	x,#OFST-13
1341  0347 9f            	ld	a,xl
1342  0348 5e            	swapw	x
1343  0349 1b38          	add	a,(OFST+0,sp)
1344  034b 2401          	jrnc	L05
1345  034d 5c            	incw	x
1346  034e               L05:
1347  034e 02            	rlwa	x,a
1348  034f f6            	ld	a,(x)
1349  0350 a131          	cp	a,#49
1350  0352 2611          	jrne	L124
1353  0354 4b04          	push	#4
1354  0356 ae5005        	ldw	x,#20485
1355  0359 cd0000        	call	_GPIO_WriteHigh
1357  035c 84            	pop	a
1360  035d 35310003      	mov	_relay_state+1,#49
1362  0361 ac340434      	jpf	L314
1363  0365               L124:
1364                     ; 184                                 else { GPIO_WriteLow(GPIOB,GPIO_PIN_2); relay_state[1]='0'; }
1366  0365 4b04          	push	#4
1367  0367 ae5005        	ldw	x,#20485
1368  036a cd0000        	call	_GPIO_WriteLow
1370  036d 84            	pop	a
1373  036e 35300003      	mov	_relay_state+1,#48
1374  0372 ac340434      	jpf	L314
1375  0376               L362:
1376                     ; 187                             case '3':
1376                     ; 188                                 if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_1); relay_state[2]='1'; }
1378  0376 96            	ldw	x,sp
1379  0377 1c002b        	addw	x,#OFST-13
1380  037a 9f            	ld	a,xl
1381  037b 5e            	swapw	x
1382  037c 1b38          	add	a,(OFST+0,sp)
1383  037e 2401          	jrnc	L25
1384  0380 5c            	incw	x
1385  0381               L25:
1386  0381 02            	rlwa	x,a
1387  0382 f6            	ld	a,(x)
1388  0383 a131          	cp	a,#49
1389  0385 2611          	jrne	L524
1392  0387 4b02          	push	#2
1393  0389 ae5005        	ldw	x,#20485
1394  038c cd0000        	call	_GPIO_WriteHigh
1396  038f 84            	pop	a
1399  0390 35310004      	mov	_relay_state+2,#49
1401  0394 ac340434      	jpf	L314
1402  0398               L524:
1403                     ; 189                                 else { GPIO_WriteLow(GPIOB,GPIO_PIN_1); relay_state[2]='0'; }
1405  0398 4b02          	push	#2
1406  039a ae5005        	ldw	x,#20485
1407  039d cd0000        	call	_GPIO_WriteLow
1409  03a0 84            	pop	a
1412  03a1 35300004      	mov	_relay_state+2,#48
1413  03a5 ac340434      	jpf	L314
1414  03a9               L562:
1415                     ; 192                             case '4':
1415                     ; 193                                 if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_0); relay_state[3]='1'; }
1417  03a9 96            	ldw	x,sp
1418  03aa 1c002b        	addw	x,#OFST-13
1419  03ad 9f            	ld	a,xl
1420  03ae 5e            	swapw	x
1421  03af 1b38          	add	a,(OFST+0,sp)
1422  03b1 2401          	jrnc	L45
1423  03b3 5c            	incw	x
1424  03b4               L45:
1425  03b4 02            	rlwa	x,a
1426  03b5 f6            	ld	a,(x)
1427  03b6 a131          	cp	a,#49
1428  03b8 260f          	jrne	L134
1431  03ba 4b01          	push	#1
1432  03bc ae5005        	ldw	x,#20485
1433  03bf cd0000        	call	_GPIO_WriteHigh
1435  03c2 84            	pop	a
1438  03c3 35310005      	mov	_relay_state+3,#49
1440  03c7 206b          	jra	L314
1441  03c9               L134:
1442                     ; 194                                 else { GPIO_WriteLow(GPIOB,GPIO_PIN_0); relay_state[3]='0'; }
1444  03c9 4b01          	push	#1
1445  03cb ae5005        	ldw	x,#20485
1446  03ce cd0000        	call	_GPIO_WriteLow
1448  03d1 84            	pop	a
1451  03d2 35300005      	mov	_relay_state+3,#48
1452  03d6 205c          	jra	L314
1453  03d8               L762:
1454                     ; 197                             case '5':
1454                     ; 198                                 if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOC,GPIO_PIN_3); relay_state[4]='1'; }
1456  03d8 96            	ldw	x,sp
1457  03d9 1c002b        	addw	x,#OFST-13
1458  03dc 9f            	ld	a,xl
1459  03dd 5e            	swapw	x
1460  03de 1b38          	add	a,(OFST+0,sp)
1461  03e0 2401          	jrnc	L65
1462  03e2 5c            	incw	x
1463  03e3               L65:
1464  03e3 02            	rlwa	x,a
1465  03e4 f6            	ld	a,(x)
1466  03e5 a131          	cp	a,#49
1467  03e7 260f          	jrne	L534
1470  03e9 4b08          	push	#8
1471  03eb ae500a        	ldw	x,#20490
1472  03ee cd0000        	call	_GPIO_WriteHigh
1474  03f1 84            	pop	a
1477  03f2 35310006      	mov	_relay_state+4,#49
1479  03f6 203c          	jra	L314
1480  03f8               L534:
1481                     ; 199                                 else { GPIO_WriteLow(GPIOC,GPIO_PIN_3); relay_state[4]='0'; }
1483  03f8 4b08          	push	#8
1484  03fa ae500a        	ldw	x,#20490
1485  03fd cd0000        	call	_GPIO_WriteLow
1487  0400 84            	pop	a
1490  0401 35300006      	mov	_relay_state+4,#48
1491  0405 202d          	jra	L314
1492  0407               L172:
1493                     ; 202                             case '6':
1493                     ; 203                                 if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOC,GPIO_PIN_4); relay_state[5]='1'; }
1495  0407 96            	ldw	x,sp
1496  0408 1c002b        	addw	x,#OFST-13
1497  040b 9f            	ld	a,xl
1498  040c 5e            	swapw	x
1499  040d 1b38          	add	a,(OFST+0,sp)
1500  040f 2401          	jrnc	L06
1501  0411 5c            	incw	x
1502  0412               L06:
1503  0412 02            	rlwa	x,a
1504  0413 f6            	ld	a,(x)
1505  0414 a131          	cp	a,#49
1506  0416 260f          	jrne	L144
1509  0418 4b10          	push	#16
1510  041a ae500a        	ldw	x,#20490
1511  041d cd0000        	call	_GPIO_WriteHigh
1513  0420 84            	pop	a
1516  0421 35310007      	mov	_relay_state+5,#49
1518  0425 200d          	jra	L314
1519  0427               L144:
1520                     ; 204                                 else { GPIO_WriteLow(GPIOC,GPIO_PIN_4); relay_state[5]='0'; }
1522  0427 4b10          	push	#16
1523  0429 ae500a        	ldw	x,#20490
1524  042c cd0000        	call	_GPIO_WriteLow
1526  042f 84            	pop	a
1529  0430 35300007      	mov	_relay_state+5,#48
1530  0434               L314:
1531                     ; 207                         idx += 4;
1533  0434 7b38          	ld	a,(OFST+0,sp)
1534  0436 ab04          	add	a,#4
1535  0438 6b38          	ld	(OFST+0,sp),a
1538  043a 2002          	jra	L304
1539  043c               L704:
1540                     ; 211                         idx += 1;   /* resync on unexpected byte instead of losing the rest */
1542  043c 0c38          	inc	(OFST+0,sp)
1544  043e               L304:
1545                     ; 171                 while((uint16_t)(idx + 4) <= avail)
1547  043e 7b38          	ld	a,(OFST+0,sp)
1548  0440 5f            	clrw	x
1549  0441 97            	ld	xl,a
1550  0442 1c0004        	addw	x,#4
1551  0445 7b1f          	ld	a,(OFST-25,sp)
1552  0447 905f          	clrw	y
1553  0449 9097          	ld	yl,a
1554  044b 90bf00        	ldw	c_y,y
1555  044e b300          	cpw	x,c_y
1556  0450 2203          	jrugt	L421
1557  0452 cc02bb        	jp	L104
1558  0455               L421:
1559  0455               L563:
1560                     ; 221         raw_state[0]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_2)==RESET)?'1':'0';
1562  0455 4b04          	push	#4
1563  0457 ae500f        	ldw	x,#20495
1564  045a cd0000        	call	_GPIO_ReadInputPin
1566  045d 5b01          	addw	sp,#1
1567  045f 4d            	tnz	a
1568  0460 2604          	jrne	L26
1569  0462 a631          	ld	a,#49
1570  0464 2002          	jra	L46
1571  0466               L26:
1572  0466 a630          	ld	a,#48
1573  0468               L46:
1574  0468 6b24          	ld	(OFST-20,sp),a
1576                     ; 222         raw_state[1]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_3)==RESET)?'1':'0';
1578  046a 4b08          	push	#8
1579  046c ae500f        	ldw	x,#20495
1580  046f cd0000        	call	_GPIO_ReadInputPin
1582  0472 5b01          	addw	sp,#1
1583  0474 4d            	tnz	a
1584  0475 2604          	jrne	L66
1585  0477 a631          	ld	a,#49
1586  0479 2002          	jra	L07
1587  047b               L66:
1588  047b a630          	ld	a,#48
1589  047d               L07:
1590  047d 6b25          	ld	(OFST-19,sp),a
1592                     ; 223         raw_state[2]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_4)==RESET)?'1':'0';
1594  047f 4b10          	push	#16
1595  0481 ae500f        	ldw	x,#20495
1596  0484 cd0000        	call	_GPIO_ReadInputPin
1598  0487 5b01          	addw	sp,#1
1599  0489 4d            	tnz	a
1600  048a 2604          	jrne	L27
1601  048c a631          	ld	a,#49
1602  048e 2002          	jra	L47
1603  0490               L27:
1604  0490 a630          	ld	a,#48
1605  0492               L47:
1606  0492 6b26          	ld	(OFST-18,sp),a
1608                     ; 224         raw_state[3]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_7)==RESET)?'1':'0';
1610  0494 4b80          	push	#128
1611  0496 ae500f        	ldw	x,#20495
1612  0499 cd0000        	call	_GPIO_ReadInputPin
1614  049c 5b01          	addw	sp,#1
1615  049e 4d            	tnz	a
1616  049f 2604          	jrne	L67
1617  04a1 a631          	ld	a,#49
1618  04a3 2002          	jra	L001
1619  04a5               L67:
1620  04a5 a630          	ld	a,#48
1621  04a7               L001:
1622  04a7 6b27          	ld	(OFST-17,sp),a
1624                     ; 226         if(raw_state[0]==last_raw[0] && raw_state[1]==last_raw[1] &&
1624                     ; 227            raw_state[2]==last_raw[2] && raw_state[3]==last_raw[3])
1626  04a9 7b24          	ld	a,(OFST-20,sp)
1627  04ab 111b          	cp	a,(OFST-29,sp)
1628  04ad 2622          	jrne	L744
1630  04af 7b25          	ld	a,(OFST-19,sp)
1631  04b1 111c          	cp	a,(OFST-28,sp)
1632  04b3 261c          	jrne	L744
1634  04b5 7b26          	ld	a,(OFST-18,sp)
1635  04b7 111d          	cp	a,(OFST-27,sp)
1636  04b9 2616          	jrne	L744
1638  04bb 7b27          	ld	a,(OFST-17,sp)
1639  04bd 111e          	cp	a,(OFST-26,sp)
1640  04bf 2610          	jrne	L744
1641                     ; 229             curr_state[0]=raw_state[0];
1643  04c1 7b24          	ld	a,(OFST-20,sp)
1644  04c3 6b20          	ld	(OFST-24,sp),a
1646                     ; 230             curr_state[1]=raw_state[1];
1648  04c5 7b25          	ld	a,(OFST-19,sp)
1649  04c7 6b21          	ld	(OFST-23,sp),a
1651                     ; 231             curr_state[2]=raw_state[2];
1653  04c9 7b26          	ld	a,(OFST-18,sp)
1654  04cb 6b22          	ld	(OFST-22,sp),a
1656                     ; 232             curr_state[3]=raw_state[3];
1658  04cd 7b27          	ld	a,(OFST-17,sp)
1659  04cf 6b23          	ld	(OFST-21,sp),a
1661  04d1               L744:
1662                     ; 234         last_raw[0]=raw_state[0];
1664  04d1 7b24          	ld	a,(OFST-20,sp)
1665  04d3 6b1b          	ld	(OFST-29,sp),a
1667                     ; 235         last_raw[1]=raw_state[1];
1669  04d5 7b25          	ld	a,(OFST-19,sp)
1670  04d7 6b1c          	ld	(OFST-28,sp),a
1672                     ; 236         last_raw[2]=raw_state[2];
1674  04d9 7b26          	ld	a,(OFST-18,sp)
1675  04db 6b1d          	ld	(OFST-27,sp),a
1677                     ; 237         last_raw[3]=raw_state[3];
1679  04dd 7b27          	ld	a,(OFST-17,sp)
1680  04df 6b1e          	ld	(OFST-26,sp),a
1682                     ; 239         changed =
1682                     ; 240             (curr_state[0]!=prev_state[0]) ||
1682                     ; 241             (curr_state[1]!=prev_state[1]) ||
1682                     ; 242             (curr_state[2]!=prev_state[2]) ||
1682                     ; 243             (curr_state[3]!=prev_state[3]);
1684  04e1 7b20          	ld	a,(OFST-24,sp)
1685  04e3 1117          	cp	a,(OFST-33,sp)
1686  04e5 2612          	jrne	L401
1687  04e7 7b21          	ld	a,(OFST-23,sp)
1688  04e9 1118          	cp	a,(OFST-32,sp)
1689  04eb 260c          	jrne	L401
1690  04ed 7b22          	ld	a,(OFST-22,sp)
1691  04ef 1119          	cp	a,(OFST-31,sp)
1692  04f1 2606          	jrne	L401
1693  04f3 7b23          	ld	a,(OFST-21,sp)
1694  04f5 111a          	cp	a,(OFST-30,sp)
1695  04f7 2704          	jreq	L201
1696  04f9               L401:
1697  04f9 a601          	ld	a,#1
1698  04fb 2001          	jra	L601
1699  04fd               L201:
1700  04fd 4f            	clr	a
1701  04fe               L601:
1702  04fe 6b1f          	ld	(OFST-25,sp),a
1704                     ; 246         send_timer++;
1706  0500 1e01          	ldw	x,(OFST-55,sp)
1707  0502 1c0001        	addw	x,#1
1708  0505 1f01          	ldw	(OFST-55,sp),x
1710                     ; 248         if(send_timer >= 30)   // ~300ms (10ms loop delay below)
1712  0507 1e01          	ldw	x,(OFST-55,sp)
1713  0509 a3001e        	cpw	x,#30
1714  050c 251a          	jrult	L154
1715                     ; 250             send_timer = 0;
1717  050e 5f            	clrw	x
1718  050f 1f01          	ldw	(OFST-55,sp),x
1720                     ; 252             build_status_frame(txbuf, curr_state);
1722  0511 96            	ldw	x,sp
1723  0512 1c0020        	addw	x,#OFST-24
1724  0515 89            	pushw	x
1725  0516 96            	ldw	x,sp
1726  0517 1c0005        	addw	x,#OFST-51
1727  051a cd0000        	call	_build_status_frame
1729  051d 85            	popw	x
1730                     ; 253             uart_send_buf(txbuf, STATUS_LEN);
1732  051e 4b14          	push	#20
1733  0520 96            	ldw	x,sp
1734  0521 1c0004        	addw	x,#OFST-52
1735  0524 cd00f1        	call	_uart_send_buf
1737  0527 84            	pop	a
1738  0528               L154:
1739                     ; 257         if(changed)
1741  0528 0d1f          	tnz	(OFST-25,sp)
1742  052a 2727          	jreq	L354
1743                     ; 259             build_status_frame(txbuf, curr_state);
1745  052c 96            	ldw	x,sp
1746  052d 1c0020        	addw	x,#OFST-24
1747  0530 89            	pushw	x
1748  0531 96            	ldw	x,sp
1749  0532 1c0005        	addw	x,#OFST-51
1750  0535 cd0000        	call	_build_status_frame
1752  0538 85            	popw	x
1753                     ; 260             uart_send_buf(txbuf, STATUS_LEN);
1755  0539 4b14          	push	#20
1756  053b 96            	ldw	x,sp
1757  053c 1c0004        	addw	x,#OFST-52
1758  053f cd00f1        	call	_uart_send_buf
1760  0542 84            	pop	a
1761                     ; 262             prev_state[0]=curr_state[0];
1763  0543 7b20          	ld	a,(OFST-24,sp)
1764  0545 6b17          	ld	(OFST-33,sp),a
1766                     ; 263             prev_state[1]=curr_state[1];
1768  0547 7b21          	ld	a,(OFST-23,sp)
1769  0549 6b18          	ld	(OFST-32,sp),a
1771                     ; 264             prev_state[2]=curr_state[2];
1773  054b 7b22          	ld	a,(OFST-22,sp)
1774  054d 6b19          	ld	(OFST-31,sp),a
1776                     ; 265             prev_state[3]=curr_state[3];
1778  054f 7b23          	ld	a,(OFST-21,sp)
1779  0551 6b1a          	ld	(OFST-30,sp),a
1781  0553               L354:
1782                     ; 268         delay_ms(10);
1784  0553 ae000a        	ldw	x,#10
1785  0556 cd007b        	call	_delay_ms
1788  0559 ac7b027b      	jpf	L163
1841                     	xdef	_main
1842                     	xdef	_boot_relay_indicator
1843                     	xdef	_GPIO_Config
1844                     	xdef	_IWDG_Config
1845                     	xdef	_uart_rx_pop
1846                     	xdef	_uart_rx_count
1847                     	xdef	_uart_send_buf
1848                     	xdef	_uart_send_byte
1849                     	xdef	_UART1_Config
1850                     	xdef	_delay_ms
1851                     	xdef	_build_status_frame
1852                     	xdef	_relay_state
1853                     	xdef	_uart_rx_tail
1854                     	xdef	_uart_rx_head
1855                     	switch	.ubsct
1856  0000               _uart_rxbuf:
1857  0000 000000000000  	ds.b	32
1858                     	xdef	_uart_rxbuf
1859                     	xref	_UART1_GetFlagStatus
1860                     	xref	_UART1_SendData8
1861                     	xref	_UART1_ITConfig
1862                     	xref	_UART1_Cmd
1863                     	xref	_UART1_Init
1864                     	xref	_CLK_HSIPrescalerConfig
1865                     	xref	_GPIO_ReadInputPin
1866                     	xref	_GPIO_WriteLow
1867                     	xref	_GPIO_WriteHigh
1868                     	xref	_GPIO_Init
1869                     	xref.b	c_x
1870                     	xref.b	c_y
1890                     	xref	c_xymov
1891                     	xref	c_smodx
1892                     	end
