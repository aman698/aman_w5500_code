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
 638                     ; 142 void delay_ms(uint16_t ms)
 638                     ; 143 {
 639                     	switch	.text
 640  00f2               _delay_ms:
 642  00f2 89            	pushw	x
 643  00f3 5204          	subw	sp,#4
 644       00000004      OFST:	set	4
 647                     ; 146     for(i=0;i<ms;i++)
 649  00f5 5f            	clrw	x
 650  00f6 1f01          	ldw	(OFST-3,sp),x
 653  00f8 2018          	jra	L342
 654  00fa               L732:
 655                     ; 148         for(j=0;j<500;j++);
 657  00fa 5f            	clrw	x
 658  00fb 1f03          	ldw	(OFST-1,sp),x
 660  00fd               L742:
 664  00fd 1e03          	ldw	x,(OFST-1,sp)
 665  00ff 1c0001        	addw	x,#1
 666  0102 1f03          	ldw	(OFST-1,sp),x
 670  0104 1e03          	ldw	x,(OFST-1,sp)
 671  0106 a301f4        	cpw	x,#500
 672  0109 25f2          	jrult	L742
 673                     ; 146     for(i=0;i<ms;i++)
 675  010b 1e01          	ldw	x,(OFST-3,sp)
 676  010d 1c0001        	addw	x,#1
 677  0110 1f01          	ldw	(OFST-3,sp),x
 679  0112               L342:
 682  0112 1e01          	ldw	x,(OFST-3,sp)
 683  0114 1305          	cpw	x,(OFST+1,sp)
 684  0116 25e2          	jrult	L732
 685                     ; 150 }
 688  0118 5b06          	addw	sp,#6
 689  011a 81            	ret
 713                     ; 153 void wizchip_select(void)
 713                     ; 154 {
 714                     	switch	.text
 715  011b               _wizchip_select:
 719                     ; 155     GPIO_WriteLow(W5500_CS_PORT,W5500_CS_PIN);
 721  011b 4b08          	push	#8
 722  011d ae5000        	ldw	x,#20480
 723  0120 cd0000        	call	_GPIO_WriteLow
 725  0123 84            	pop	a
 726                     ; 156 }
 729  0124 81            	ret
 753                     ; 158 void wizchip_deselect(void)
 753                     ; 159 {
 754                     	switch	.text
 755  0125               _wizchip_deselect:
 759                     ; 160     GPIO_WriteHigh(W5500_CS_PORT,W5500_CS_PIN);
 761  0125 4b08          	push	#8
 762  0127 ae5000        	ldw	x,#20480
 763  012a cd0000        	call	_GPIO_WriteHigh
 765  012d 84            	pop	a
 766                     ; 161 }
 769  012e 81            	ret
 806                     ; 164 void spi_writebyte(uint8_t wb)
 806                     ; 165 {
 807                     	switch	.text
 808  012f               _spi_writebyte:
 812                     ; 166     SPI_SendData(wb);
 814  012f cd0000        	call	_SPI_SendData
 817  0132               L513:
 818                     ; 168     while(SPI_GetFlagStatus(SPI_FLAG_TXE)==RESET);
 820  0132 a602          	ld	a,#2
 821  0134 cd0000        	call	_SPI_GetFlagStatus
 823  0137 4d            	tnz	a
 824  0138 27f8          	jreq	L513
 826  013a               L323:
 827                     ; 170     while(SPI_GetFlagStatus(SPI_FLAG_RXNE)==RESET);
 829  013a a601          	ld	a,#1
 830  013c cd0000        	call	_SPI_GetFlagStatus
 832  013f 4d            	tnz	a
 833  0140 27f8          	jreq	L323
 834                     ; 172     SPI_ReceiveData();
 836  0142 cd0000        	call	_SPI_ReceiveData
 838                     ; 173 }
 841  0145 81            	ret
 867                     ; 175 uint8_t spi_readbyte(void)
 867                     ; 176 {
 868                     	switch	.text
 869  0146               _spi_readbyte:
 873                     ; 177     SPI_SendData(0xFF);
 875  0146 a6ff          	ld	a,#255
 876  0148 cd0000        	call	_SPI_SendData
 879  014b               L143:
 880                     ; 179     while(SPI_GetFlagStatus(SPI_FLAG_RXNE)==RESET);
 882  014b a601          	ld	a,#1
 883  014d cd0000        	call	_SPI_GetFlagStatus
 885  0150 4d            	tnz	a
 886  0151 27f8          	jreq	L143
 887                     ; 181     return SPI_ReceiveData();
 889  0153 cd0000        	call	_SPI_ReceiveData
 893  0156 81            	ret
 920                     ; 185 void SPI_Config(void)
 920                     ; 186 {
 921                     	switch	.text
 922  0157               _SPI_Config:
 926                     ; 187     GPIO_Init(GPIOC,GPIO_PIN_5,GPIO_MODE_OUT_PP_HIGH_FAST);
 928  0157 4bf0          	push	#240
 929  0159 4b20          	push	#32
 930  015b ae500a        	ldw	x,#20490
 931  015e cd0000        	call	_GPIO_Init
 933  0161 85            	popw	x
 934                     ; 188     GPIO_Init(GPIOC,GPIO_PIN_6,GPIO_MODE_OUT_PP_HIGH_FAST);
 936  0162 4bf0          	push	#240
 937  0164 4b40          	push	#64
 938  0166 ae500a        	ldw	x,#20490
 939  0169 cd0000        	call	_GPIO_Init
 941  016c 85            	popw	x
 942                     ; 189     GPIO_Init(GPIOC,GPIO_PIN_7,GPIO_MODE_IN_FL_NO_IT);
 944  016d 4b00          	push	#0
 945  016f 4b80          	push	#128
 946  0171 ae500a        	ldw	x,#20490
 947  0174 cd0000        	call	_GPIO_Init
 949  0177 85            	popw	x
 950                     ; 191     GPIO_Init(W5500_CS_PORT,W5500_CS_PIN,GPIO_MODE_OUT_PP_HIGH_FAST);
 952  0178 4bf0          	push	#240
 953  017a 4b08          	push	#8
 954  017c ae5000        	ldw	x,#20480
 955  017f cd0000        	call	_GPIO_Init
 957  0182 85            	popw	x
 958                     ; 193     SPI_DeInit();
 960  0183 cd0000        	call	_SPI_DeInit
 962                     ; 195     SPI_Init(
 962                     ; 196         SPI_FIRSTBIT_MSB,
 962                     ; 197         SPI_BAUDRATEPRESCALER_4,
 962                     ; 198         SPI_MODE_MASTER,
 962                     ; 199         SPI_CLOCKPOLARITY_LOW,
 962                     ; 200         SPI_CLOCKPHASE_1EDGE,
 962                     ; 201         SPI_DATADIRECTION_2LINES_FULLDUPLEX,
 962                     ; 202         SPI_NSS_SOFT,
 962                     ; 203         0x07);
 964  0186 4b07          	push	#7
 965  0188 4b02          	push	#2
 966  018a 4b00          	push	#0
 967  018c 4b00          	push	#0
 968  018e 4b00          	push	#0
 969  0190 4b04          	push	#4
 970  0192 ae0008        	ldw	x,#8
 971  0195 cd0000        	call	_SPI_Init
 973  0198 5b06          	addw	sp,#6
 974                     ; 205     SPI_Cmd(ENABLE);
 976  019a a601          	ld	a,#1
 977  019c cd0000        	call	_SPI_Cmd
 979                     ; 206 }
 982  019f 81            	ret
1009                     ; 209 void W5500_Reset(void)
1009                     ; 210 {
1010                     	switch	.text
1011  01a0               _W5500_Reset:
1015                     ; 211     GPIO_Init(W5500_RST_PORT,
1015                     ; 212               W5500_RST_PIN,
1015                     ; 213               GPIO_MODE_OUT_PP_HIGH_FAST);
1017  01a0 4bf0          	push	#240
1018  01a2 4b20          	push	#32
1019  01a4 ae5014        	ldw	x,#20500
1020  01a7 cd0000        	call	_GPIO_Init
1022  01aa 85            	popw	x
1023                     ; 215     GPIO_WriteLow(W5500_RST_PORT,W5500_RST_PIN);
1025  01ab 4b20          	push	#32
1026  01ad ae5014        	ldw	x,#20500
1027  01b0 cd0000        	call	_GPIO_WriteLow
1029  01b3 84            	pop	a
1030                     ; 217     delay_ms(50);
1032  01b4 ae0032        	ldw	x,#50
1033  01b7 cd00f2        	call	_delay_ms
1035                     ; 219     GPIO_WriteHigh(W5500_RST_PORT,W5500_RST_PIN);
1037  01ba 4b20          	push	#32
1038  01bc ae5014        	ldw	x,#20500
1039  01bf cd0000        	call	_GPIO_WriteHigh
1041  01c2 84            	pop	a
1042                     ; 221     delay_ms(200);
1044  01c3 ae00c8        	ldw	x,#200
1045  01c6 cd00f2        	call	_delay_ms
1047                     ; 222 }
1050  01c9 81            	ret
1088                     ; 225 void W5500_Init(void)
1088                     ; 226 {
1089                     	switch	.text
1090  01ca               _W5500_Init:
1094                     ; 227     reg_wizchip_cs_cbfunc(wizchip_select,wizchip_deselect);
1096  01ca ae0125        	ldw	x,#_wizchip_deselect
1097  01cd 89            	pushw	x
1098  01ce ae011b        	ldw	x,#_wizchip_select
1099  01d1 cd0000        	call	_reg_wizchip_cs_cbfunc
1101  01d4 85            	popw	x
1102                     ; 229     reg_wizchip_spi_cbfunc(spi_readbyte,
1102                     ; 230                            spi_writebyte);
1104  01d5 ae012f        	ldw	x,#_spi_writebyte
1105  01d8 89            	pushw	x
1106  01d9 ae0146        	ldw	x,#_spi_readbyte
1107  01dc cd0000        	call	_reg_wizchip_spi_cbfunc
1109  01df 85            	popw	x
1110                     ; 232     wizchip_init(txsize,rxsize);
1112  01e0 ae0008        	ldw	x,#_rxsize
1113  01e3 89            	pushw	x
1114  01e4 ae0000        	ldw	x,#_txsize
1115  01e7 cd0000        	call	_wizchip_init
1117  01ea 85            	popw	x
1118                     ; 234     wizchip_setnetinfo(&netinfo);
1120  01eb ae0010        	ldw	x,#_netinfo
1121  01ee cd0000        	call	_wizchip_setnetinfo
1123                     ; 235 }
1126  01f1 81            	ret
1152                     ; 241 void wizchip_recover(void)
1152                     ; 242 {
1153                     	switch	.text
1154  01f2               _wizchip_recover:
1158                     ; 243     close(SOCK_TCPS);
1160  01f2 4f            	clr	a
1161  01f3 cd0000        	call	_close
1163                     ; 244     W5500_Reset();
1165  01f6 ada8          	call	_W5500_Reset
1167                     ; 245     W5500_Init();
1169  01f8 add0          	call	_W5500_Init
1171                     ; 246 }
1174  01fa 81            	ret
1197                     ; 249 void IWDG_Config(void)
1197                     ; 250 {
1198                     	switch	.text
1199  01fb               _IWDG_Config:
1203                     ; 251     IWDG->KR  = 0xCC; /* start the independent watchdog */
1205  01fb 35cc50e0      	mov	20704,#204
1206                     ; 252     IWDG->KR  = 0x55; /* unlock PR/RLR */
1208  01ff 355550e0      	mov	20704,#85
1209                     ; 253     IWDG->PR  = 0x06; /* /256 prescaler */
1211  0203 350650e1      	mov	20705,#6
1212                     ; 254     IWDG->RLR = 0xFF; /* ~2s timeout: last-resort recovery if the loop ever truly wedges */
1214  0207 35ff50e2      	mov	20706,#255
1215                     ; 255 }
1218  020b 81            	ret
1242                     ; 256 void GPIO_Config(void)
1242                     ; 257 {
1243                     	switch	.text
1244  020c               _GPIO_Config:
1248                     ; 259     GPIO_Init(GPIOB, GPIO_PIN_3, GPIO_MODE_OUT_PP_LOW_FAST); // R1
1250  020c 4be0          	push	#224
1251  020e 4b08          	push	#8
1252  0210 ae5005        	ldw	x,#20485
1253  0213 cd0000        	call	_GPIO_Init
1255  0216 85            	popw	x
1256                     ; 260     GPIO_Init(GPIOB, GPIO_PIN_2, GPIO_MODE_OUT_PP_LOW_FAST); // R2
1258  0217 4be0          	push	#224
1259  0219 4b04          	push	#4
1260  021b ae5005        	ldw	x,#20485
1261  021e cd0000        	call	_GPIO_Init
1263  0221 85            	popw	x
1264                     ; 261     GPIO_Init(GPIOB, GPIO_PIN_1, GPIO_MODE_OUT_PP_LOW_FAST); // R3
1266  0222 4be0          	push	#224
1267  0224 4b02          	push	#2
1268  0226 ae5005        	ldw	x,#20485
1269  0229 cd0000        	call	_GPIO_Init
1271  022c 85            	popw	x
1272                     ; 262     GPIO_Init(GPIOB, GPIO_PIN_0, GPIO_MODE_OUT_PP_LOW_FAST); // R4
1274  022d 4be0          	push	#224
1275  022f 4b01          	push	#1
1276  0231 ae5005        	ldw	x,#20485
1277  0234 cd0000        	call	_GPIO_Init
1279  0237 85            	popw	x
1280                     ; 263     GPIO_Init(GPIOC, GPIO_PIN_3, GPIO_MODE_OUT_PP_LOW_FAST); // R5
1282  0238 4be0          	push	#224
1283  023a 4b08          	push	#8
1284  023c ae500a        	ldw	x,#20490
1285  023f cd0000        	call	_GPIO_Init
1287  0242 85            	popw	x
1288                     ; 264     GPIO_Init(GPIOC, GPIO_PIN_4, GPIO_MODE_OUT_PP_LOW_FAST); // R6
1290  0243 4be0          	push	#224
1291  0245 4b10          	push	#16
1292  0247 ae500a        	ldw	x,#20490
1293  024a cd0000        	call	_GPIO_Init
1295  024d 85            	popw	x
1296                     ; 267     GPIO_Init(GPIOD, GPIO_PIN_2, GPIO_MODE_IN_PU_NO_IT); // DI1
1298  024e 4b40          	push	#64
1299  0250 4b04          	push	#4
1300  0252 ae500f        	ldw	x,#20495
1301  0255 cd0000        	call	_GPIO_Init
1303  0258 85            	popw	x
1304                     ; 268     GPIO_Init(GPIOD, GPIO_PIN_3, GPIO_MODE_IN_PU_NO_IT); // DI2
1306  0259 4b40          	push	#64
1307  025b 4b08          	push	#8
1308  025d ae500f        	ldw	x,#20495
1309  0260 cd0000        	call	_GPIO_Init
1311  0263 85            	popw	x
1312                     ; 269     GPIO_Init(GPIOD, GPIO_PIN_4, GPIO_MODE_IN_PU_NO_IT); // DI3
1314  0264 4b40          	push	#64
1315  0266 4b10          	push	#16
1316  0268 ae500f        	ldw	x,#20495
1317  026b cd0000        	call	_GPIO_Init
1319  026e 85            	popw	x
1320                     ; 270     GPIO_Init(GPIOD, GPIO_PIN_7, GPIO_MODE_IN_PU_NO_IT); // DI4
1322  026f 4b40          	push	#64
1323  0271 4b80          	push	#128
1324  0273 ae500f        	ldw	x,#20495
1325  0276 cd0000        	call	_GPIO_Init
1327  0279 85            	popw	x
1328                     ; 273     GPIO_Init(HARDRST_PORT, HARDRST_PIN, GPIO_MODE_IN_PU_NO_IT);
1330  027a 4b40          	push	#64
1331  027c 4b80          	push	#128
1332  027e ae5005        	ldw	x,#20485
1333  0281 cd0000        	call	_GPIO_Init
1335  0284 85            	popw	x
1336                     ; 274 }
1339  0285 81            	ret
1342                     .const:	section	.text
1343  0000               L524_curr_state:
1344  0000 30            	dc.b	48
1345  0001 30            	dc.b	48
1346  0002 30            	dc.b	48
1347  0003 30            	dc.b	48
1348  0004               L724_prev_state:
1349  0004 30            	dc.b	48
1350  0005 30            	dc.b	48
1351  0006 30            	dc.b	48
1352  0007 30            	dc.b	48
1353  0008               L134_raw_state:
1354  0008 30            	dc.b	48
1355  0009 30            	dc.b	48
1356  000a 30            	dc.b	48
1357  000b 30            	dc.b	48
1358  000c               L334_last_raw:
1359  000c 30            	dc.b	48
1360  000d 30            	dc.b	48
1361  000e 30            	dc.b	48
1362  000f 30            	dc.b	48
1554                     	switch	.const
1555  0010               L25:
1556  0010 0000ea60      	dc.l	60000
1557  0014               L47:
1558  0014 fffffff3      	dc.l	-13
1559                     ; 275 void main(void)
1559                     ; 276 {
1560                     	switch	.text
1561  0286               _main:
1563  0286 5226          	subw	sp,#38
1564       00000026      OFST:	set	38
1567                     ; 280     uint8_t curr_state[4] = {'0','0','0','0'};
1569  0288 96            	ldw	x,sp
1570  0289 1c001b        	addw	x,#OFST-11
1571  028c 90ae0000      	ldw	y,#L524_curr_state
1572  0290 a604          	ld	a,#4
1573  0292 cd0000        	call	c_xymov
1575                     ; 281     uint8_t prev_state[4] = {'0','0','0','0'};
1577  0295 96            	ldw	x,sp
1578  0296 1c000f        	addw	x,#OFST-23
1579  0299 90ae0004      	ldw	y,#L724_prev_state
1580  029d a604          	ld	a,#4
1581  029f cd0000        	call	c_xymov
1583                     ; 282     uint8_t raw_state[4]  = {'0','0','0','0'};
1585  02a2 96            	ldw	x,sp
1586  02a3 1c0013        	addw	x,#OFST-19
1587  02a6 90ae0008      	ldw	y,#L134_raw_state
1588  02aa a604          	ld	a,#4
1589  02ac cd0000        	call	c_xymov
1591                     ; 283     uint8_t last_raw[4]   = {'0','0','0','0'};
1593  02af 96            	ldw	x,sp
1594  02b0 1c000b        	addw	x,#OFST-27
1595  02b3 90ae000c      	ldw	y,#L334_last_raw
1596  02b7 a604          	ld	a,#4
1597  02b9 cd0000        	call	c_xymov
1599                     ; 288     uint16_t send_timer = 0;
1601  02bc 5f            	clrw	x
1602  02bd 1f05          	ldw	(OFST-33,sp),x
1604                     ; 290     uint16_t rst_btn_counter = 0;
1606  02bf 5f            	clrw	x
1607  02c0 1f08          	ldw	(OFST-30,sp),x
1609                     ; 291     uint8_t  rst_btn_fired = 0;
1611  02c2 0f07          	clr	(OFST-31,sp)
1613                     ; 293     CLK_HSIPrescalerConfig(CLK_PRESCALER_HSIDIV1);
1615  02c4 4f            	clr	a
1616  02c5 cd0000        	call	_CLK_HSIPrescalerConfig
1618                     ; 295     SPI_Config();
1620  02c8 cd0157        	call	_SPI_Config
1622                     ; 296     GPIO_Config();
1624  02cb cd020c        	call	_GPIO_Config
1626                     ; 297     IWDG_Config();
1628  02ce cd01fb        	call	_IWDG_Config
1630                     ; 299     load_ip_from_eeprom();
1632  02d1 cd0046        	call	_load_ip_from_eeprom
1634                     ; 301     W5500_Reset();
1636  02d4 cd01a0        	call	_W5500_Reset
1638                     ; 302     W5500_Init();
1640  02d7 cd01ca        	call	_W5500_Init
1642  02da               L375:
1643                     ; 306         IWDG->KR = 0xAA;   /* refresh: proves the loop is still alive */
1645  02da 35aa50e0      	mov	20704,#170
1646                     ; 310         if(GPIO_ReadInputPin(HARDRST_PORT, HARDRST_PIN) == RESET)
1648  02de 4b80          	push	#128
1649  02e0 ae5005        	ldw	x,#20485
1650  02e3 cd0000        	call	_GPIO_ReadInputPin
1652  02e6 5b01          	addw	sp,#1
1653  02e8 4d            	tnz	a
1654  02e9 2639          	jrne	L775
1655                     ; 312             if(rst_btn_counter < 60000) rst_btn_counter++;
1657  02eb 9c            	rvf
1658  02ec 1e08          	ldw	x,(OFST-30,sp)
1659  02ee cd0000        	call	c_uitolx
1661  02f1 ae0010        	ldw	x,#L25
1662  02f4 cd0000        	call	c_lcmp
1664  02f7 2e07          	jrsge	L106
1667  02f9 1e08          	ldw	x,(OFST-30,sp)
1668  02fb 1c0001        	addw	x,#1
1669  02fe 1f08          	ldw	(OFST-30,sp),x
1671  0300               L106:
1672                     ; 313             if(!rst_btn_fired && rst_btn_counter >= 250)
1674  0300 0d07          	tnz	(OFST-31,sp)
1675  0302 2625          	jrne	L506
1677  0304 1e08          	ldw	x,(OFST-30,sp)
1678  0306 a300fa        	cpw	x,#250
1679  0309 251e          	jrult	L506
1680                     ; 315                 rst_btn_fired = 1;
1682  030b a601          	ld	a,#1
1683  030d 6b07          	ld	(OFST-31,sp),a
1685                     ; 316                 apply_default_ip();
1687  030f cd0062        	call	_apply_default_ip
1689                     ; 317                 save_ip_to_eeprom(netinfo.ip);
1691  0312 ae0016        	ldw	x,#_netinfo+6
1692  0315 cd0018        	call	_save_ip_to_eeprom
1694                     ; 318                 close(SOCK_TCPS);
1696  0318 4f            	clr	a
1697  0319 cd0000        	call	_close
1699                     ; 319                 wizchip_setnetinfo(&netinfo);
1701  031c ae0010        	ldw	x,#_netinfo
1702  031f cd0000        	call	_wizchip_setnetinfo
1704  0322 2005          	jra	L506
1705  0324               L775:
1706                     ; 324             rst_btn_counter = 0;
1708  0324 5f            	clrw	x
1709  0325 1f08          	ldw	(OFST-30,sp),x
1711                     ; 325             rst_btn_fired = 0;
1713  0327 0f07          	clr	(OFST-31,sp)
1715  0329               L506:
1716                     ; 328         switch(getSn_SR(SOCK_TCPS))
1718  0329 ae0308        	ldw	x,#776
1719  032c 89            	pushw	x
1720  032d ae0000        	ldw	x,#0
1721  0330 89            	pushw	x
1722  0331 cd0000        	call	_WIZCHIP_READ
1724  0334 5b04          	addw	sp,#4
1726                     ; 538         default:
1726                     ; 539             break;
1727  0336 4d            	tnz	a
1728  0337 272b          	jreq	L534
1729  0339 a013          	sub	a,#19
1730  033b 2743          	jreq	L734
1731  033d a004          	sub	a,#4
1732  033f 2747          	jreq	L144
1733  0341 4a            	dec	a
1734  0342 2603          	jrne	L621
1735  0344 cc07c2        	jp	L164
1736  0347               L621:
1737  0347 a002          	sub	a,#2
1738  0349 2603          	jrne	L031
1739  034b cc07c2        	jp	L164
1740  034e               L031:
1741  034e 4a            	dec	a
1742  034f 2603          	jrne	L231
1743  0351 cc07c2        	jp	L164
1744  0354               L231:
1745  0354 4a            	dec	a
1746  0355 2603          	jrne	L431
1747  0357 cc07ba        	jp	L754
1748  035a               L431:
1749  035a 4a            	dec	a
1750  035b 2603          	jrne	L631
1751  035d cc07c2        	jp	L164
1752  0360               L631:
1753  0360 acda02da      	jpf	L375
1754  0364               L534:
1755                     ; 330         case SOCK_CLOSED:
1755                     ; 331             close(SOCK_TCPS);
1757  0364 4f            	clr	a
1758  0365 cd0000        	call	_close
1760                     ; 332             socket(SOCK_TCPS, Sn_MR_TCP, TCP_PORT, 0);
1762  0368 4b00          	push	#0
1763  036a ae1388        	ldw	x,#5000
1764  036d 89            	pushw	x
1765  036e ae0001        	ldw	x,#1
1766  0371 cd0000        	call	_socket
1768  0374 5b03          	addw	sp,#3
1769                     ; 333             delay_ms(100);
1771  0376 ae0064        	ldw	x,#100
1772  0379 cd00f2        	call	_delay_ms
1774                     ; 334             break;
1776  037c acda02da      	jpf	L375
1777  0380               L734:
1778                     ; 336         case SOCK_INIT:
1778                     ; 337             listen(SOCK_TCPS);
1780  0380 4f            	clr	a
1781  0381 cd0000        	call	_listen
1783                     ; 338             break;
1785  0384 acda02da      	jpf	L375
1786  0388               L144:
1787                     ; 340         case SOCK_ESTABLISHED:
1787                     ; 341 
1787                     ; 342             /* ✅ Connection event */
1787                     ; 343             if(getSn_IR(SOCK_TCPS) & Sn_IR_CON)
1789  0388 ae0208        	ldw	x,#520
1790  038b 89            	pushw	x
1791  038c ae0000        	ldw	x,#0
1792  038f 89            	pushw	x
1793  0390 cd0000        	call	_WIZCHIP_READ
1795  0393 5b04          	addw	sp,#4
1796  0395 a41f          	and	a,#31
1797  0397 a501          	bcp	a,#1
1798  0399 2603          	jrne	L041
1799  039b cc0460        	jp	L316
1800  039e               L041:
1801                     ; 345                 setSn_IR(SOCK_TCPS, Sn_IR_CON);
1803  039e 4b01          	push	#1
1804  03a0 ae0208        	ldw	x,#520
1805  03a3 89            	pushw	x
1806  03a4 ae0000        	ldw	x,#0
1807  03a7 89            	pushw	x
1808  03a8 cd0000        	call	_WIZCHIP_WRITE
1810  03ab 5b05          	addw	sp,#5
1811                     ; 347                 prev_state[0]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_2)==RESET)?'1':'0';
1813  03ad 4b04          	push	#4
1814  03af ae500f        	ldw	x,#20495
1815  03b2 cd0000        	call	_GPIO_ReadInputPin
1817  03b5 5b01          	addw	sp,#1
1818  03b7 4d            	tnz	a
1819  03b8 2604          	jrne	L45
1820  03ba a631          	ld	a,#49
1821  03bc 2002          	jra	L65
1822  03be               L45:
1823  03be a630          	ld	a,#48
1824  03c0               L65:
1825  03c0 6b0f          	ld	(OFST-23,sp),a
1827                     ; 348                 prev_state[1]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_3)==RESET)?'1':'0';
1829  03c2 4b08          	push	#8
1830  03c4 ae500f        	ldw	x,#20495
1831  03c7 cd0000        	call	_GPIO_ReadInputPin
1833  03ca 5b01          	addw	sp,#1
1834  03cc 4d            	tnz	a
1835  03cd 2604          	jrne	L06
1836  03cf a631          	ld	a,#49
1837  03d1 2002          	jra	L26
1838  03d3               L06:
1839  03d3 a630          	ld	a,#48
1840  03d5               L26:
1841  03d5 6b10          	ld	(OFST-22,sp),a
1843                     ; 349                 prev_state[2]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_4)==RESET)?'1':'0';
1845  03d7 4b10          	push	#16
1846  03d9 ae500f        	ldw	x,#20495
1847  03dc cd0000        	call	_GPIO_ReadInputPin
1849  03df 5b01          	addw	sp,#1
1850  03e1 4d            	tnz	a
1851  03e2 2604          	jrne	L46
1852  03e4 a631          	ld	a,#49
1853  03e6 2002          	jra	L66
1854  03e8               L46:
1855  03e8 a630          	ld	a,#48
1856  03ea               L66:
1857  03ea 6b11          	ld	(OFST-21,sp),a
1859                     ; 350                 prev_state[3]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_7)==RESET)?'1':'0';
1861  03ec 4b80          	push	#128
1862  03ee ae500f        	ldw	x,#20495
1863  03f1 cd0000        	call	_GPIO_ReadInputPin
1865  03f4 5b01          	addw	sp,#1
1866  03f6 4d            	tnz	a
1867  03f7 2604          	jrne	L07
1868  03f9 a631          	ld	a,#49
1869  03fb 2002          	jra	L27
1870  03fd               L07:
1871  03fd a630          	ld	a,#48
1872  03ff               L27:
1873  03ff 6b12          	ld	(OFST-20,sp),a
1875                     ; 352                 txbuf[0]=prev_state[0];
1877  0401 7b0f          	ld	a,(OFST-23,sp)
1878  0403 6b1f          	ld	(OFST-7,sp),a
1880                     ; 353                 txbuf[1]=prev_state[1];
1882  0405 7b10          	ld	a,(OFST-22,sp)
1883  0407 6b20          	ld	(OFST-6,sp),a
1885                     ; 354                 txbuf[2]=prev_state[2];
1887  0409 7b11          	ld	a,(OFST-21,sp)
1888  040b 6b21          	ld	(OFST-5,sp),a
1890                     ; 355                 txbuf[3]=prev_state[3];
1892  040d 7b12          	ld	a,(OFST-20,sp)
1893  040f 6b22          	ld	(OFST-4,sp),a
1895                     ; 356                 txbuf[4]='\r';
1897  0411 a60d          	ld	a,#13
1898  0413 6b23          	ld	(OFST-3,sp),a
1900                     ; 357                 txbuf[5]='\n';
1902  0415 a60a          	ld	a,#10
1903  0417 6b24          	ld	(OFST-2,sp),a
1905                     ; 359                 if(getSn_TX_FSR(SOCK_TCPS) >= 12)
1907  0419 4f            	clr	a
1908  041a cd0000        	call	_getSn_TX_FSR
1910  041d a3000c        	cpw	x,#12
1911  0420 253e          	jrult	L316
1912                     ; 361                     slen = send(SOCK_TCPS, txbuf, 6);
1914  0422 ae0006        	ldw	x,#6
1915  0425 89            	pushw	x
1916  0426 96            	ldw	x,sp
1917  0427 1c0021        	addw	x,#OFST-5
1918  042a 89            	pushw	x
1919  042b 4f            	clr	a
1920  042c cd0000        	call	_send
1922  042f 5b04          	addw	sp,#4
1923  0431 96            	ldw	x,sp
1924  0432 1c0017        	addw	x,#OFST-15
1925  0435 cd0000        	call	c_rtol
1928                     ; 362                     if(slen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
1930  0438 96            	ldw	x,sp
1931  0439 1c0017        	addw	x,#OFST-15
1932  043c cd0000        	call	c_ltor
1934  043f ae0014        	ldw	x,#L47
1935  0442 cd0000        	call	c_lcmp
1937  0445 2607          	jrne	L716
1940  0447 cd01f2        	call	_wizchip_recover
1944  044a acda02da      	jpf	L375
1945  044e               L716:
1946                     ; 363                     else if(slen <= 0) { disconnect(SOCK_TCPS); break; }
1948  044e 9c            	rvf
1949  044f 96            	ldw	x,sp
1950  0450 1c0017        	addw	x,#OFST-15
1951  0453 cd0000        	call	c_lzmp
1953  0456 2c08          	jrsgt	L316
1956  0458 4f            	clr	a
1957  0459 cd0000        	call	_disconnect
1961  045c acda02da      	jpf	L375
1962  0460               L316:
1963                     ; 368             len = getSn_RX_RSR(SOCK_TCPS);
1965  0460 4f            	clr	a
1966  0461 cd0000        	call	_getSn_RX_RSR
1968  0464 1f25          	ldw	(OFST-1,sp),x
1970                     ; 370             if(len >= 4)
1972  0466 1e25          	ldw	x,(OFST-1,sp)
1973  0468 a30004        	cpw	x,#4
1974  046b 2403          	jruge	L241
1975  046d cc0622        	jp	L526
1976  0470               L241:
1977                     ; 372                 if(len > sizeof(rxbuf)-1)
1979  0470 1e25          	ldw	x,(OFST-1,sp)
1980  0472 a30020        	cpw	x,#32
1981  0475 2505          	jrult	L726
1982                     ; 373                     len = sizeof(rxbuf)-1;
1984  0477 ae001f        	ldw	x,#31
1985  047a 1f25          	ldw	(OFST-1,sp),x
1987  047c               L726:
1988                     ; 375                 rlen = recv(SOCK_TCPS, rxbuf, len);
1990  047c 1e25          	ldw	x,(OFST-1,sp)
1991  047e 89            	pushw	x
1992  047f ae0000        	ldw	x,#_rxbuf
1993  0482 89            	pushw	x
1994  0483 4f            	clr	a
1995  0484 cd0000        	call	_recv
1997  0487 5b04          	addw	sp,#4
1998  0489 96            	ldw	x,sp
1999  048a 1c0017        	addw	x,#OFST-15
2000  048d cd0000        	call	c_rtol
2003                     ; 377                 if(rlen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
2005  0490 96            	ldw	x,sp
2006  0491 1c0017        	addw	x,#OFST-15
2007  0494 cd0000        	call	c_ltor
2009  0497 ae0014        	ldw	x,#L47
2010  049a cd0000        	call	c_lcmp
2012  049d 2607          	jrne	L136
2015  049f cd01f2        	call	_wizchip_recover
2019  04a2 acda02da      	jpf	L375
2020  04a6               L136:
2021                     ; 378                 else if(rlen < 0) { disconnect(SOCK_TCPS); break; }
2023  04a6 9c            	rvf
2024  04a7 9c            	rvf
2025  04a8 0d17          	tnz	(OFST-15,sp)
2026  04aa 2e08          	jrsge	L336
2029  04ac 4f            	clr	a
2030  04ad cd0000        	call	_disconnect
2034  04b0 acda02da      	jpf	L375
2035  04b4               L336:
2036                     ; 381                     uint16_t idx = 0;
2038  04b4 5f            	clrw	x
2039  04b5 1f25          	ldw	(OFST-1,sp),x
2041                     ; 382                     uint8_t  ip_changed = 0;
2043  04b7 0f0a          	clr	(OFST-28,sp)
2046  04b9 ac0f060f      	jpf	L146
2047  04bd               L736:
2048                     ; 385                         if(rxbuf[idx]=='I')
2050  04bd 1e25          	ldw	x,(OFST-1,sp)
2051  04bf e600          	ld	a,(_rxbuf,x)
2052  04c1 a149          	cp	a,#73
2053  04c3 264c          	jrne	L546
2054                     ; 389                             if(parse_ip(&rxbuf[idx+1], (uint8_t)(rlen - idx - 1), newip))
2056  04c5 96            	ldw	x,sp
2057  04c6 1c0001        	addw	x,#OFST-37
2058  04c9 89            	pushw	x
2059  04ca 7b1c          	ld	a,(OFST-10,sp)
2060  04cc 1028          	sub	a,(OFST+2,sp)
2061  04ce 4a            	dec	a
2062  04cf 88            	push	a
2063  04d0 7b28          	ld	a,(OFST+2,sp)
2064  04d2 97            	ld	xl,a
2065  04d3 7b29          	ld	a,(OFST+3,sp)
2066  04d5 ab01          	add	a,#_rxbuf+1
2067  04d7 2401          	jrnc	L67
2068  04d9 5c            	incw	x
2069  04da               L67:
2070  04da 5f            	clrw	x
2071  04db 97            	ld	xl,a
2072  04dc cd0073        	call	_parse_ip
2074  04df 5b03          	addw	sp,#3
2075  04e1 4d            	tnz	a
2076  04e2 2725          	jreq	L746
2077                     ; 391                                 netinfo.ip[0]=newip[0];
2079  04e4 7b01          	ld	a,(OFST-37,sp)
2080  04e6 b716          	ld	_netinfo+6,a
2081                     ; 392                                 netinfo.ip[1]=newip[1];
2083  04e8 7b02          	ld	a,(OFST-36,sp)
2084  04ea b717          	ld	_netinfo+7,a
2085                     ; 393                                 netinfo.ip[2]=newip[2];
2087  04ec 7b03          	ld	a,(OFST-35,sp)
2088  04ee b718          	ld	_netinfo+8,a
2089                     ; 394                                 netinfo.ip[3]=newip[3];
2091  04f0 7b04          	ld	a,(OFST-34,sp)
2092  04f2 b719          	ld	_netinfo+9,a
2093                     ; 395                                 save_ip_to_eeprom(newip);
2095  04f4 96            	ldw	x,sp
2096  04f5 1c0001        	addw	x,#OFST-37
2097  04f8 cd0018        	call	_save_ip_to_eeprom
2099                     ; 396                                 close(SOCK_TCPS);
2101  04fb 4f            	clr	a
2102  04fc cd0000        	call	_close
2104                     ; 397                                 wizchip_setnetinfo(&netinfo);
2106  04ff ae0010        	ldw	x,#_netinfo
2107  0502 cd0000        	call	_wizchip_setnetinfo
2109                     ; 398                                 ip_changed = 1;
2111  0505 a601          	ld	a,#1
2112  0507 6b0a          	ld	(OFST-28,sp),a
2114  0509               L746:
2115                     ; 400                             idx = (uint16_t)rlen; /* command consumes the rest of this receive */
2117  0509 1e19          	ldw	x,(OFST-13,sp)
2118  050b 1f25          	ldw	(OFST-1,sp),x
2121  050d ac0f060f      	jpf	L146
2122  0511               L546:
2123                     ; 402                         else if(rxbuf[idx]=='R' && rxbuf[idx+2]==',')
2125  0511 1e25          	ldw	x,(OFST-1,sp)
2126  0513 e600          	ld	a,(_rxbuf,x)
2127  0515 a152          	cp	a,#82
2128  0517 2703          	jreq	L441
2129  0519 cc0608        	jp	L356
2130  051c               L441:
2132  051c 1e25          	ldw	x,(OFST-1,sp)
2133  051e e602          	ld	a,(_rxbuf+2,x)
2134  0520 a12c          	cp	a,#44
2135  0522 2703          	jreq	L641
2136  0524 cc0608        	jp	L356
2137  0527               L641:
2138                     ; 404                             switch(rxbuf[idx+1])
2140  0527 1e25          	ldw	x,(OFST-1,sp)
2141  0529 e601          	ld	a,(_rxbuf+1,x)
2143                     ; 434                                     break;
2144  052b a031          	sub	a,#49
2145  052d 2719          	jreq	L344
2146  052f 4a            	dec	a
2147  0530 2738          	jreq	L544
2148  0532 4a            	dec	a
2149  0533 2754          	jreq	L744
2150  0535 4a            	dec	a
2151  0536 276f          	jreq	L154
2152  0538 4a            	dec	a
2153  0539 2603cc05c5    	jreq	L354
2154  053e 4a            	dec	a
2155  053f 2603          	jrne	L051
2156  0541 cc05e3        	jp	L554
2157  0544               L051:
2158  0544 acff05ff      	jpf	L756
2159  0548               L344:
2160                     ; 406                                 case '1':
2160                     ; 407                                     if(rxbuf[idx+3]=='1') GPIO_WriteHigh(GPIOB,GPIO_PIN_3);
2162  0548 1e25          	ldw	x,(OFST-1,sp)
2163  054a e603          	ld	a,(_rxbuf+3,x)
2164  054c a131          	cp	a,#49
2165  054e 260d          	jrne	L166
2168  0550 4b08          	push	#8
2169  0552 ae5005        	ldw	x,#20485
2170  0555 cd0000        	call	_GPIO_WriteHigh
2172  0558 84            	pop	a
2174  0559 acff05ff      	jpf	L756
2175  055d               L166:
2176                     ; 408                                     else GPIO_WriteLow(GPIOB,GPIO_PIN_3);
2178  055d 4b08          	push	#8
2179  055f ae5005        	ldw	x,#20485
2180  0562 cd0000        	call	_GPIO_WriteLow
2182  0565 84            	pop	a
2183  0566 acff05ff      	jpf	L756
2184  056a               L544:
2185                     ; 411                                 case '2':
2185                     ; 412                                     if(rxbuf[idx+3]=='1') GPIO_WriteHigh(GPIOB,GPIO_PIN_2);
2187  056a 1e25          	ldw	x,(OFST-1,sp)
2188  056c e603          	ld	a,(_rxbuf+3,x)
2189  056e a131          	cp	a,#49
2190  0570 260c          	jrne	L566
2193  0572 4b04          	push	#4
2194  0574 ae5005        	ldw	x,#20485
2195  0577 cd0000        	call	_GPIO_WriteHigh
2197  057a 84            	pop	a
2199  057b cc05ff        	jra	L756
2200  057e               L566:
2201                     ; 413                                     else GPIO_WriteLow(GPIOB,GPIO_PIN_2);
2203  057e 4b04          	push	#4
2204  0580 ae5005        	ldw	x,#20485
2205  0583 cd0000        	call	_GPIO_WriteLow
2207  0586 84            	pop	a
2208  0587 2076          	jra	L756
2209  0589               L744:
2210                     ; 416                                 case '3':
2210                     ; 417                                     if(rxbuf[idx+3]=='1') GPIO_WriteHigh(GPIOB,GPIO_PIN_1);
2212  0589 1e25          	ldw	x,(OFST-1,sp)
2213  058b e603          	ld	a,(_rxbuf+3,x)
2214  058d a131          	cp	a,#49
2215  058f 260b          	jrne	L176
2218  0591 4b02          	push	#2
2219  0593 ae5005        	ldw	x,#20485
2220  0596 cd0000        	call	_GPIO_WriteHigh
2222  0599 84            	pop	a
2224  059a 2063          	jra	L756
2225  059c               L176:
2226                     ; 418                                     else GPIO_WriteLow(GPIOB,GPIO_PIN_1);
2228  059c 4b02          	push	#2
2229  059e ae5005        	ldw	x,#20485
2230  05a1 cd0000        	call	_GPIO_WriteLow
2232  05a4 84            	pop	a
2233  05a5 2058          	jra	L756
2234  05a7               L154:
2235                     ; 421                                 case '4':
2235                     ; 422                                     if(rxbuf[idx+3]=='1') GPIO_WriteHigh(GPIOB,GPIO_PIN_0);
2237  05a7 1e25          	ldw	x,(OFST-1,sp)
2238  05a9 e603          	ld	a,(_rxbuf+3,x)
2239  05ab a131          	cp	a,#49
2240  05ad 260b          	jrne	L576
2243  05af 4b01          	push	#1
2244  05b1 ae5005        	ldw	x,#20485
2245  05b4 cd0000        	call	_GPIO_WriteHigh
2247  05b7 84            	pop	a
2249  05b8 2045          	jra	L756
2250  05ba               L576:
2251                     ; 423                                     else GPIO_WriteLow(GPIOB,GPIO_PIN_0);
2253  05ba 4b01          	push	#1
2254  05bc ae5005        	ldw	x,#20485
2255  05bf cd0000        	call	_GPIO_WriteLow
2257  05c2 84            	pop	a
2258  05c3 203a          	jra	L756
2259  05c5               L354:
2260                     ; 426                                 case '5':
2260                     ; 427                                     if(rxbuf[idx+3]=='1') GPIO_WriteHigh(GPIOC,GPIO_PIN_3);
2262  05c5 1e25          	ldw	x,(OFST-1,sp)
2263  05c7 e603          	ld	a,(_rxbuf+3,x)
2264  05c9 a131          	cp	a,#49
2265  05cb 260b          	jrne	L107
2268  05cd 4b08          	push	#8
2269  05cf ae500a        	ldw	x,#20490
2270  05d2 cd0000        	call	_GPIO_WriteHigh
2272  05d5 84            	pop	a
2274  05d6 2027          	jra	L756
2275  05d8               L107:
2276                     ; 428                                     else GPIO_WriteLow(GPIOC,GPIO_PIN_3);
2278  05d8 4b08          	push	#8
2279  05da ae500a        	ldw	x,#20490
2280  05dd cd0000        	call	_GPIO_WriteLow
2282  05e0 84            	pop	a
2283  05e1 201c          	jra	L756
2284  05e3               L554:
2285                     ; 431                                 case '6':
2285                     ; 432                                     if(rxbuf[idx+3]=='1') GPIO_WriteHigh(GPIOC,GPIO_PIN_4);
2287  05e3 1e25          	ldw	x,(OFST-1,sp)
2288  05e5 e603          	ld	a,(_rxbuf+3,x)
2289  05e7 a131          	cp	a,#49
2290  05e9 260b          	jrne	L507
2293  05eb 4b10          	push	#16
2294  05ed ae500a        	ldw	x,#20490
2295  05f0 cd0000        	call	_GPIO_WriteHigh
2297  05f3 84            	pop	a
2299  05f4 2009          	jra	L756
2300  05f6               L507:
2301                     ; 433                                     else GPIO_WriteLow(GPIOC,GPIO_PIN_4);
2303  05f6 4b10          	push	#16
2304  05f8 ae500a        	ldw	x,#20490
2305  05fb cd0000        	call	_GPIO_WriteLow
2307  05fe 84            	pop	a
2308  05ff               L756:
2309                     ; 436                             idx += 4;
2311  05ff 1e25          	ldw	x,(OFST-1,sp)
2312  0601 1c0004        	addw	x,#4
2313  0604 1f25          	ldw	(OFST-1,sp),x
2316  0606 2007          	jra	L146
2317  0608               L356:
2318                     ; 440                             idx += 1;   /* resync on unexpected byte instead of losing the rest */
2320  0608 1e25          	ldw	x,(OFST-1,sp)
2321  060a 1c0001        	addw	x,#1
2322  060d 1f25          	ldw	(OFST-1,sp),x
2324  060f               L146:
2325                     ; 383                     while((idx + 4) <= (uint16_t)rlen)
2327  060f 1e25          	ldw	x,(OFST-1,sp)
2328  0611 1c0004        	addw	x,#4
2329  0614 1319          	cpw	x,(OFST-13,sp)
2330  0616 2203          	jrugt	L251
2331  0618 cc04bd        	jp	L736
2332  061b               L251:
2333                     ; 443                     if(ip_changed) break; /* socket just got closed under us - restart clean next pass */
2335  061b 0d0a          	tnz	(OFST-28,sp)
2336  061d 2703          	jreq	L451
2337  061f cc02da        	jp	L375
2338  0622               L451:
2341  0622               L526:
2342                     ; 451             raw_state[0]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_2)==RESET)?'1':'0';
2344  0622 4b04          	push	#4
2345  0624 ae500f        	ldw	x,#20495
2346  0627 cd0000        	call	_GPIO_ReadInputPin
2348  062a 5b01          	addw	sp,#1
2349  062c 4d            	tnz	a
2350  062d 2604          	jrne	L001
2351  062f a631          	ld	a,#49
2352  0631 2002          	jra	L201
2353  0633               L001:
2354  0633 a630          	ld	a,#48
2355  0635               L201:
2356  0635 6b13          	ld	(OFST-19,sp),a
2358                     ; 452             raw_state[1]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_3)==RESET)?'1':'0';
2360  0637 4b08          	push	#8
2361  0639 ae500f        	ldw	x,#20495
2362  063c cd0000        	call	_GPIO_ReadInputPin
2364  063f 5b01          	addw	sp,#1
2365  0641 4d            	tnz	a
2366  0642 2604          	jrne	L401
2367  0644 a631          	ld	a,#49
2368  0646 2002          	jra	L601
2369  0648               L401:
2370  0648 a630          	ld	a,#48
2371  064a               L601:
2372  064a 6b14          	ld	(OFST-18,sp),a
2374                     ; 453             raw_state[2]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_4)==RESET)?'1':'0';
2376  064c 4b10          	push	#16
2377  064e ae500f        	ldw	x,#20495
2378  0651 cd0000        	call	_GPIO_ReadInputPin
2380  0654 5b01          	addw	sp,#1
2381  0656 4d            	tnz	a
2382  0657 2604          	jrne	L011
2383  0659 a631          	ld	a,#49
2384  065b 2002          	jra	L211
2385  065d               L011:
2386  065d a630          	ld	a,#48
2387  065f               L211:
2388  065f 6b15          	ld	(OFST-17,sp),a
2390                     ; 454             raw_state[3]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_7)==RESET)?'1':'0';
2392  0661 4b80          	push	#128
2393  0663 ae500f        	ldw	x,#20495
2394  0666 cd0000        	call	_GPIO_ReadInputPin
2396  0669 5b01          	addw	sp,#1
2397  066b 4d            	tnz	a
2398  066c 2604          	jrne	L411
2399  066e a631          	ld	a,#49
2400  0670 2002          	jra	L611
2401  0672               L411:
2402  0672 a630          	ld	a,#48
2403  0674               L611:
2404  0674 6b16          	ld	(OFST-16,sp),a
2406                     ; 456             if(raw_state[0]==last_raw[0] && raw_state[1]==last_raw[1] &&
2406                     ; 457                raw_state[2]==last_raw[2] && raw_state[3]==last_raw[3])
2408  0676 7b13          	ld	a,(OFST-19,sp)
2409  0678 110b          	cp	a,(OFST-27,sp)
2410  067a 2622          	jrne	L517
2412  067c 7b14          	ld	a,(OFST-18,sp)
2413  067e 110c          	cp	a,(OFST-26,sp)
2414  0680 261c          	jrne	L517
2416  0682 7b15          	ld	a,(OFST-17,sp)
2417  0684 110d          	cp	a,(OFST-25,sp)
2418  0686 2616          	jrne	L517
2420  0688 7b16          	ld	a,(OFST-16,sp)
2421  068a 110e          	cp	a,(OFST-24,sp)
2422  068c 2610          	jrne	L517
2423                     ; 459                 curr_state[0]=raw_state[0];
2425  068e 7b13          	ld	a,(OFST-19,sp)
2426  0690 6b1b          	ld	(OFST-11,sp),a
2428                     ; 460                 curr_state[1]=raw_state[1];
2430  0692 7b14          	ld	a,(OFST-18,sp)
2431  0694 6b1c          	ld	(OFST-10,sp),a
2433                     ; 461                 curr_state[2]=raw_state[2];
2435  0696 7b15          	ld	a,(OFST-17,sp)
2436  0698 6b1d          	ld	(OFST-9,sp),a
2438                     ; 462                 curr_state[3]=raw_state[3];
2440  069a 7b16          	ld	a,(OFST-16,sp)
2441  069c 6b1e          	ld	(OFST-8,sp),a
2443  069e               L517:
2444                     ; 464             last_raw[0]=raw_state[0];
2446  069e 7b13          	ld	a,(OFST-19,sp)
2447  06a0 6b0b          	ld	(OFST-27,sp),a
2449                     ; 465             last_raw[1]=raw_state[1];
2451  06a2 7b14          	ld	a,(OFST-18,sp)
2452  06a4 6b0c          	ld	(OFST-26,sp),a
2454                     ; 466             last_raw[2]=raw_state[2];
2456  06a6 7b15          	ld	a,(OFST-17,sp)
2457  06a8 6b0d          	ld	(OFST-25,sp),a
2459                     ; 467             last_raw[3]=raw_state[3];
2461  06aa 7b16          	ld	a,(OFST-16,sp)
2462  06ac 6b0e          	ld	(OFST-24,sp),a
2464                     ; 469             changed =
2464                     ; 470                 (curr_state[0]!=prev_state[0]) ||
2464                     ; 471                 (curr_state[1]!=prev_state[1]) ||
2464                     ; 472                 (curr_state[2]!=prev_state[2]) ||
2464                     ; 473                 (curr_state[3]!=prev_state[3]);
2466  06ae 7b1b          	ld	a,(OFST-11,sp)
2467  06b0 110f          	cp	a,(OFST-23,sp)
2468  06b2 2612          	jrne	L221
2469  06b4 7b1c          	ld	a,(OFST-10,sp)
2470  06b6 1110          	cp	a,(OFST-22,sp)
2471  06b8 260c          	jrne	L221
2472  06ba 7b1d          	ld	a,(OFST-9,sp)
2473  06bc 1111          	cp	a,(OFST-21,sp)
2474  06be 2606          	jrne	L221
2475  06c0 7b1e          	ld	a,(OFST-8,sp)
2476  06c2 1112          	cp	a,(OFST-20,sp)
2477  06c4 2704          	jreq	L021
2478  06c6               L221:
2479  06c6 a601          	ld	a,#1
2480  06c8 2001          	jra	L421
2481  06ca               L021:
2482  06ca 4f            	clr	a
2483  06cb               L421:
2484  06cb 6b0a          	ld	(OFST-28,sp),a
2486                     ; 476             send_timer++;
2488  06cd 1e05          	ldw	x,(OFST-33,sp)
2489  06cf 1c0001        	addw	x,#1
2490  06d2 1f05          	ldw	(OFST-33,sp),x
2492                     ; 478             if(send_timer >= 30)   // ~300ms (10ms loop delay below)
2494  06d4 1e05          	ldw	x,(OFST-33,sp)
2495  06d6 a3001e        	cpw	x,#30
2496  06d9 2562          	jrult	L717
2497                     ; 480                 send_timer = 0;
2499  06db 5f            	clrw	x
2500  06dc 1f05          	ldw	(OFST-33,sp),x
2502                     ; 482                 txbuf[0]=curr_state[0];
2504  06de 7b1b          	ld	a,(OFST-11,sp)
2505  06e0 6b1f          	ld	(OFST-7,sp),a
2507                     ; 483                 txbuf[1]=curr_state[1];
2509  06e2 7b1c          	ld	a,(OFST-10,sp)
2510  06e4 6b20          	ld	(OFST-6,sp),a
2512                     ; 484                 txbuf[2]=curr_state[2];
2514  06e6 7b1d          	ld	a,(OFST-9,sp)
2515  06e8 6b21          	ld	(OFST-5,sp),a
2517                     ; 485                 txbuf[3]=curr_state[3];
2519  06ea 7b1e          	ld	a,(OFST-8,sp)
2520  06ec 6b22          	ld	(OFST-4,sp),a
2522                     ; 486                 txbuf[4]='\r';
2524  06ee a60d          	ld	a,#13
2525  06f0 6b23          	ld	(OFST-3,sp),a
2527                     ; 487                 txbuf[5]='\n';
2529  06f2 a60a          	ld	a,#10
2530  06f4 6b24          	ld	(OFST-2,sp),a
2532                     ; 489                 if(getSn_TX_FSR(SOCK_TCPS) >= 12)
2534  06f6 4f            	clr	a
2535  06f7 cd0000        	call	_getSn_TX_FSR
2537  06fa a3000c        	cpw	x,#12
2538  06fd 253e          	jrult	L717
2539                     ; 491                     slen = send(SOCK_TCPS, txbuf, 6);
2541  06ff ae0006        	ldw	x,#6
2542  0702 89            	pushw	x
2543  0703 96            	ldw	x,sp
2544  0704 1c0021        	addw	x,#OFST-5
2545  0707 89            	pushw	x
2546  0708 4f            	clr	a
2547  0709 cd0000        	call	_send
2549  070c 5b04          	addw	sp,#4
2550  070e 96            	ldw	x,sp
2551  070f 1c0017        	addw	x,#OFST-15
2552  0712 cd0000        	call	c_rtol
2555                     ; 492                     if(slen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
2557  0715 96            	ldw	x,sp
2558  0716 1c0017        	addw	x,#OFST-15
2559  0719 cd0000        	call	c_ltor
2561  071c ae0014        	ldw	x,#L47
2562  071f cd0000        	call	c_lcmp
2564  0722 2607          	jrne	L327
2567  0724 cd01f2        	call	_wizchip_recover
2571  0727 acda02da      	jpf	L375
2572  072b               L327:
2573                     ; 493                     else if(slen <= 0) { disconnect(SOCK_TCPS); break; }
2575  072b 9c            	rvf
2576  072c 96            	ldw	x,sp
2577  072d 1c0017        	addw	x,#OFST-15
2578  0730 cd0000        	call	c_lzmp
2580  0733 2c08          	jrsgt	L717
2583  0735 4f            	clr	a
2584  0736 cd0000        	call	_disconnect
2588  0739 acda02da      	jpf	L375
2589  073d               L717:
2590                     ; 500             if(changed)
2592  073d 0d0a          	tnz	(OFST-28,sp)
2593  073f 276f          	jreq	L137
2594                     ; 502                 txbuf[0]=curr_state[0];
2596  0741 7b1b          	ld	a,(OFST-11,sp)
2597  0743 6b1f          	ld	(OFST-7,sp),a
2599                     ; 503                 txbuf[1]=curr_state[1];
2601  0745 7b1c          	ld	a,(OFST-10,sp)
2602  0747 6b20          	ld	(OFST-6,sp),a
2604                     ; 504                 txbuf[2]=curr_state[2];
2606  0749 7b1d          	ld	a,(OFST-9,sp)
2607  074b 6b21          	ld	(OFST-5,sp),a
2609                     ; 505                 txbuf[3]=curr_state[3];
2611  074d 7b1e          	ld	a,(OFST-8,sp)
2612  074f 6b22          	ld	(OFST-4,sp),a
2614                     ; 506                 txbuf[4]='\r';
2616  0751 a60d          	ld	a,#13
2617  0753 6b23          	ld	(OFST-3,sp),a
2619                     ; 507                 txbuf[5]='\n';
2621  0755 a60a          	ld	a,#10
2622  0757 6b24          	ld	(OFST-2,sp),a
2624                     ; 509                 if(getSn_TX_FSR(SOCK_TCPS) >= 12)
2626  0759 4f            	clr	a
2627  075a cd0000        	call	_getSn_TX_FSR
2629  075d a3000c        	cpw	x,#12
2630  0760 254e          	jrult	L137
2631                     ; 511                     slen = send(SOCK_TCPS, txbuf, 6);
2633  0762 ae0006        	ldw	x,#6
2634  0765 89            	pushw	x
2635  0766 96            	ldw	x,sp
2636  0767 1c0021        	addw	x,#OFST-5
2637  076a 89            	pushw	x
2638  076b 4f            	clr	a
2639  076c cd0000        	call	_send
2641  076f 5b04          	addw	sp,#4
2642  0771 96            	ldw	x,sp
2643  0772 1c0017        	addw	x,#OFST-15
2644  0775 cd0000        	call	c_rtol
2647                     ; 512                     if(slen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
2649  0778 96            	ldw	x,sp
2650  0779 1c0017        	addw	x,#OFST-15
2651  077c cd0000        	call	c_ltor
2653  077f ae0014        	ldw	x,#L47
2654  0782 cd0000        	call	c_lcmp
2656  0785 2607          	jrne	L537
2659  0787 cd01f2        	call	_wizchip_recover
2663  078a acda02da      	jpf	L375
2664  078e               L537:
2665                     ; 513                     else if(slen <= 0) { disconnect(SOCK_TCPS); break; }
2667  078e 9c            	rvf
2668  078f 96            	ldw	x,sp
2669  0790 1c0017        	addw	x,#OFST-15
2670  0793 cd0000        	call	c_lzmp
2672  0796 2c08          	jrsgt	L737
2675  0798 4f            	clr	a
2676  0799 cd0000        	call	_disconnect
2680  079c acda02da      	jpf	L375
2681  07a0               L737:
2682                     ; 515                     prev_state[0]=curr_state[0];
2684  07a0 7b1b          	ld	a,(OFST-11,sp)
2685  07a2 6b0f          	ld	(OFST-23,sp),a
2687                     ; 516                     prev_state[1]=curr_state[1];
2689  07a4 7b1c          	ld	a,(OFST-10,sp)
2690  07a6 6b10          	ld	(OFST-22,sp),a
2692                     ; 517                     prev_state[2]=curr_state[2];
2694  07a8 7b1d          	ld	a,(OFST-9,sp)
2695  07aa 6b11          	ld	(OFST-21,sp),a
2697                     ; 518                     prev_state[3]=curr_state[3];
2699  07ac 7b1e          	ld	a,(OFST-8,sp)
2700  07ae 6b12          	ld	(OFST-20,sp),a
2702  07b0               L137:
2703                     ; 523             delay_ms(10);   // ✅ keeps loop stable
2705  07b0 ae000a        	ldw	x,#10
2706  07b3 cd00f2        	call	_delay_ms
2708                     ; 525             break;
2710  07b6 acda02da      	jpf	L375
2711  07ba               L754:
2712                     ; 527         case SOCK_CLOSE_WAIT:
2712                     ; 528             disconnect(SOCK_TCPS);
2714  07ba 4f            	clr	a
2715  07bb cd0000        	call	_disconnect
2717                     ; 529             break;
2719  07be acda02da      	jpf	L375
2720  07c2               L164:
2721                     ; 531         case SOCK_FIN_WAIT:
2721                     ; 532         case SOCK_CLOSING:
2721                     ; 533         case SOCK_TIME_WAIT:
2721                     ; 534         case SOCK_LAST_ACK:
2721                     ; 535             close(SOCK_TCPS);
2723  07c2 4f            	clr	a
2724  07c3 cd0000        	call	_close
2726                     ; 536             break;
2728  07c6 acda02da      	jpf	L375
2729  07ca               L364:
2730                     ; 538         default:
2730                     ; 539             break;
2732  07ca acda02da      	jpf	L375
2733  07ce               L116:
2735  07ce acda02da      	jpf	L375
2877                     	xdef	_main
2878                     	xdef	_GPIO_Config
2879                     	xdef	_IWDG_Config
2880                     	xdef	_wizchip_recover
2881                     	xdef	_W5500_Init
2882                     	xdef	_W5500_Reset
2883                     	xdef	_SPI_Config
2884                     	xdef	_spi_readbyte
2885                     	xdef	_spi_writebyte
2886                     	xdef	_wizchip_deselect
2887                     	xdef	_wizchip_select
2888                     	xdef	_delay_ms
2889                     	xdef	_parse_ip
2890                     	xdef	_apply_default_ip
2891                     	xdef	_load_ip_from_eeprom
2892                     	xdef	_save_ip_to_eeprom
2893                     	xdef	_ee_wait_done
2894                     	xdef	_ee_unlock
2895                     	xdef	_netinfo
2896                     	switch	.ubsct
2897  0000               _rxbuf:
2898  0000 000000000000  	ds.b	32
2899                     	xdef	_rxbuf
2900                     	xdef	_rxsize
2901                     	xdef	_txsize
2902                     	xref	_recv
2903                     	xref	_send
2904                     	xref	_disconnect
2905                     	xref	_listen
2906                     	xref	_close
2907                     	xref	_socket
2908                     	xref	_wizchip_setnetinfo
2909                     	xref	_wizchip_init
2910                     	xref	_reg_wizchip_spi_cbfunc
2911                     	xref	_reg_wizchip_cs_cbfunc
2912                     	xref	_getSn_RX_RSR
2913                     	xref	_getSn_TX_FSR
2914                     	xref	_WIZCHIP_WRITE
2915                     	xref	_WIZCHIP_READ
2916                     	xref	_CLK_HSIPrescalerConfig
2917                     	xref	_SPI_GetFlagStatus
2918                     	xref	_SPI_ReceiveData
2919                     	xref	_SPI_SendData
2920                     	xref	_SPI_Cmd
2921                     	xref	_SPI_Init
2922                     	xref	_SPI_DeInit
2923                     	xref	_GPIO_ReadInputPin
2924                     	xref	_GPIO_WriteLow
2925                     	xref	_GPIO_WriteHigh
2926                     	xref	_GPIO_Init
2927                     	xref.b	c_x
2947                     	xref	c_lzmp
2948                     	xref	c_ltor
2949                     	xref	c_rtol
2950                     	xref	c_lcmp
2951                     	xref	c_uitolx
2952                     	xref	c_xymov
2953                     	end
