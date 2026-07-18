   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.13.3 - 22 May 2025
   3                     ; Generator (Limited) V4.6.6 - 07 Jan 2026
  14                     	bsct
  15  0000               _txsize:
  16  0000 10            	dc.b	16
  17  0001 00            	dc.b	0
  18  0002 00            	dc.b	0
  19  0003 00            	dc.b	0
  20  0004 00            	dc.b	0
  21  0005 00            	dc.b	0
  22  0006 00            	dc.b	0
  23  0007 00            	dc.b	0
  24  0008               _rxsize:
  25  0008 10            	dc.b	16
  26  0009 00            	dc.b	0
  27  000a 00            	dc.b	0
  28  000b 00            	dc.b	0
  29  000c 00            	dc.b	0
  30  000d 00            	dc.b	0
  31  000e 00            	dc.b	0
  32  000f 00            	dc.b	0
  33  0010               _netinfo:
  34  0010 00            	dc.b	0
  35  0011 08            	dc.b	8
  36  0012 dc            	dc.b	220
  37  0013 11            	dc.b	17
  38  0014 22            	dc.b	34
  39  0015 33            	dc.b	51
  40  0016 c0            	dc.b	192
  41  0017 a8            	dc.b	168
  42  0018 64            	dc.b	100
  43  0019 6f            	dc.b	111
  44  001a ff            	dc.b	255
  45  001b ff            	dc.b	255
  46  001c ff            	dc.b	255
  47  001d 00            	dc.b	0
  48  001e c0            	dc.b	192
  49  001f a8            	dc.b	168
  50  0020 64            	dc.b	100
  51  0021 01            	dc.b	1
  52  0022 08            	dc.b	8
  53  0023 08            	dc.b	8
  54  0024 08            	dc.b	8
  55  0025 08            	dc.b	8
  56  0026 01            	dc.b	1
  85                     ; 70 void ee_unlock(void)
  85                     ; 71 {
  87                     	switch	.text
  88  0000               _ee_unlock:
  92                     ; 72     FLASH->DUKR = 0xAE;
  94  0000 35ae5064      	mov	20580,#174
  95                     ; 73     FLASH->DUKR = 0x56;
  97  0004 35565064      	mov	20580,#86
  99  0008               L52:
 100                     ; 74     while(!(FLASH->IAPSR & FLASH_IAPSR_DUL));
 102  0008 c6505f        	ld	a,20575
 103  000b a508          	bcp	a,#8
 104  000d 27f9          	jreq	L52
 105                     ; 75 }
 108  000f 81            	ret
 131                     ; 79 void ee_wait_done(void)
 131                     ; 80 {
 132                     	switch	.text
 133  0010               _ee_wait_done:
 137  0010               L34:
 138                     ; 81     while(!(FLASH->IAPSR & FLASH_IAPSR_EOP));
 140  0010 c6505f        	ld	a,20575
 141  0013 a504          	bcp	a,#4
 142  0015 27f9          	jreq	L34
 143                     ; 82 }
 146  0017 81            	ret
 183                     ; 84 void save_ip_to_eeprom(uint8_t *ip)
 183                     ; 85 {
 184                     	switch	.text
 185  0018               _save_ip_to_eeprom:
 187  0018 89            	pushw	x
 188       00000000      OFST:	set	0
 191                     ; 86     ee_unlock();
 193  0019 ade5          	call	_ee_unlock
 195                     ; 87     EE_IP_ADDR[0] = ip[0]; ee_wait_done();
 197  001b 1e01          	ldw	x,(OFST+1,sp)
 198  001d f6            	ld	a,(x)
 199  001e c74001        	ld	16385,a
 202  0021 aded          	call	_ee_wait_done
 204                     ; 88     EE_IP_ADDR[1] = ip[1]; ee_wait_done();
 206  0023 1e01          	ldw	x,(OFST+1,sp)
 207  0025 e601          	ld	a,(1,x)
 208  0027 c74002        	ld	16386,a
 211  002a ade4          	call	_ee_wait_done
 213                     ; 89     EE_IP_ADDR[2] = ip[2]; ee_wait_done();
 215  002c 1e01          	ldw	x,(OFST+1,sp)
 216  002e e602          	ld	a,(2,x)
 217  0030 c74003        	ld	16387,a
 220  0033 addb          	call	_ee_wait_done
 222                     ; 90     EE_IP_ADDR[3] = ip[3]; ee_wait_done();
 224  0035 1e01          	ldw	x,(OFST+1,sp)
 225  0037 e603          	ld	a,(3,x)
 226  0039 c74004        	ld	16388,a
 229  003c add2          	call	_ee_wait_done
 231                     ; 91     *EE_MAGIC_ADDR = EE_MAGIC; ee_wait_done();
 233  003e 35a54000      	mov	16384,#165
 236  0042 adcc          	call	_ee_wait_done
 238                     ; 92 }
 241  0044 85            	popw	x
 242  0045 81            	ret
 267                     ; 94 void load_ip_from_eeprom(void)
 267                     ; 95 {
 268                     	switch	.text
 269  0046               _load_ip_from_eeprom:
 273                     ; 96     if(*EE_MAGIC_ADDR == EE_MAGIC)
 275  0046 c64000        	ld	a,16384
 276  0049 a1a5          	cp	a,#165
 277  004b 2614          	jrne	L57
 278                     ; 98         netinfo.ip[0] = EE_IP_ADDR[0];
 280  004d 5540010016    	mov	_netinfo+6,16385
 281                     ; 99         netinfo.ip[1] = EE_IP_ADDR[1];
 283  0052 5540020017    	mov	_netinfo+7,16386
 284                     ; 100         netinfo.ip[2] = EE_IP_ADDR[2];
 286  0057 5540030018    	mov	_netinfo+8,16387
 287                     ; 101         netinfo.ip[3] = EE_IP_ADDR[3];
 289  005c 5540040019    	mov	_netinfo+9,16388
 290  0061               L57:
 291                     ; 103 }
 294  0061 81            	ret
 318                     ; 105 void apply_default_ip(void)
 318                     ; 106 {
 319                     	switch	.text
 320  0062               _apply_default_ip:
 324                     ; 107     netinfo.ip[0] = 192;
 326  0062 35c00016      	mov	_netinfo+6,#192
 327                     ; 108     netinfo.ip[1] = 168;
 329  0066 35a80017      	mov	_netinfo+7,#168
 330                     ; 109     netinfo.ip[2] = 100;
 332  006a 35640018      	mov	_netinfo+8,#100
 333                     ; 110     netinfo.ip[3] = 111;
 335  006e 356f0019      	mov	_netinfo+9,#111
 336                     ; 111 }
 339  0072 81            	ret
 438                     ; 116 uint8_t parse_ip(uint8_t *s, uint8_t maxlen, uint8_t *out)
 438                     ; 117 {
 439                     	switch	.text
 440  0073               _parse_ip:
 442  0073 89            	pushw	x
 443  0074 5206          	subw	sp,#6
 444       00000006      OFST:	set	6
 447                     ; 118     uint8_t i, c, val = 0, oct = 0, got_digit = 0;
 449  0076 0f05          	clr	(OFST-1,sp)
 453  0078 0f02          	clr	(OFST-4,sp)
 457  007a 0f04          	clr	(OFST-2,sp)
 459                     ; 120     for(i = 0; i < maxlen; i++)
 461  007c 0f03          	clr	(OFST-3,sp)
 464  007e 2054          	jra	L561
 465  0080               L161:
 466                     ; 122         c = s[i];
 468  0080 7b03          	ld	a,(OFST-3,sp)
 469  0082 5f            	clrw	x
 470  0083 97            	ld	xl,a
 471  0084 72fb07        	addw	x,(OFST+1,sp)
 472  0087 f6            	ld	a,(x)
 473  0088 6b06          	ld	(OFST+0,sp),a
 475                     ; 123         if(c >= '0' && c <= '9')
 477  008a 7b06          	ld	a,(OFST+0,sp)
 478  008c a130          	cp	a,#48
 479  008e 251d          	jrult	L171
 481  0090 7b06          	ld	a,(OFST+0,sp)
 482  0092 a13a          	cp	a,#58
 483  0094 2417          	jruge	L171
 484                     ; 125             val = (uint8_t)(val*10 + (c - '0'));
 486  0096 7b06          	ld	a,(OFST+0,sp)
 487  0098 a030          	sub	a,#48
 488  009a 6b01          	ld	(OFST-5,sp),a
 490  009c 7b05          	ld	a,(OFST-1,sp)
 491  009e 97            	ld	xl,a
 492  009f a60a          	ld	a,#10
 493  00a1 42            	mul	x,a
 494  00a2 9f            	ld	a,xl
 495  00a3 1b01          	add	a,(OFST-5,sp)
 496  00a5 6b05          	ld	(OFST-1,sp),a
 498                     ; 126             got_digit = 1;
 500  00a7 a601          	ld	a,#1
 501  00a9 6b04          	ld	(OFST-2,sp),a
 504  00ab 2025          	jra	L371
 505  00ad               L171:
 506                     ; 128         else if(c == '.')
 508  00ad 7b06          	ld	a,(OFST+0,sp)
 509  00af a12e          	cp	a,#46
 510  00b1 2627          	jrne	L761
 511                     ; 130             if(!got_digit || oct >= 3) return 0;
 513  00b3 0d04          	tnz	(OFST-2,sp)
 514  00b5 2706          	jreq	L102
 516  00b7 7b02          	ld	a,(OFST-4,sp)
 517  00b9 a103          	cp	a,#3
 518  00bb 2503          	jrult	L771
 519  00bd               L102:
 522  00bd 4f            	clr	a
 524  00be 2025          	jra	L02
 525  00c0               L771:
 526                     ; 131             out[oct++] = val;
 528  00c0 7b02          	ld	a,(OFST-4,sp)
 529  00c2 97            	ld	xl,a
 530  00c3 0c02          	inc	(OFST-4,sp)
 532  00c5 9f            	ld	a,xl
 533  00c6 5f            	clrw	x
 534  00c7 97            	ld	xl,a
 535  00c8 72fb0c        	addw	x,(OFST+6,sp)
 536  00cb 7b05          	ld	a,(OFST-1,sp)
 537  00cd f7            	ld	(x),a
 538                     ; 132             val = 0;
 540  00ce 0f05          	clr	(OFST-1,sp)
 542                     ; 133             got_digit = 0;
 544  00d0 0f04          	clr	(OFST-2,sp)
 547  00d2               L371:
 548                     ; 120     for(i = 0; i < maxlen; i++)
 550  00d2 0c03          	inc	(OFST-3,sp)
 552  00d4               L561:
 555  00d4 7b03          	ld	a,(OFST-3,sp)
 556  00d6 110b          	cp	a,(OFST+5,sp)
 557  00d8 25a6          	jrult	L161
 558  00da               L761:
 559                     ; 137     if(!got_digit || oct != 3) return 0;
 561  00da 0d04          	tnz	(OFST-2,sp)
 562  00dc 2706          	jreq	L702
 564  00de 7b02          	ld	a,(OFST-4,sp)
 565  00e0 a103          	cp	a,#3
 566  00e2 2704          	jreq	L502
 567  00e4               L702:
 570  00e4 4f            	clr	a
 572  00e5               L02:
 574  00e5 5b08          	addw	sp,#8
 575  00e7 81            	ret
 576  00e8               L502:
 577                     ; 138     out[3] = val;
 579  00e8 7b05          	ld	a,(OFST-1,sp)
 580  00ea 1e0c          	ldw	x,(OFST+6,sp)
 581  00ec e703          	ld	(3,x),a
 582                     ; 139     return 1;
 584  00ee a601          	ld	a,#1
 586  00f0 20f3          	jra	L02
 589                     	bsct
 590  0027               _relay_state:
 591  0027 30            	dc.b	48
 592  0028 30            	dc.b	48
 593  0029 30            	dc.b	48
 594  002a 30            	dc.b	48
 595  002b 30            	dc.b	48
 596  002c 30            	dc.b	48
 640                     ; 147 void build_status_frame(uint8_t *buf, uint8_t *instate)
 640                     ; 148 {
 641                     	switch	.text
 642  00f2               _build_status_frame:
 644  00f2 89            	pushw	x
 645       00000000      OFST:	set	0
 648                     ; 149     buf[0]='I';  buf[1]='N';  buf[2]=':';
 650  00f3 a649          	ld	a,#73
 651  00f5 f7            	ld	(x),a
 654  00f6 a64e          	ld	a,#78
 655  00f8 e701          	ld	(1,x),a
 658  00fa a63a          	ld	a,#58
 659  00fc e702          	ld	(2,x),a
 660                     ; 150     buf[3]=instate[0]; buf[4]=instate[1]; buf[5]=instate[2]; buf[6]=instate[3];
 662  00fe 1e05          	ldw	x,(OFST+5,sp)
 663  0100 f6            	ld	a,(x)
 664  0101 1e01          	ldw	x,(OFST+1,sp)
 665  0103 e703          	ld	(3,x),a
 668  0105 1e05          	ldw	x,(OFST+5,sp)
 669  0107 e601          	ld	a,(1,x)
 670  0109 1e01          	ldw	x,(OFST+1,sp)
 671  010b e704          	ld	(4,x),a
 674  010d 1e05          	ldw	x,(OFST+5,sp)
 675  010f e602          	ld	a,(2,x)
 676  0111 1e01          	ldw	x,(OFST+1,sp)
 677  0113 e705          	ld	(5,x),a
 680  0115 1e05          	ldw	x,(OFST+5,sp)
 681  0117 e603          	ld	a,(3,x)
 682  0119 1e01          	ldw	x,(OFST+1,sp)
 683  011b e706          	ld	(6,x),a
 684                     ; 151     buf[7]=' ';
 686  011d 1e01          	ldw	x,(OFST+1,sp)
 687  011f a620          	ld	a,#32
 688  0121 e707          	ld	(7,x),a
 689                     ; 152     buf[8]='O';  buf[9]='U'; buf[10]='T'; buf[11]=':';
 691  0123 1e01          	ldw	x,(OFST+1,sp)
 692  0125 a64f          	ld	a,#79
 693  0127 e708          	ld	(8,x),a
 696  0129 1e01          	ldw	x,(OFST+1,sp)
 697  012b a655          	ld	a,#85
 698  012d e709          	ld	(9,x),a
 701  012f 1e01          	ldw	x,(OFST+1,sp)
 702  0131 a654          	ld	a,#84
 703  0133 e70a          	ld	(10,x),a
 706  0135 1e01          	ldw	x,(OFST+1,sp)
 707  0137 a63a          	ld	a,#58
 708  0139 e70b          	ld	(11,x),a
 709                     ; 153     buf[12]=relay_state[0];
 711  013b 1e01          	ldw	x,(OFST+1,sp)
 712  013d b627          	ld	a,_relay_state
 713  013f e70c          	ld	(12,x),a
 714                     ; 154     buf[13]=relay_state[1];
 716  0141 1e01          	ldw	x,(OFST+1,sp)
 717  0143 b628          	ld	a,_relay_state+1
 718  0145 e70d          	ld	(13,x),a
 719                     ; 155     buf[14]=relay_state[2];
 721  0147 1e01          	ldw	x,(OFST+1,sp)
 722  0149 b629          	ld	a,_relay_state+2
 723  014b e70e          	ld	(14,x),a
 724                     ; 156     buf[15]=relay_state[3];
 726  014d 1e01          	ldw	x,(OFST+1,sp)
 727  014f b62a          	ld	a,_relay_state+3
 728  0151 e70f          	ld	(15,x),a
 729                     ; 157     buf[16]=relay_state[4];
 731  0153 1e01          	ldw	x,(OFST+1,sp)
 732  0155 b62b          	ld	a,_relay_state+4
 733  0157 e710          	ld	(16,x),a
 734                     ; 158     buf[17]=relay_state[5];
 736  0159 1e01          	ldw	x,(OFST+1,sp)
 737  015b b62c          	ld	a,_relay_state+5
 738  015d e711          	ld	(17,x),a
 739                     ; 159     buf[18]='\r';
 741  015f 1e01          	ldw	x,(OFST+1,sp)
 742  0161 a60d          	ld	a,#13
 743  0163 e712          	ld	(18,x),a
 744                     ; 160     buf[19]='\n';
 746  0165 1e01          	ldw	x,(OFST+1,sp)
 747  0167 a60a          	ld	a,#10
 748  0169 e713          	ld	(19,x),a
 749                     ; 161 }
 752  016b 85            	popw	x
 753  016c 81            	ret
 805                     ; 163 void delay_ms(uint16_t ms)
 805                     ; 164 {
 806                     	switch	.text
 807  016d               _delay_ms:
 809  016d 89            	pushw	x
 810  016e 5204          	subw	sp,#4
 811       00000004      OFST:	set	4
 814                     ; 167     for(i=0;i<ms;i++)
 816  0170 5f            	clrw	x
 817  0171 1f01          	ldw	(OFST-3,sp),x
 820  0173 2018          	jra	L562
 821  0175               L162:
 822                     ; 169         for(j=0;j<500;j++);
 824  0175 5f            	clrw	x
 825  0176 1f03          	ldw	(OFST-1,sp),x
 827  0178               L172:
 831  0178 1e03          	ldw	x,(OFST-1,sp)
 832  017a 1c0001        	addw	x,#1
 833  017d 1f03          	ldw	(OFST-1,sp),x
 837  017f 1e03          	ldw	x,(OFST-1,sp)
 838  0181 a301f4        	cpw	x,#500
 839  0184 25f2          	jrult	L172
 840                     ; 167     for(i=0;i<ms;i++)
 842  0186 1e01          	ldw	x,(OFST-3,sp)
 843  0188 1c0001        	addw	x,#1
 844  018b 1f01          	ldw	(OFST-3,sp),x
 846  018d               L562:
 849  018d 1e01          	ldw	x,(OFST-3,sp)
 850  018f 1305          	cpw	x,(OFST+1,sp)
 851  0191 25e2          	jrult	L162
 852                     ; 171 }
 855  0193 5b06          	addw	sp,#6
 856  0195 81            	ret
 880                     ; 174 void wizchip_select(void)
 880                     ; 175 {
 881                     	switch	.text
 882  0196               _wizchip_select:
 886                     ; 176     GPIO_WriteLow(W5500_CS_PORT,W5500_CS_PIN);
 888  0196 4b08          	push	#8
 889  0198 ae5000        	ldw	x,#20480
 890  019b cd0000        	call	_GPIO_WriteLow
 892  019e 84            	pop	a
 893                     ; 177 }
 896  019f 81            	ret
 920                     ; 179 void wizchip_deselect(void)
 920                     ; 180 {
 921                     	switch	.text
 922  01a0               _wizchip_deselect:
 926                     ; 181     GPIO_WriteHigh(W5500_CS_PORT,W5500_CS_PIN);
 928  01a0 4b08          	push	#8
 929  01a2 ae5000        	ldw	x,#20480
 930  01a5 cd0000        	call	_GPIO_WriteHigh
 932  01a8 84            	pop	a
 933                     ; 182 }
 936  01a9 81            	ret
 973                     ; 185 void spi_writebyte(uint8_t wb)
 973                     ; 186 {
 974                     	switch	.text
 975  01aa               _spi_writebyte:
 979                     ; 187     SPI_SendData(wb);
 981  01aa cd0000        	call	_SPI_SendData
 984  01ad               L733:
 985                     ; 189     while(SPI_GetFlagStatus(SPI_FLAG_TXE)==RESET);
 987  01ad a602          	ld	a,#2
 988  01af cd0000        	call	_SPI_GetFlagStatus
 990  01b2 4d            	tnz	a
 991  01b3 27f8          	jreq	L733
 993  01b5               L543:
 994                     ; 191     while(SPI_GetFlagStatus(SPI_FLAG_RXNE)==RESET);
 996  01b5 a601          	ld	a,#1
 997  01b7 cd0000        	call	_SPI_GetFlagStatus
 999  01ba 4d            	tnz	a
1000  01bb 27f8          	jreq	L543
1001                     ; 193     SPI_ReceiveData();
1003  01bd cd0000        	call	_SPI_ReceiveData
1005                     ; 194 }
1008  01c0 81            	ret
1034                     ; 196 uint8_t spi_readbyte(void)
1034                     ; 197 {
1035                     	switch	.text
1036  01c1               _spi_readbyte:
1040                     ; 198     SPI_SendData(0xFF);
1042  01c1 a6ff          	ld	a,#255
1043  01c3 cd0000        	call	_SPI_SendData
1046  01c6               L363:
1047                     ; 200     while(SPI_GetFlagStatus(SPI_FLAG_RXNE)==RESET);
1049  01c6 a601          	ld	a,#1
1050  01c8 cd0000        	call	_SPI_GetFlagStatus
1052  01cb 4d            	tnz	a
1053  01cc 27f8          	jreq	L363
1054                     ; 202     return SPI_ReceiveData();
1056  01ce cd0000        	call	_SPI_ReceiveData
1060  01d1 81            	ret
1087                     ; 206 void SPI_Config(void)
1087                     ; 207 {
1088                     	switch	.text
1089  01d2               _SPI_Config:
1093                     ; 208     GPIO_Init(GPIOC,GPIO_PIN_5,GPIO_MODE_OUT_PP_HIGH_FAST);
1095  01d2 4bf0          	push	#240
1096  01d4 4b20          	push	#32
1097  01d6 ae500a        	ldw	x,#20490
1098  01d9 cd0000        	call	_GPIO_Init
1100  01dc 85            	popw	x
1101                     ; 209     GPIO_Init(GPIOC,GPIO_PIN_6,GPIO_MODE_OUT_PP_HIGH_FAST);
1103  01dd 4bf0          	push	#240
1104  01df 4b40          	push	#64
1105  01e1 ae500a        	ldw	x,#20490
1106  01e4 cd0000        	call	_GPIO_Init
1108  01e7 85            	popw	x
1109                     ; 210     GPIO_Init(GPIOC,GPIO_PIN_7,GPIO_MODE_IN_FL_NO_IT);
1111  01e8 4b00          	push	#0
1112  01ea 4b80          	push	#128
1113  01ec ae500a        	ldw	x,#20490
1114  01ef cd0000        	call	_GPIO_Init
1116  01f2 85            	popw	x
1117                     ; 212     GPIO_Init(W5500_CS_PORT,W5500_CS_PIN,GPIO_MODE_OUT_PP_HIGH_FAST);
1119  01f3 4bf0          	push	#240
1120  01f5 4b08          	push	#8
1121  01f7 ae5000        	ldw	x,#20480
1122  01fa cd0000        	call	_GPIO_Init
1124  01fd 85            	popw	x
1125                     ; 214     SPI_DeInit();
1127  01fe cd0000        	call	_SPI_DeInit
1129                     ; 216     SPI_Init(
1129                     ; 217         SPI_FIRSTBIT_MSB,
1129                     ; 218         SPI_BAUDRATEPRESCALER_4,
1129                     ; 219         SPI_MODE_MASTER,
1129                     ; 220         SPI_CLOCKPOLARITY_LOW,
1129                     ; 221         SPI_CLOCKPHASE_1EDGE,
1129                     ; 222         SPI_DATADIRECTION_2LINES_FULLDUPLEX,
1129                     ; 223         SPI_NSS_SOFT,
1129                     ; 224         0x07);
1131  0201 4b07          	push	#7
1132  0203 4b02          	push	#2
1133  0205 4b00          	push	#0
1134  0207 4b00          	push	#0
1135  0209 4b00          	push	#0
1136  020b 4b04          	push	#4
1137  020d ae0008        	ldw	x,#8
1138  0210 cd0000        	call	_SPI_Init
1140  0213 5b06          	addw	sp,#6
1141                     ; 226     SPI_Cmd(ENABLE);
1143  0215 a601          	ld	a,#1
1144  0217 cd0000        	call	_SPI_Cmd
1146                     ; 227 }
1149  021a 81            	ret
1176                     ; 230 void W5500_Reset(void)
1176                     ; 231 {
1177                     	switch	.text
1178  021b               _W5500_Reset:
1182                     ; 232     GPIO_Init(W5500_RST_PORT,
1182                     ; 233               W5500_RST_PIN,
1182                     ; 234               GPIO_MODE_OUT_PP_HIGH_FAST);
1184  021b 4bf0          	push	#240
1185  021d 4b20          	push	#32
1186  021f ae5014        	ldw	x,#20500
1187  0222 cd0000        	call	_GPIO_Init
1189  0225 85            	popw	x
1190                     ; 236     GPIO_WriteLow(W5500_RST_PORT,W5500_RST_PIN);
1192  0226 4b20          	push	#32
1193  0228 ae5014        	ldw	x,#20500
1194  022b cd0000        	call	_GPIO_WriteLow
1196  022e 84            	pop	a
1197                     ; 238     delay_ms(50);
1199  022f ae0032        	ldw	x,#50
1200  0232 cd016d        	call	_delay_ms
1202                     ; 240     GPIO_WriteHigh(W5500_RST_PORT,W5500_RST_PIN);
1204  0235 4b20          	push	#32
1205  0237 ae5014        	ldw	x,#20500
1206  023a cd0000        	call	_GPIO_WriteHigh
1208  023d 84            	pop	a
1209                     ; 242     delay_ms(200);
1211  023e ae00c8        	ldw	x,#200
1212  0241 cd016d        	call	_delay_ms
1214                     ; 243 }
1217  0244 81            	ret
1255                     ; 246 void W5500_Init(void)
1255                     ; 247 {
1256                     	switch	.text
1257  0245               _W5500_Init:
1261                     ; 248     reg_wizchip_cs_cbfunc(wizchip_select,wizchip_deselect);
1263  0245 ae01a0        	ldw	x,#_wizchip_deselect
1264  0248 89            	pushw	x
1265  0249 ae0196        	ldw	x,#_wizchip_select
1266  024c cd0000        	call	_reg_wizchip_cs_cbfunc
1268  024f 85            	popw	x
1269                     ; 250     reg_wizchip_spi_cbfunc(spi_readbyte,
1269                     ; 251                            spi_writebyte);
1271  0250 ae01aa        	ldw	x,#_spi_writebyte
1272  0253 89            	pushw	x
1273  0254 ae01c1        	ldw	x,#_spi_readbyte
1274  0257 cd0000        	call	_reg_wizchip_spi_cbfunc
1276  025a 85            	popw	x
1277                     ; 253     wizchip_init(txsize,rxsize);
1279  025b ae0008        	ldw	x,#_rxsize
1280  025e 89            	pushw	x
1281  025f ae0000        	ldw	x,#_txsize
1282  0262 cd0000        	call	_wizchip_init
1284  0265 85            	popw	x
1285                     ; 255     wizchip_setnetinfo(&netinfo);
1287  0266 ae0010        	ldw	x,#_netinfo
1288  0269 cd0000        	call	_wizchip_setnetinfo
1290                     ; 256 }
1293  026c 81            	ret
1319                     ; 262 void wizchip_recover(void)
1319                     ; 263 {
1320                     	switch	.text
1321  026d               _wizchip_recover:
1325                     ; 264     close(SOCK_TCPS);
1327  026d 4f            	clr	a
1328  026e cd0000        	call	_close
1330                     ; 265     W5500_Reset();
1332  0271 ada8          	call	_W5500_Reset
1334                     ; 266     W5500_Init();
1336  0273 add0          	call	_W5500_Init
1338                     ; 267 }
1341  0275 81            	ret
1364                     ; 270 void IWDG_Config(void)
1364                     ; 271 {
1365                     	switch	.text
1366  0276               _IWDG_Config:
1370                     ; 272     IWDG->KR  = 0xCC; /* start the independent watchdog */
1372  0276 35cc50e0      	mov	20704,#204
1373                     ; 273     IWDG->KR  = 0x55; /* unlock PR/RLR */
1375  027a 355550e0      	mov	20704,#85
1376                     ; 274     IWDG->PR  = 0x06; /* /256 prescaler */
1378  027e 350650e1      	mov	20705,#6
1379                     ; 275     IWDG->RLR = 0xFF; /* ~2s timeout: last-resort recovery if the loop ever truly wedges */
1381  0282 35ff50e2      	mov	20706,#255
1382                     ; 276 }
1385  0286 81            	ret
1409                     ; 277 void GPIO_Config(void)
1409                     ; 278 {
1410                     	switch	.text
1411  0287               _GPIO_Config:
1415                     ; 280     GPIO_Init(GPIOB, GPIO_PIN_3, GPIO_MODE_OUT_PP_LOW_FAST); // R1
1417  0287 4be0          	push	#224
1418  0289 4b08          	push	#8
1419  028b ae5005        	ldw	x,#20485
1420  028e cd0000        	call	_GPIO_Init
1422  0291 85            	popw	x
1423                     ; 281     GPIO_Init(GPIOB, GPIO_PIN_2, GPIO_MODE_OUT_PP_LOW_FAST); // R2
1425  0292 4be0          	push	#224
1426  0294 4b04          	push	#4
1427  0296 ae5005        	ldw	x,#20485
1428  0299 cd0000        	call	_GPIO_Init
1430  029c 85            	popw	x
1431                     ; 282     GPIO_Init(GPIOB, GPIO_PIN_1, GPIO_MODE_OUT_PP_LOW_FAST); // R3
1433  029d 4be0          	push	#224
1434  029f 4b02          	push	#2
1435  02a1 ae5005        	ldw	x,#20485
1436  02a4 cd0000        	call	_GPIO_Init
1438  02a7 85            	popw	x
1439                     ; 283     GPIO_Init(GPIOB, GPIO_PIN_0, GPIO_MODE_OUT_PP_LOW_FAST); // R4
1441  02a8 4be0          	push	#224
1442  02aa 4b01          	push	#1
1443  02ac ae5005        	ldw	x,#20485
1444  02af cd0000        	call	_GPIO_Init
1446  02b2 85            	popw	x
1447                     ; 284     GPIO_Init(GPIOC, GPIO_PIN_3, GPIO_MODE_OUT_PP_LOW_FAST); // R5
1449  02b3 4be0          	push	#224
1450  02b5 4b08          	push	#8
1451  02b7 ae500a        	ldw	x,#20490
1452  02ba cd0000        	call	_GPIO_Init
1454  02bd 85            	popw	x
1455                     ; 285     GPIO_Init(GPIOC, GPIO_PIN_4, GPIO_MODE_OUT_PP_LOW_FAST); // R6
1457  02be 4be0          	push	#224
1458  02c0 4b10          	push	#16
1459  02c2 ae500a        	ldw	x,#20490
1460  02c5 cd0000        	call	_GPIO_Init
1462  02c8 85            	popw	x
1463                     ; 288     GPIO_Init(GPIOD, GPIO_PIN_2, GPIO_MODE_IN_PU_NO_IT); // DI1
1465  02c9 4b40          	push	#64
1466  02cb 4b04          	push	#4
1467  02cd ae500f        	ldw	x,#20495
1468  02d0 cd0000        	call	_GPIO_Init
1470  02d3 85            	popw	x
1471                     ; 289     GPIO_Init(GPIOD, GPIO_PIN_3, GPIO_MODE_IN_PU_NO_IT); // DI2
1473  02d4 4b40          	push	#64
1474  02d6 4b08          	push	#8
1475  02d8 ae500f        	ldw	x,#20495
1476  02db cd0000        	call	_GPIO_Init
1478  02de 85            	popw	x
1479                     ; 290     GPIO_Init(GPIOD, GPIO_PIN_4, GPIO_MODE_IN_PU_NO_IT); // DI3
1481  02df 4b40          	push	#64
1482  02e1 4b10          	push	#16
1483  02e3 ae500f        	ldw	x,#20495
1484  02e6 cd0000        	call	_GPIO_Init
1486  02e9 85            	popw	x
1487                     ; 291     GPIO_Init(GPIOD, GPIO_PIN_7, GPIO_MODE_IN_PU_NO_IT); // DI4
1489  02ea 4b40          	push	#64
1490  02ec 4b80          	push	#128
1491  02ee ae500f        	ldw	x,#20495
1492  02f1 cd0000        	call	_GPIO_Init
1494  02f4 85            	popw	x
1495                     ; 294     GPIO_Init(HARDRST_PORT, HARDRST_PIN, GPIO_MODE_IN_PU_NO_IT);
1497  02f5 4b40          	push	#64
1498  02f7 4b80          	push	#128
1499  02f9 ae5005        	ldw	x,#20485
1500  02fc cd0000        	call	_GPIO_Init
1502  02ff 85            	popw	x
1503                     ; 295 }
1506  0300 81            	ret
1533                     ; 299 void boot_relay_indicator(void)
1533                     ; 300 {
1534                     	switch	.text
1535  0301               _boot_relay_indicator:
1539                     ; 301     GPIO_WriteHigh(GPIOB, GPIO_PIN_3);
1541  0301 4b08          	push	#8
1542  0303 ae5005        	ldw	x,#20485
1543  0306 cd0000        	call	_GPIO_WriteHigh
1545  0309 84            	pop	a
1546                     ; 302     GPIO_WriteHigh(GPIOB, GPIO_PIN_2);
1548  030a 4b04          	push	#4
1549  030c ae5005        	ldw	x,#20485
1550  030f cd0000        	call	_GPIO_WriteHigh
1552  0312 84            	pop	a
1553                     ; 303     GPIO_WriteHigh(GPIOB, GPIO_PIN_1);
1555  0313 4b02          	push	#2
1556  0315 ae5005        	ldw	x,#20485
1557  0318 cd0000        	call	_GPIO_WriteHigh
1559  031b 84            	pop	a
1560                     ; 304     GPIO_WriteHigh(GPIOB, GPIO_PIN_0);
1562  031c 4b01          	push	#1
1563  031e ae5005        	ldw	x,#20485
1564  0321 cd0000        	call	_GPIO_WriteHigh
1566  0324 84            	pop	a
1567                     ; 305     GPIO_WriteHigh(GPIOC, GPIO_PIN_3);
1569  0325 4b08          	push	#8
1570  0327 ae500a        	ldw	x,#20490
1571  032a cd0000        	call	_GPIO_WriteHigh
1573  032d 84            	pop	a
1574                     ; 306     GPIO_WriteHigh(GPIOC, GPIO_PIN_4);
1576  032e 4b10          	push	#16
1577  0330 ae500a        	ldw	x,#20490
1578  0333 cd0000        	call	_GPIO_WriteHigh
1580  0336 84            	pop	a
1581                     ; 308     delay_ms(3000);
1583  0337 ae0bb8        	ldw	x,#3000
1584  033a cd016d        	call	_delay_ms
1586                     ; 310     GPIO_WriteLow(GPIOB, GPIO_PIN_3);
1588  033d 4b08          	push	#8
1589  033f ae5005        	ldw	x,#20485
1590  0342 cd0000        	call	_GPIO_WriteLow
1592  0345 84            	pop	a
1593                     ; 311     GPIO_WriteLow(GPIOB, GPIO_PIN_2);
1595  0346 4b04          	push	#4
1596  0348 ae5005        	ldw	x,#20485
1597  034b cd0000        	call	_GPIO_WriteLow
1599  034e 84            	pop	a
1600                     ; 312     GPIO_WriteLow(GPIOB, GPIO_PIN_1);
1602  034f 4b02          	push	#2
1603  0351 ae5005        	ldw	x,#20485
1604  0354 cd0000        	call	_GPIO_WriteLow
1606  0357 84            	pop	a
1607                     ; 313     GPIO_WriteLow(GPIOB, GPIO_PIN_0);
1609  0358 4b01          	push	#1
1610  035a ae5005        	ldw	x,#20485
1611  035d cd0000        	call	_GPIO_WriteLow
1613  0360 84            	pop	a
1614                     ; 314     GPIO_WriteLow(GPIOC, GPIO_PIN_3);
1616  0361 4b08          	push	#8
1617  0363 ae500a        	ldw	x,#20490
1618  0366 cd0000        	call	_GPIO_WriteLow
1620  0369 84            	pop	a
1621                     ; 315     GPIO_WriteLow(GPIOC, GPIO_PIN_4);
1623  036a 4b10          	push	#16
1624  036c ae500a        	ldw	x,#20490
1625  036f cd0000        	call	_GPIO_WriteLow
1627  0372 84            	pop	a
1628                     ; 316 }
1631  0373 81            	ret
1634                     .const:	section	.text
1635  0000               L754_curr_state:
1636  0000 30            	dc.b	48
1637  0001 30            	dc.b	48
1638  0002 30            	dc.b	48
1639  0003 30            	dc.b	48
1640  0004               L164_prev_state:
1641  0004 30            	dc.b	48
1642  0005 30            	dc.b	48
1643  0006 30            	dc.b	48
1644  0007 30            	dc.b	48
1645  0008               L364_raw_state:
1646  0008 30            	dc.b	48
1647  0009 30            	dc.b	48
1648  000a 30            	dc.b	48
1649  000b 30            	dc.b	48
1650  000c               L564_last_raw:
1651  000c 30            	dc.b	48
1652  000d 30            	dc.b	48
1653  000e 30            	dc.b	48
1654  000f 30            	dc.b	48
1849                     	switch	.const
1850  0010               L65:
1851  0010 0000ea60      	dc.l	60000
1852  0014               L001:
1853  0014 fffffff3      	dc.l	-13
1854                     ; 318 void main(void)
1854                     ; 319 {
1855                     	switch	.text
1856  0374               _main:
1858  0374 5234          	subw	sp,#52
1859       00000034      OFST:	set	52
1862                     ; 323     uint8_t curr_state[4] = {'0','0','0','0'};
1864  0376 96            	ldw	x,sp
1865  0377 1c0027        	addw	x,#OFST-13
1866  037a 90ae0000      	ldw	y,#L754_curr_state
1867  037e a604          	ld	a,#4
1868  0380 cd0000        	call	c_xymov
1870                     ; 324     uint8_t prev_state[4] = {'0','0','0','0'};
1872  0383 96            	ldw	x,sp
1873  0384 1c0023        	addw	x,#OFST-17
1874  0387 90ae0004      	ldw	y,#L164_prev_state
1875  038b a604          	ld	a,#4
1876  038d cd0000        	call	c_xymov
1878                     ; 325     uint8_t raw_state[4]  = {'0','0','0','0'};
1880  0390 96            	ldw	x,sp
1881  0391 1c002b        	addw	x,#OFST-9
1882  0394 90ae0008      	ldw	y,#L364_raw_state
1883  0398 a604          	ld	a,#4
1884  039a cd0000        	call	c_xymov
1886                     ; 326     uint8_t last_raw[4]   = {'0','0','0','0'};
1888  039d 96            	ldw	x,sp
1889  039e 1c001f        	addw	x,#OFST-21
1890  03a1 90ae000c      	ldw	y,#L564_last_raw
1891  03a5 a604          	ld	a,#4
1892  03a7 cd0000        	call	c_xymov
1894                     ; 331     uint16_t send_timer = 0;
1896  03aa 5f            	clrw	x
1897  03ab 1f05          	ldw	(OFST-47,sp),x
1899                     ; 333     uint16_t rst_btn_counter = 0;
1901  03ad 5f            	clrw	x
1902  03ae 1f08          	ldw	(OFST-44,sp),x
1904                     ; 334     uint8_t  rst_btn_fired = 0;
1906  03b0 0f07          	clr	(OFST-45,sp)
1908                     ; 336     CLK_HSIPrescalerConfig(CLK_PRESCALER_HSIDIV1);
1910  03b2 4f            	clr	a
1911  03b3 cd0000        	call	_CLK_HSIPrescalerConfig
1913                     ; 338     SPI_Config();
1915  03b6 cd01d2        	call	_SPI_Config
1917                     ; 339     GPIO_Config();
1919  03b9 cd0287        	call	_GPIO_Config
1921                     ; 340     boot_relay_indicator();
1923  03bc cd0301        	call	_boot_relay_indicator
1925                     ; 341     IWDG_Config();
1927  03bf cd0276        	call	_IWDG_Config
1929                     ; 343     load_ip_from_eeprom();
1931  03c2 cd0046        	call	_load_ip_from_eeprom
1933                     ; 345     W5500_Reset();
1935  03c5 cd021b        	call	_W5500_Reset
1937                     ; 346     W5500_Init();
1939  03c8 cd0245        	call	_W5500_Init
1941  03cb               L526:
1942                     ; 350         IWDG->KR = 0xAA;   /* refresh: proves the loop is still alive */
1944  03cb 35aa50e0      	mov	20704,#170
1945                     ; 354         if(GPIO_ReadInputPin(HARDRST_PORT, HARDRST_PIN) == RESET)
1947  03cf 4b80          	push	#128
1948  03d1 ae5005        	ldw	x,#20485
1949  03d4 cd0000        	call	_GPIO_ReadInputPin
1951  03d7 5b01          	addw	sp,#1
1952  03d9 4d            	tnz	a
1953  03da 2639          	jrne	L136
1954                     ; 356             if(rst_btn_counter < 60000) rst_btn_counter++;
1956  03dc 9c            	rvf
1957  03dd 1e08          	ldw	x,(OFST-44,sp)
1958  03df cd0000        	call	c_uitolx
1960  03e2 ae0010        	ldw	x,#L65
1961  03e5 cd0000        	call	c_lcmp
1963  03e8 2e07          	jrsge	L336
1966  03ea 1e08          	ldw	x,(OFST-44,sp)
1967  03ec 1c0001        	addw	x,#1
1968  03ef 1f08          	ldw	(OFST-44,sp),x
1970  03f1               L336:
1971                     ; 357             if(!rst_btn_fired && rst_btn_counter >= 250)
1973  03f1 0d07          	tnz	(OFST-45,sp)
1974  03f3 2625          	jrne	L736
1976  03f5 1e08          	ldw	x,(OFST-44,sp)
1977  03f7 a300fa        	cpw	x,#250
1978  03fa 251e          	jrult	L736
1979                     ; 359                 rst_btn_fired = 1;
1981  03fc a601          	ld	a,#1
1982  03fe 6b07          	ld	(OFST-45,sp),a
1984                     ; 360                 apply_default_ip();
1986  0400 cd0062        	call	_apply_default_ip
1988                     ; 361                 save_ip_to_eeprom(netinfo.ip);
1990  0403 ae0016        	ldw	x,#_netinfo+6
1991  0406 cd0018        	call	_save_ip_to_eeprom
1993                     ; 362                 close(SOCK_TCPS);
1995  0409 4f            	clr	a
1996  040a cd0000        	call	_close
1998                     ; 363                 wizchip_setnetinfo(&netinfo);
2000  040d ae0010        	ldw	x,#_netinfo
2001  0410 cd0000        	call	_wizchip_setnetinfo
2003  0413 2005          	jra	L736
2004  0415               L136:
2005                     ; 368             rst_btn_counter = 0;
2007  0415 5f            	clrw	x
2008  0416 1f08          	ldw	(OFST-44,sp),x
2010                     ; 369             rst_btn_fired = 0;
2012  0418 0f07          	clr	(OFST-45,sp)
2014  041a               L736:
2015                     ; 372         switch(getSn_SR(SOCK_TCPS))
2017  041a ae0308        	ldw	x,#776
2018  041d 89            	pushw	x
2019  041e ae0000        	ldw	x,#0
2020  0421 89            	pushw	x
2021  0422 cd0000        	call	_WIZCHIP_READ
2023  0425 5b04          	addw	sp,#4
2025                     ; 564         default:
2025                     ; 565             break;
2026  0427 4d            	tnz	a
2027  0428 272b          	jreq	L764
2028  042a a013          	sub	a,#19
2029  042c 273d          	jreq	L174
2030  042e a004          	sub	a,#4
2031  0430 2741          	jreq	L374
2032  0432 4a            	dec	a
2033  0433 2603          	jrne	L231
2034  0435 cc08b3        	jp	L315
2035  0438               L231:
2036  0438 a002          	sub	a,#2
2037  043a 2603          	jrne	L431
2038  043c cc08b3        	jp	L315
2039  043f               L431:
2040  043f 4a            	dec	a
2041  0440 2603          	jrne	L631
2042  0442 cc08b3        	jp	L315
2043  0445               L631:
2044  0445 4a            	dec	a
2045  0446 2603          	jrne	L041
2046  0448 cc08ad        	jp	L115
2047  044b               L041:
2048  044b 4a            	dec	a
2049  044c 2603          	jrne	L241
2050  044e cc08b3        	jp	L315
2051  0451               L241:
2052  0451 acb708b7      	jpf	L346
2053  0455               L764:
2054                     ; 374         case SOCK_CLOSED:
2054                     ; 375             close(SOCK_TCPS);
2056  0455 4f            	clr	a
2057  0456 cd0000        	call	_close
2059                     ; 376             socket(SOCK_TCPS, Sn_MR_TCP, TCP_PORT, 0);
2061  0459 4b00          	push	#0
2062  045b ae1388        	ldw	x,#5000
2063  045e 89            	pushw	x
2064  045f ae0001        	ldw	x,#1
2065  0462 cd0000        	call	_socket
2067  0465 5b03          	addw	sp,#3
2068                     ; 377             break;
2070  0467 acb708b7      	jpf	L346
2071  046b               L174:
2072                     ; 379         case SOCK_INIT:
2072                     ; 380             listen(SOCK_TCPS);
2074  046b 4f            	clr	a
2075  046c cd0000        	call	_listen
2077                     ; 381             break;
2079  046f acb708b7      	jpf	L346
2080  0473               L374:
2081                     ; 383         case SOCK_ESTABLISHED:
2081                     ; 384 
2081                     ; 385             /* ✅ Connection event */
2081                     ; 386             if(getSn_IR(SOCK_TCPS) & Sn_IR_CON)
2083  0473 ae0208        	ldw	x,#520
2084  0476 89            	pushw	x
2085  0477 ae0000        	ldw	x,#0
2086  047a 89            	pushw	x
2087  047b cd0000        	call	_WIZCHIP_READ
2089  047e 5b04          	addw	sp,#4
2090  0480 a41f          	and	a,#31
2091  0482 a501          	bcp	a,#1
2092  0484 2603          	jrne	L441
2093  0486 cc0540        	jp	L546
2094  0489               L441:
2095                     ; 388                 setSn_IR(SOCK_TCPS, Sn_IR_CON);
2097  0489 4b01          	push	#1
2098  048b ae0208        	ldw	x,#520
2099  048e 89            	pushw	x
2100  048f ae0000        	ldw	x,#0
2101  0492 89            	pushw	x
2102  0493 cd0000        	call	_WIZCHIP_WRITE
2104  0496 5b05          	addw	sp,#5
2105                     ; 390                 prev_state[0]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_2)==RESET)?'1':'0';
2107  0498 4b04          	push	#4
2108  049a ae500f        	ldw	x,#20495
2109  049d cd0000        	call	_GPIO_ReadInputPin
2111  04a0 5b01          	addw	sp,#1
2112  04a2 4d            	tnz	a
2113  04a3 2604          	jrne	L06
2114  04a5 a631          	ld	a,#49
2115  04a7 2002          	jra	L26
2116  04a9               L06:
2117  04a9 a630          	ld	a,#48
2118  04ab               L26:
2119  04ab 6b23          	ld	(OFST-17,sp),a
2121                     ; 391                 prev_state[1]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_3)==RESET)?'1':'0';
2123  04ad 4b08          	push	#8
2124  04af ae500f        	ldw	x,#20495
2125  04b2 cd0000        	call	_GPIO_ReadInputPin
2127  04b5 5b01          	addw	sp,#1
2128  04b7 4d            	tnz	a
2129  04b8 2604          	jrne	L46
2130  04ba a631          	ld	a,#49
2131  04bc 2002          	jra	L66
2132  04be               L46:
2133  04be a630          	ld	a,#48
2134  04c0               L66:
2135  04c0 6b24          	ld	(OFST-16,sp),a
2137                     ; 392                 prev_state[2]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_4)==RESET)?'1':'0';
2139  04c2 4b10          	push	#16
2140  04c4 ae500f        	ldw	x,#20495
2141  04c7 cd0000        	call	_GPIO_ReadInputPin
2143  04ca 5b01          	addw	sp,#1
2144  04cc 4d            	tnz	a
2145  04cd 2604          	jrne	L07
2146  04cf a631          	ld	a,#49
2147  04d1 2002          	jra	L27
2148  04d3               L07:
2149  04d3 a630          	ld	a,#48
2150  04d5               L27:
2151  04d5 6b25          	ld	(OFST-15,sp),a
2153                     ; 393                 prev_state[3]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_7)==RESET)?'1':'0';
2155  04d7 4b80          	push	#128
2156  04d9 ae500f        	ldw	x,#20495
2157  04dc cd0000        	call	_GPIO_ReadInputPin
2159  04df 5b01          	addw	sp,#1
2160  04e1 4d            	tnz	a
2161  04e2 2604          	jrne	L47
2162  04e4 a631          	ld	a,#49
2163  04e6 2002          	jra	L67
2164  04e8               L47:
2165  04e8 a630          	ld	a,#48
2166  04ea               L67:
2167  04ea 6b26          	ld	(OFST-14,sp),a
2169                     ; 395                 build_status_frame(txbuf, prev_state);
2171  04ec 96            	ldw	x,sp
2172  04ed 1c0023        	addw	x,#OFST-17
2173  04f0 89            	pushw	x
2174  04f1 96            	ldw	x,sp
2175  04f2 1c000d        	addw	x,#OFST-39
2176  04f5 cd00f2        	call	_build_status_frame
2178  04f8 85            	popw	x
2179                     ; 397                 if(getSn_TX_FSR(SOCK_TCPS) >= STATUS_LEN)
2181  04f9 4f            	clr	a
2182  04fa cd0000        	call	_getSn_TX_FSR
2184  04fd a30014        	cpw	x,#20
2185  0500 253e          	jrult	L546
2186                     ; 399                     slen = send(SOCK_TCPS, txbuf, STATUS_LEN);
2188  0502 ae0014        	ldw	x,#20
2189  0505 89            	pushw	x
2190  0506 96            	ldw	x,sp
2191  0507 1c000d        	addw	x,#OFST-39
2192  050a 89            	pushw	x
2193  050b 4f            	clr	a
2194  050c cd0000        	call	_send
2196  050f 5b04          	addw	sp,#4
2197  0511 96            	ldw	x,sp
2198  0512 1c002f        	addw	x,#OFST-5
2199  0515 cd0000        	call	c_rtol
2202                     ; 400                     if(slen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
2204  0518 96            	ldw	x,sp
2205  0519 1c002f        	addw	x,#OFST-5
2206  051c cd0000        	call	c_ltor
2208  051f ae0014        	ldw	x,#L001
2209  0522 cd0000        	call	c_lcmp
2211  0525 2607          	jrne	L156
2214  0527 cd026d        	call	_wizchip_recover
2218  052a acb708b7      	jpf	L346
2219  052e               L156:
2220                     ; 401                     else if(slen <= 0) { disconnect(SOCK_TCPS); break; }
2222  052e 9c            	rvf
2223  052f 96            	ldw	x,sp
2224  0530 1c002f        	addw	x,#OFST-5
2225  0533 cd0000        	call	c_lzmp
2227  0536 2c08          	jrsgt	L546
2230  0538 4f            	clr	a
2231  0539 cd0000        	call	_disconnect
2235  053c acb708b7      	jpf	L346
2236  0540               L546:
2237                     ; 406             len = getSn_RX_RSR(SOCK_TCPS);
2239  0540 4f            	clr	a
2240  0541 cd0000        	call	_getSn_RX_RSR
2242  0544 1f33          	ldw	(OFST-1,sp),x
2244                     ; 408             if(len >= 4)
2246  0546 1e33          	ldw	x,(OFST-1,sp)
2247  0548 a30004        	cpw	x,#4
2248  054b 2403          	jruge	L641
2249  054d cc0739        	jp	L756
2250  0550               L641:
2251                     ; 410                 if(len > sizeof(rxbuf)-1)
2253  0550 1e33          	ldw	x,(OFST-1,sp)
2254  0552 a30020        	cpw	x,#32
2255  0555 2505          	jrult	L166
2256                     ; 411                     len = sizeof(rxbuf)-1;
2258  0557 ae001f        	ldw	x,#31
2259  055a 1f33          	ldw	(OFST-1,sp),x
2261  055c               L166:
2262                     ; 413                 rlen = recv(SOCK_TCPS, rxbuf, len);
2264  055c 1e33          	ldw	x,(OFST-1,sp)
2265  055e 89            	pushw	x
2266  055f ae0000        	ldw	x,#_rxbuf
2267  0562 89            	pushw	x
2268  0563 4f            	clr	a
2269  0564 cd0000        	call	_recv
2271  0567 5b04          	addw	sp,#4
2272  0569 96            	ldw	x,sp
2273  056a 1c002f        	addw	x,#OFST-5
2274  056d cd0000        	call	c_rtol
2277                     ; 415                 if(rlen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
2279  0570 96            	ldw	x,sp
2280  0571 1c002f        	addw	x,#OFST-5
2281  0574 cd0000        	call	c_ltor
2283  0577 ae0014        	ldw	x,#L001
2284  057a cd0000        	call	c_lcmp
2286  057d 2607          	jrne	L366
2289  057f cd026d        	call	_wizchip_recover
2293  0582 acb708b7      	jpf	L346
2294  0586               L366:
2295                     ; 416                 else if(rlen < 0) { disconnect(SOCK_TCPS); break; }
2297  0586 9c            	rvf
2298  0587 9c            	rvf
2299  0588 0d2f          	tnz	(OFST-5,sp)
2300  058a 2e08          	jrsge	L566
2303  058c 4f            	clr	a
2304  058d cd0000        	call	_disconnect
2308  0590 acb708b7      	jpf	L346
2309  0594               L566:
2310                     ; 419                     uint16_t idx = 0;
2312  0594 5f            	clrw	x
2313  0595 1f33          	ldw	(OFST-1,sp),x
2315                     ; 420                     uint8_t  ip_changed = 0;
2317  0597 0f0a          	clr	(OFST-42,sp)
2320  0599 ac260726      	jpf	L376
2321  059d               L176:
2322                     ; 423                         if(rxbuf[idx]=='I')
2324  059d 1e33          	ldw	x,(OFST-1,sp)
2325  059f e600          	ld	a,(_rxbuf,x)
2326  05a1 a149          	cp	a,#73
2327  05a3 264c          	jrne	L776
2328                     ; 427                             if(parse_ip(&rxbuf[idx+1], (uint8_t)(rlen - idx - 1), newip))
2330  05a5 96            	ldw	x,sp
2331  05a6 1c0001        	addw	x,#OFST-51
2332  05a9 89            	pushw	x
2333  05aa 7b34          	ld	a,(OFST+0,sp)
2334  05ac 1036          	sub	a,(OFST+2,sp)
2335  05ae 4a            	dec	a
2336  05af 88            	push	a
2337  05b0 7b36          	ld	a,(OFST+2,sp)
2338  05b2 97            	ld	xl,a
2339  05b3 7b37          	ld	a,(OFST+3,sp)
2340  05b5 ab01          	add	a,#_rxbuf+1
2341  05b7 2401          	jrnc	L201
2342  05b9 5c            	incw	x
2343  05ba               L201:
2344  05ba 5f            	clrw	x
2345  05bb 97            	ld	xl,a
2346  05bc cd0073        	call	_parse_ip
2348  05bf 5b03          	addw	sp,#3
2349  05c1 4d            	tnz	a
2350  05c2 2725          	jreq	L107
2351                     ; 429                                 netinfo.ip[0]=newip[0];
2353  05c4 7b01          	ld	a,(OFST-51,sp)
2354  05c6 b716          	ld	_netinfo+6,a
2355                     ; 430                                 netinfo.ip[1]=newip[1];
2357  05c8 7b02          	ld	a,(OFST-50,sp)
2358  05ca b717          	ld	_netinfo+7,a
2359                     ; 431                                 netinfo.ip[2]=newip[2];
2361  05cc 7b03          	ld	a,(OFST-49,sp)
2362  05ce b718          	ld	_netinfo+8,a
2363                     ; 432                                 netinfo.ip[3]=newip[3];
2365  05d0 7b04          	ld	a,(OFST-48,sp)
2366  05d2 b719          	ld	_netinfo+9,a
2367                     ; 433                                 save_ip_to_eeprom(newip);
2369  05d4 96            	ldw	x,sp
2370  05d5 1c0001        	addw	x,#OFST-51
2371  05d8 cd0018        	call	_save_ip_to_eeprom
2373                     ; 434                                 close(SOCK_TCPS);
2375  05db 4f            	clr	a
2376  05dc cd0000        	call	_close
2378                     ; 435                                 wizchip_setnetinfo(&netinfo);
2380  05df ae0010        	ldw	x,#_netinfo
2381  05e2 cd0000        	call	_wizchip_setnetinfo
2383                     ; 436                                 ip_changed = 1;
2385  05e5 a601          	ld	a,#1
2386  05e7 6b0a          	ld	(OFST-42,sp),a
2388  05e9               L107:
2389                     ; 438                             idx = (uint16_t)rlen; /* command consumes the rest of this receive */
2391  05e9 1e31          	ldw	x,(OFST-3,sp)
2392  05eb 1f33          	ldw	(OFST-1,sp),x
2395  05ed ac260726      	jpf	L376
2396  05f1               L776:
2397                     ; 440                         else if(rxbuf[idx]=='R' && rxbuf[idx+2]==',')
2399  05f1 1e33          	ldw	x,(OFST-1,sp)
2400  05f3 e600          	ld	a,(_rxbuf,x)
2401  05f5 a152          	cp	a,#82
2402  05f7 2703          	jreq	L051
2403  05f9 cc071f        	jp	L507
2404  05fc               L051:
2406  05fc 1e33          	ldw	x,(OFST-1,sp)
2407  05fe e602          	ld	a,(_rxbuf+2,x)
2408  0600 a12c          	cp	a,#44
2409  0602 2703          	jreq	L251
2410  0604 cc071f        	jp	L507
2411  0607               L251:
2412                     ; 442                             switch(rxbuf[idx+1])
2414  0607 1e33          	ldw	x,(OFST-1,sp)
2415  0609 e601          	ld	a,(_rxbuf+1,x)
2417                     ; 472                                     break;
2418  060b a031          	sub	a,#49
2419  060d 271c          	jreq	L574
2420  060f 4a            	dec	a
2421  0610 2743          	jreq	L774
2422  0612 4a            	dec	a
2423  0613 276a          	jreq	L105
2424  0615 4a            	dec	a
2425  0616 2603cc06a6    	jreq	L305
2426  061b 4a            	dec	a
2427  061c 2603          	jrne	L451
2428  061e cc06cc        	jp	L505
2429  0621               L451:
2430  0621 4a            	dec	a
2431  0622 2603          	jrne	L651
2432  0624 cc06f2        	jp	L705
2433  0627               L651:
2434  0627 ac160716      	jpf	L117
2435  062b               L574:
2436                     ; 444                                 case '1':
2436                     ; 445                                     if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_3); relay_state[0]='1'; }
2438  062b 1e33          	ldw	x,(OFST-1,sp)
2439  062d e603          	ld	a,(_rxbuf+3,x)
2440  062f a131          	cp	a,#49
2441  0631 2611          	jrne	L317
2444  0633 4b08          	push	#8
2445  0635 ae5005        	ldw	x,#20485
2446  0638 cd0000        	call	_GPIO_WriteHigh
2448  063b 84            	pop	a
2451  063c 35310027      	mov	_relay_state,#49
2453  0640 ac160716      	jpf	L117
2454  0644               L317:
2455                     ; 446                                     else { GPIO_WriteLow(GPIOB,GPIO_PIN_3); relay_state[0]='0'; }
2457  0644 4b08          	push	#8
2458  0646 ae5005        	ldw	x,#20485
2459  0649 cd0000        	call	_GPIO_WriteLow
2461  064c 84            	pop	a
2464  064d 35300027      	mov	_relay_state,#48
2465  0651 ac160716      	jpf	L117
2466  0655               L774:
2467                     ; 449                                 case '2':
2467                     ; 450                                     if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_2); relay_state[1]='1'; }
2469  0655 1e33          	ldw	x,(OFST-1,sp)
2470  0657 e603          	ld	a,(_rxbuf+3,x)
2471  0659 a131          	cp	a,#49
2472  065b 2611          	jrne	L717
2475  065d 4b04          	push	#4
2476  065f ae5005        	ldw	x,#20485
2477  0662 cd0000        	call	_GPIO_WriteHigh
2479  0665 84            	pop	a
2482  0666 35310028      	mov	_relay_state+1,#49
2484  066a ac160716      	jpf	L117
2485  066e               L717:
2486                     ; 451                                     else { GPIO_WriteLow(GPIOB,GPIO_PIN_2); relay_state[1]='0'; }
2488  066e 4b04          	push	#4
2489  0670 ae5005        	ldw	x,#20485
2490  0673 cd0000        	call	_GPIO_WriteLow
2492  0676 84            	pop	a
2495  0677 35300028      	mov	_relay_state+1,#48
2496  067b ac160716      	jpf	L117
2497  067f               L105:
2498                     ; 454                                 case '3':
2498                     ; 455                                     if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_1); relay_state[2]='1'; }
2500  067f 1e33          	ldw	x,(OFST-1,sp)
2501  0681 e603          	ld	a,(_rxbuf+3,x)
2502  0683 a131          	cp	a,#49
2503  0685 2610          	jrne	L327
2506  0687 4b02          	push	#2
2507  0689 ae5005        	ldw	x,#20485
2508  068c cd0000        	call	_GPIO_WriteHigh
2510  068f 84            	pop	a
2513  0690 35310029      	mov	_relay_state+2,#49
2515  0694 cc0716        	jra	L117
2516  0697               L327:
2517                     ; 456                                     else { GPIO_WriteLow(GPIOB,GPIO_PIN_1); relay_state[2]='0'; }
2519  0697 4b02          	push	#2
2520  0699 ae5005        	ldw	x,#20485
2521  069c cd0000        	call	_GPIO_WriteLow
2523  069f 84            	pop	a
2526  06a0 35300029      	mov	_relay_state+2,#48
2527  06a4 2070          	jra	L117
2528  06a6               L305:
2529                     ; 459                                 case '4':
2529                     ; 460                                     if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_0); relay_state[3]='1'; }
2531  06a6 1e33          	ldw	x,(OFST-1,sp)
2532  06a8 e603          	ld	a,(_rxbuf+3,x)
2533  06aa a131          	cp	a,#49
2534  06ac 260f          	jrne	L727
2537  06ae 4b01          	push	#1
2538  06b0 ae5005        	ldw	x,#20485
2539  06b3 cd0000        	call	_GPIO_WriteHigh
2541  06b6 84            	pop	a
2544  06b7 3531002a      	mov	_relay_state+3,#49
2546  06bb 2059          	jra	L117
2547  06bd               L727:
2548                     ; 461                                     else { GPIO_WriteLow(GPIOB,GPIO_PIN_0); relay_state[3]='0'; }
2550  06bd 4b01          	push	#1
2551  06bf ae5005        	ldw	x,#20485
2552  06c2 cd0000        	call	_GPIO_WriteLow
2554  06c5 84            	pop	a
2557  06c6 3530002a      	mov	_relay_state+3,#48
2558  06ca 204a          	jra	L117
2559  06cc               L505:
2560                     ; 464                                 case '5':
2560                     ; 465                                     if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOC,GPIO_PIN_3); relay_state[4]='1'; }
2562  06cc 1e33          	ldw	x,(OFST-1,sp)
2563  06ce e603          	ld	a,(_rxbuf+3,x)
2564  06d0 a131          	cp	a,#49
2565  06d2 260f          	jrne	L337
2568  06d4 4b08          	push	#8
2569  06d6 ae500a        	ldw	x,#20490
2570  06d9 cd0000        	call	_GPIO_WriteHigh
2572  06dc 84            	pop	a
2575  06dd 3531002b      	mov	_relay_state+4,#49
2577  06e1 2033          	jra	L117
2578  06e3               L337:
2579                     ; 466                                     else { GPIO_WriteLow(GPIOC,GPIO_PIN_3); relay_state[4]='0'; }
2581  06e3 4b08          	push	#8
2582  06e5 ae500a        	ldw	x,#20490
2583  06e8 cd0000        	call	_GPIO_WriteLow
2585  06eb 84            	pop	a
2588  06ec 3530002b      	mov	_relay_state+4,#48
2589  06f0 2024          	jra	L117
2590  06f2               L705:
2591                     ; 469                                 case '6':
2591                     ; 470                                     if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOC,GPIO_PIN_4); relay_state[5]='1'; }
2593  06f2 1e33          	ldw	x,(OFST-1,sp)
2594  06f4 e603          	ld	a,(_rxbuf+3,x)
2595  06f6 a131          	cp	a,#49
2596  06f8 260f          	jrne	L737
2599  06fa 4b10          	push	#16
2600  06fc ae500a        	ldw	x,#20490
2601  06ff cd0000        	call	_GPIO_WriteHigh
2603  0702 84            	pop	a
2606  0703 3531002c      	mov	_relay_state+5,#49
2608  0707 200d          	jra	L117
2609  0709               L737:
2610                     ; 471                                     else { GPIO_WriteLow(GPIOC,GPIO_PIN_4); relay_state[5]='0'; }
2612  0709 4b10          	push	#16
2613  070b ae500a        	ldw	x,#20490
2614  070e cd0000        	call	_GPIO_WriteLow
2616  0711 84            	pop	a
2619  0712 3530002c      	mov	_relay_state+5,#48
2620  0716               L117:
2621                     ; 474                             idx += 4;
2623  0716 1e33          	ldw	x,(OFST-1,sp)
2624  0718 1c0004        	addw	x,#4
2625  071b 1f33          	ldw	(OFST-1,sp),x
2628  071d 2007          	jra	L376
2629  071f               L507:
2630                     ; 478                             idx += 1;   /* resync on unexpected byte instead of losing the rest */
2632  071f 1e33          	ldw	x,(OFST-1,sp)
2633  0721 1c0001        	addw	x,#1
2634  0724 1f33          	ldw	(OFST-1,sp),x
2636  0726               L376:
2637                     ; 421                     while((idx + 4) <= (uint16_t)rlen)
2639  0726 1e33          	ldw	x,(OFST-1,sp)
2640  0728 1c0004        	addw	x,#4
2641  072b 1331          	cpw	x,(OFST-3,sp)
2642  072d 2203          	jrugt	L061
2643  072f cc059d        	jp	L176
2644  0732               L061:
2645                     ; 481                     if(ip_changed) break; /* socket just got closed under us - restart clean next pass */
2647  0732 0d0a          	tnz	(OFST-42,sp)
2648  0734 2703          	jreq	L261
2649  0736 cc08b7        	jp	L346
2650  0739               L261:
2653  0739               L756:
2654                     ; 489             raw_state[0]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_2)==RESET)?'1':'0';
2656  0739 4b04          	push	#4
2657  073b ae500f        	ldw	x,#20495
2658  073e cd0000        	call	_GPIO_ReadInputPin
2660  0741 5b01          	addw	sp,#1
2661  0743 4d            	tnz	a
2662  0744 2604          	jrne	L401
2663  0746 a631          	ld	a,#49
2664  0748 2002          	jra	L601
2665  074a               L401:
2666  074a a630          	ld	a,#48
2667  074c               L601:
2668  074c 6b2b          	ld	(OFST-9,sp),a
2670                     ; 490             raw_state[1]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_3)==RESET)?'1':'0';
2672  074e 4b08          	push	#8
2673  0750 ae500f        	ldw	x,#20495
2674  0753 cd0000        	call	_GPIO_ReadInputPin
2676  0756 5b01          	addw	sp,#1
2677  0758 4d            	tnz	a
2678  0759 2604          	jrne	L011
2679  075b a631          	ld	a,#49
2680  075d 2002          	jra	L211
2681  075f               L011:
2682  075f a630          	ld	a,#48
2683  0761               L211:
2684  0761 6b2c          	ld	(OFST-8,sp),a
2686                     ; 491             raw_state[2]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_4)==RESET)?'1':'0';
2688  0763 4b10          	push	#16
2689  0765 ae500f        	ldw	x,#20495
2690  0768 cd0000        	call	_GPIO_ReadInputPin
2692  076b 5b01          	addw	sp,#1
2693  076d 4d            	tnz	a
2694  076e 2604          	jrne	L411
2695  0770 a631          	ld	a,#49
2696  0772 2002          	jra	L611
2697  0774               L411:
2698  0774 a630          	ld	a,#48
2699  0776               L611:
2700  0776 6b2d          	ld	(OFST-7,sp),a
2702                     ; 492             raw_state[3]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_7)==RESET)?'1':'0';
2704  0778 4b80          	push	#128
2705  077a ae500f        	ldw	x,#20495
2706  077d cd0000        	call	_GPIO_ReadInputPin
2708  0780 5b01          	addw	sp,#1
2709  0782 4d            	tnz	a
2710  0783 2604          	jrne	L021
2711  0785 a631          	ld	a,#49
2712  0787 2002          	jra	L221
2713  0789               L021:
2714  0789 a630          	ld	a,#48
2715  078b               L221:
2716  078b 6b2e          	ld	(OFST-6,sp),a
2718                     ; 494             if(raw_state[0]==last_raw[0] && raw_state[1]==last_raw[1] &&
2718                     ; 495                raw_state[2]==last_raw[2] && raw_state[3]==last_raw[3])
2720  078d 7b2b          	ld	a,(OFST-9,sp)
2721  078f 111f          	cp	a,(OFST-21,sp)
2722  0791 2622          	jrne	L747
2724  0793 7b2c          	ld	a,(OFST-8,sp)
2725  0795 1120          	cp	a,(OFST-20,sp)
2726  0797 261c          	jrne	L747
2728  0799 7b2d          	ld	a,(OFST-7,sp)
2729  079b 1121          	cp	a,(OFST-19,sp)
2730  079d 2616          	jrne	L747
2732  079f 7b2e          	ld	a,(OFST-6,sp)
2733  07a1 1122          	cp	a,(OFST-18,sp)
2734  07a3 2610          	jrne	L747
2735                     ; 497                 curr_state[0]=raw_state[0];
2737  07a5 7b2b          	ld	a,(OFST-9,sp)
2738  07a7 6b27          	ld	(OFST-13,sp),a
2740                     ; 498                 curr_state[1]=raw_state[1];
2742  07a9 7b2c          	ld	a,(OFST-8,sp)
2743  07ab 6b28          	ld	(OFST-12,sp),a
2745                     ; 499                 curr_state[2]=raw_state[2];
2747  07ad 7b2d          	ld	a,(OFST-7,sp)
2748  07af 6b29          	ld	(OFST-11,sp),a
2750                     ; 500                 curr_state[3]=raw_state[3];
2752  07b1 7b2e          	ld	a,(OFST-6,sp)
2753  07b3 6b2a          	ld	(OFST-10,sp),a
2755  07b5               L747:
2756                     ; 502             last_raw[0]=raw_state[0];
2758  07b5 7b2b          	ld	a,(OFST-9,sp)
2759  07b7 6b1f          	ld	(OFST-21,sp),a
2761                     ; 503             last_raw[1]=raw_state[1];
2763  07b9 7b2c          	ld	a,(OFST-8,sp)
2764  07bb 6b20          	ld	(OFST-20,sp),a
2766                     ; 504             last_raw[2]=raw_state[2];
2768  07bd 7b2d          	ld	a,(OFST-7,sp)
2769  07bf 6b21          	ld	(OFST-19,sp),a
2771                     ; 505             last_raw[3]=raw_state[3];
2773  07c1 7b2e          	ld	a,(OFST-6,sp)
2774  07c3 6b22          	ld	(OFST-18,sp),a
2776                     ; 507             changed =
2776                     ; 508                 (curr_state[0]!=prev_state[0]) ||
2776                     ; 509                 (curr_state[1]!=prev_state[1]) ||
2776                     ; 510                 (curr_state[2]!=prev_state[2]) ||
2776                     ; 511                 (curr_state[3]!=prev_state[3]);
2778  07c5 7b27          	ld	a,(OFST-13,sp)
2779  07c7 1123          	cp	a,(OFST-17,sp)
2780  07c9 2612          	jrne	L621
2781  07cb 7b28          	ld	a,(OFST-12,sp)
2782  07cd 1124          	cp	a,(OFST-16,sp)
2783  07cf 260c          	jrne	L621
2784  07d1 7b29          	ld	a,(OFST-11,sp)
2785  07d3 1125          	cp	a,(OFST-15,sp)
2786  07d5 2606          	jrne	L621
2787  07d7 7b2a          	ld	a,(OFST-10,sp)
2788  07d9 1126          	cp	a,(OFST-14,sp)
2789  07db 2704          	jreq	L421
2790  07dd               L621:
2791  07dd a601          	ld	a,#1
2792  07df 2001          	jra	L031
2793  07e1               L421:
2794  07e1 4f            	clr	a
2795  07e2               L031:
2796  07e2 6b0a          	ld	(OFST-42,sp),a
2798                     ; 514             send_timer++;
2800  07e4 1e05          	ldw	x,(OFST-47,sp)
2801  07e6 1c0001        	addw	x,#1
2802  07e9 1f05          	ldw	(OFST-47,sp),x
2804                     ; 516             if(send_timer >= 30)   // ~300ms (10ms loop delay below)
2806  07eb 1e05          	ldw	x,(OFST-47,sp)
2807  07ed a3001e        	cpw	x,#30
2808  07f0 2555          	jrult	L157
2809                     ; 518                 send_timer = 0;
2811  07f2 5f            	clrw	x
2812  07f3 1f05          	ldw	(OFST-47,sp),x
2814                     ; 520                 build_status_frame(txbuf, curr_state);
2816  07f5 96            	ldw	x,sp
2817  07f6 1c0027        	addw	x,#OFST-13
2818  07f9 89            	pushw	x
2819  07fa 96            	ldw	x,sp
2820  07fb 1c000d        	addw	x,#OFST-39
2821  07fe cd00f2        	call	_build_status_frame
2823  0801 85            	popw	x
2824                     ; 522                 if(getSn_TX_FSR(SOCK_TCPS) >= STATUS_LEN)
2826  0802 4f            	clr	a
2827  0803 cd0000        	call	_getSn_TX_FSR
2829  0806 a30014        	cpw	x,#20
2830  0809 253c          	jrult	L157
2831                     ; 524                     slen = send(SOCK_TCPS, txbuf, STATUS_LEN);
2833  080b ae0014        	ldw	x,#20
2834  080e 89            	pushw	x
2835  080f 96            	ldw	x,sp
2836  0810 1c000d        	addw	x,#OFST-39
2837  0813 89            	pushw	x
2838  0814 4f            	clr	a
2839  0815 cd0000        	call	_send
2841  0818 5b04          	addw	sp,#4
2842  081a 96            	ldw	x,sp
2843  081b 1c002f        	addw	x,#OFST-5
2844  081e cd0000        	call	c_rtol
2847                     ; 525                     if(slen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
2849  0821 96            	ldw	x,sp
2850  0822 1c002f        	addw	x,#OFST-5
2851  0825 cd0000        	call	c_ltor
2853  0828 ae0014        	ldw	x,#L001
2854  082b cd0000        	call	c_lcmp
2856  082e 2607          	jrne	L557
2859  0830 cd026d        	call	_wizchip_recover
2863  0833 acb708b7      	jpf	L346
2864  0837               L557:
2865                     ; 526                     else if(slen <= 0) { disconnect(SOCK_TCPS); break; }
2867  0837 9c            	rvf
2868  0838 96            	ldw	x,sp
2869  0839 1c002f        	addw	x,#OFST-5
2870  083c cd0000        	call	c_lzmp
2872  083f 2c06          	jrsgt	L157
2875  0841 4f            	clr	a
2876  0842 cd0000        	call	_disconnect
2880  0845 2070          	jra	L346
2881  0847               L157:
2882                     ; 533             if(changed)
2884  0847 0d0a          	tnz	(OFST-42,sp)
2885  0849 276c          	jreq	L346
2886                     ; 535                 build_status_frame(txbuf, curr_state);
2888  084b 96            	ldw	x,sp
2889  084c 1c0027        	addw	x,#OFST-13
2890  084f 89            	pushw	x
2891  0850 96            	ldw	x,sp
2892  0851 1c000d        	addw	x,#OFST-39
2893  0854 cd00f2        	call	_build_status_frame
2895  0857 85            	popw	x
2896                     ; 537                 if(getSn_TX_FSR(SOCK_TCPS) >= STATUS_LEN)
2898  0858 4f            	clr	a
2899  0859 cd0000        	call	_getSn_TX_FSR
2901  085c a30014        	cpw	x,#20
2902  085f 2556          	jrult	L346
2903                     ; 539                     slen = send(SOCK_TCPS, txbuf, STATUS_LEN);
2905  0861 ae0014        	ldw	x,#20
2906  0864 89            	pushw	x
2907  0865 96            	ldw	x,sp
2908  0866 1c000d        	addw	x,#OFST-39
2909  0869 89            	pushw	x
2910  086a 4f            	clr	a
2911  086b cd0000        	call	_send
2913  086e 5b04          	addw	sp,#4
2914  0870 96            	ldw	x,sp
2915  0871 1c002f        	addw	x,#OFST-5
2916  0874 cd0000        	call	c_rtol
2919                     ; 540                     if(slen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
2921  0877 96            	ldw	x,sp
2922  0878 1c002f        	addw	x,#OFST-5
2923  087b cd0000        	call	c_ltor
2925  087e ae0014        	ldw	x,#L001
2926  0881 cd0000        	call	c_lcmp
2928  0884 2605          	jrne	L767
2931  0886 cd026d        	call	_wizchip_recover
2935  0889 202c          	jra	L346
2936  088b               L767:
2937                     ; 541                     else if(slen <= 0) { disconnect(SOCK_TCPS); break; }
2939  088b 9c            	rvf
2940  088c 96            	ldw	x,sp
2941  088d 1c002f        	addw	x,#OFST-5
2942  0890 cd0000        	call	c_lzmp
2944  0893 2c06          	jrsgt	L177
2947  0895 4f            	clr	a
2948  0896 cd0000        	call	_disconnect
2952  0899 201c          	jra	L346
2953  089b               L177:
2954                     ; 543                     prev_state[0]=curr_state[0];
2956  089b 7b27          	ld	a,(OFST-13,sp)
2957  089d 6b23          	ld	(OFST-17,sp),a
2959                     ; 544                     prev_state[1]=curr_state[1];
2961  089f 7b28          	ld	a,(OFST-12,sp)
2962  08a1 6b24          	ld	(OFST-16,sp),a
2964                     ; 545                     prev_state[2]=curr_state[2];
2966  08a3 7b29          	ld	a,(OFST-11,sp)
2967  08a5 6b25          	ld	(OFST-15,sp),a
2969                     ; 546                     prev_state[3]=curr_state[3];
2971  08a7 7b2a          	ld	a,(OFST-10,sp)
2972  08a9 6b26          	ld	(OFST-14,sp),a
2974  08ab 200a          	jra	L346
2975  08ad               L115:
2976                     ; 553         case SOCK_CLOSE_WAIT:
2976                     ; 554             disconnect(SOCK_TCPS);
2978  08ad 4f            	clr	a
2979  08ae cd0000        	call	_disconnect
2981                     ; 555             break;
2983  08b1 2004          	jra	L346
2984  08b3               L315:
2985                     ; 557         case SOCK_FIN_WAIT:
2985                     ; 558         case SOCK_CLOSING:
2985                     ; 559         case SOCK_TIME_WAIT:
2985                     ; 560         case SOCK_LAST_ACK:
2985                     ; 561             close(SOCK_TCPS);
2987  08b3 4f            	clr	a
2988  08b4 cd0000        	call	_close
2990                     ; 562             break;
2992  08b7               L515:
2993                     ; 564         default:
2993                     ; 565             break;
2995  08b7               L346:
2996                     ; 572         delay_ms(10);
2998  08b7 ae000a        	ldw	x,#10
2999  08ba cd016d        	call	_delay_ms
3002  08bd accb03cb      	jpf	L526
3154                     	xdef	_main
3155                     	xdef	_boot_relay_indicator
3156                     	xdef	_GPIO_Config
3157                     	xdef	_IWDG_Config
3158                     	xdef	_wizchip_recover
3159                     	xdef	_W5500_Init
3160                     	xdef	_W5500_Reset
3161                     	xdef	_SPI_Config
3162                     	xdef	_spi_readbyte
3163                     	xdef	_spi_writebyte
3164                     	xdef	_wizchip_deselect
3165                     	xdef	_wizchip_select
3166                     	xdef	_delay_ms
3167                     	xdef	_build_status_frame
3168                     	xdef	_relay_state
3169                     	xdef	_parse_ip
3170                     	xdef	_apply_default_ip
3171                     	xdef	_load_ip_from_eeprom
3172                     	xdef	_save_ip_to_eeprom
3173                     	xdef	_ee_wait_done
3174                     	xdef	_ee_unlock
3175                     	xdef	_netinfo
3176                     	switch	.ubsct
3177  0000               _rxbuf:
3178  0000 000000000000  	ds.b	32
3179                     	xdef	_rxbuf
3180                     	xdef	_rxsize
3181                     	xdef	_txsize
3182                     	xref	_recv
3183                     	xref	_send
3184                     	xref	_disconnect
3185                     	xref	_listen
3186                     	xref	_close
3187                     	xref	_socket
3188                     	xref	_wizchip_setnetinfo
3189                     	xref	_wizchip_init
3190                     	xref	_reg_wizchip_spi_cbfunc
3191                     	xref	_reg_wizchip_cs_cbfunc
3192                     	xref	_getSn_RX_RSR
3193                     	xref	_getSn_TX_FSR
3194                     	xref	_WIZCHIP_WRITE
3195                     	xref	_WIZCHIP_READ
3196                     	xref	_CLK_HSIPrescalerConfig
3197                     	xref	_SPI_GetFlagStatus
3198                     	xref	_SPI_ReceiveData
3199                     	xref	_SPI_SendData
3200                     	xref	_SPI_Cmd
3201                     	xref	_SPI_Init
3202                     	xref	_SPI_DeInit
3203                     	xref	_GPIO_ReadInputPin
3204                     	xref	_GPIO_WriteLow
3205                     	xref	_GPIO_WriteHigh
3206                     	xref	_GPIO_Init
3207                     	xref.b	c_x
3227                     	xref	c_lzmp
3228                     	xref	c_ltor
3229                     	xref	c_rtol
3230                     	xref	c_lcmp
3231                     	xref	c_uitolx
3232                     	xref	c_xymov
3233                     	end
