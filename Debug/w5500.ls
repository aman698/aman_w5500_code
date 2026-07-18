   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.13.3 - 22 May 2025
   3                     ; Generator (Limited) V4.6.6 - 07 Jan 2026
  73                     ; 65 uint8_t  WIZCHIP_READ(uint32_t AddrSel)
  73                     ; 66 {
  75                     	switch	.text
  76  0000               _WIZCHIP_READ:
  78  0000 5204          	subw	sp,#4
  79       00000004      OFST:	set	4
  82                     ; 70    WIZCHIP_CRITICAL_ENTER();
  84  0002 92cd08        	call	[_WIZCHIP+8.w]
  86                     ; 71    WIZCHIP.CS._select();
  88  0005 92cd0c        	call	[_WIZCHIP+12.w]
  90                     ; 73    AddrSel |= (_W5500_SPI_READ_ | _W5500_SPI_VDM_OP_);
  92                     ; 75    if(!WIZCHIP.IF._SPI._read_burst || !WIZCHIP.IF._SPI._write_burst) 	// byte operation
  94  0008 be14          	ldw	x,_WIZCHIP+20
  95  000a 2704          	jreq	L14
  97  000c be16          	ldw	x,_WIZCHIP+22
  98  000e 2625          	jrne	L73
  99  0010               L14:
 100                     ; 77 	   WIZCHIP.IF._SPI._write_byte((AddrSel & 0x00FF0000) >> 16);
 102  0010 7b08          	ld	a,(OFST+4,sp)
 103  0012 a4ff          	and	a,#255
 104  0014 92cd12        	call	[_WIZCHIP+18.w]
 106                     ; 78 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x0000FF00) >>  8);
 108  0017 7b09          	ld	a,(OFST+5,sp)
 109  0019 a4ff          	and	a,#255
 110  001b 92cd12        	call	[_WIZCHIP+18.w]
 112                     ; 79 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x000000FF) >>  0);
 114  001e 7b0a          	ld	a,(OFST+6,sp)
 115  0020 a4ff          	and	a,#255
 116  0022 92cd12        	call	[_WIZCHIP+18.w]
 119  0025               L34:
 120                     ; 88    ret = WIZCHIP.IF._SPI._read_byte();
 122  0025 92cd10        	call	[_WIZCHIP+16.w]
 124  0028 6b01          	ld	(OFST-3,sp),a
 126                     ; 90    WIZCHIP.CS._deselect();
 128  002a 92cd0e        	call	[_WIZCHIP+14.w]
 130                     ; 91    WIZCHIP_CRITICAL_EXIT();
 132  002d 92cd0a        	call	[_WIZCHIP+10.w]
 134                     ; 92    return ret;
 136  0030 7b01          	ld	a,(OFST-3,sp)
 139  0032 5b04          	addw	sp,#4
 140  0034 81            	ret
 141  0035               L73:
 142                     ; 83 		spi_data[0] = (AddrSel & 0x00FF0000) >> 16;
 144  0035 7b08          	ld	a,(OFST+4,sp)
 145  0037 a4ff          	and	a,#255
 146  0039 6b02          	ld	(OFST-2,sp),a
 148                     ; 84 		spi_data[1] = (AddrSel & 0x0000FF00) >> 8;
 150  003b 7b09          	ld	a,(OFST+5,sp)
 151  003d a4ff          	and	a,#255
 152  003f 6b03          	ld	(OFST-1,sp),a
 154                     ; 85 		spi_data[2] = (AddrSel & 0x000000FF) >> 0;
 156  0041 7b0a          	ld	a,(OFST+6,sp)
 157  0043 a4ff          	and	a,#255
 158  0045 6b04          	ld	(OFST+0,sp),a
 160                     ; 86 		WIZCHIP.IF._SPI._write_burst(spi_data, 3);
 162  0047 ae0003        	ldw	x,#3
 163  004a 89            	pushw	x
 164  004b 96            	ldw	x,sp
 165  004c 1c0004        	addw	x,#OFST+0
 166  004f 92cd16        	call	[_WIZCHIP+22.w]
 168  0052 85            	popw	x
 169  0053 20d0          	jra	L34
 223                     ; 95 void     WIZCHIP_WRITE(uint32_t AddrSel, uint8_t wb )
 223                     ; 96 {
 224                     	switch	.text
 225  0055               _WIZCHIP_WRITE:
 227  0055 5204          	subw	sp,#4
 228       00000004      OFST:	set	4
 231                     ; 99    WIZCHIP_CRITICAL_ENTER();
 233  0057 92cd08        	call	[_WIZCHIP+8.w]
 235                     ; 100    WIZCHIP.CS._select();
 237  005a 92cd0c        	call	[_WIZCHIP+12.w]
 239                     ; 102    AddrSel |= (_W5500_SPI_WRITE_ | _W5500_SPI_VDM_OP_);
 241  005d 7b0a          	ld	a,(OFST+6,sp)
 242  005f aa04          	or	a,#4
 243  0061 6b0a          	ld	(OFST+6,sp),a
 244                     ; 105    if(!WIZCHIP.IF._SPI._write_burst) 	// byte operation
 246  0063 be16          	ldw	x,_WIZCHIP+22
 247  0065 261c          	jrne	L37
 248                     ; 107 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x00FF0000) >> 16);
 250  0067 7b08          	ld	a,(OFST+4,sp)
 251  0069 a4ff          	and	a,#255
 252  006b 92cd12        	call	[_WIZCHIP+18.w]
 254                     ; 108 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x0000FF00) >>  8);
 256  006e 7b09          	ld	a,(OFST+5,sp)
 257  0070 a4ff          	and	a,#255
 258  0072 92cd12        	call	[_WIZCHIP+18.w]
 260                     ; 109 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x000000FF) >>  0);
 262  0075 7b0a          	ld	a,(OFST+6,sp)
 263  0077 a4ff          	and	a,#255
 264  0079 92cd12        	call	[_WIZCHIP+18.w]
 266                     ; 110 		WIZCHIP.IF._SPI._write_byte(wb);
 268  007c 7b0b          	ld	a,(OFST+7,sp)
 269  007e 92cd12        	call	[_WIZCHIP+18.w]
 272  0081 2022          	jra	L57
 273  0083               L37:
 274                     ; 114 		spi_data[0] = (AddrSel & 0x00FF0000) >> 16;
 276  0083 7b08          	ld	a,(OFST+4,sp)
 277  0085 a4ff          	and	a,#255
 278  0087 6b01          	ld	(OFST-3,sp),a
 280                     ; 115 		spi_data[1] = (AddrSel & 0x0000FF00) >> 8;
 282  0089 7b09          	ld	a,(OFST+5,sp)
 283  008b a4ff          	and	a,#255
 284  008d 6b02          	ld	(OFST-2,sp),a
 286                     ; 116 		spi_data[2] = (AddrSel & 0x000000FF) >> 0;
 288  008f 7b0a          	ld	a,(OFST+6,sp)
 289  0091 a4ff          	and	a,#255
 290  0093 6b03          	ld	(OFST-1,sp),a
 292                     ; 117 		spi_data[3] = wb;
 294  0095 7b0b          	ld	a,(OFST+7,sp)
 295  0097 6b04          	ld	(OFST+0,sp),a
 297                     ; 118 		WIZCHIP.IF._SPI._write_burst(spi_data, 4);
 299  0099 ae0004        	ldw	x,#4
 300  009c 89            	pushw	x
 301  009d 96            	ldw	x,sp
 302  009e 1c0003        	addw	x,#OFST-1
 303  00a1 92cd16        	call	[_WIZCHIP+22.w]
 305  00a4 85            	popw	x
 306  00a5               L57:
 307                     ; 121    WIZCHIP.CS._deselect();
 309  00a5 92cd0e        	call	[_WIZCHIP+14.w]
 311                     ; 122    WIZCHIP_CRITICAL_EXIT();
 313  00a8 92cd0a        	call	[_WIZCHIP+10.w]
 315                     ; 123 }
 318  00ab 5b04          	addw	sp,#4
 319  00ad 81            	ret
 392                     ; 125 void     WIZCHIP_READ_BUF (uint32_t AddrSel, uint8_t* pBuf, uint16_t len)
 392                     ; 126 {
 393                     	switch	.text
 394  00ae               _WIZCHIP_READ_BUF:
 396  00ae 5205          	subw	sp,#5
 397       00000005      OFST:	set	5
 400                     ; 130    WIZCHIP_CRITICAL_ENTER();
 402  00b0 92cd08        	call	[_WIZCHIP+8.w]
 404                     ; 131    WIZCHIP.CS._select();
 406  00b3 92cd0c        	call	[_WIZCHIP+12.w]
 408                     ; 133    AddrSel |= (_W5500_SPI_READ_ | _W5500_SPI_VDM_OP_);
 410                     ; 135    if(!WIZCHIP.IF._SPI._read_burst || !WIZCHIP.IF._SPI._write_burst) 	// byte operation
 412  00b6 be14          	ldw	x,_WIZCHIP+20
 413  00b8 2704          	jreq	L731
 415  00ba be16          	ldw	x,_WIZCHIP+22
 416  00bc 2632          	jrne	L531
 417  00be               L731:
 418                     ; 137 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x00FF0000) >> 16);
 420  00be 7b09          	ld	a,(OFST+4,sp)
 421  00c0 a4ff          	and	a,#255
 422  00c2 92cd12        	call	[_WIZCHIP+18.w]
 424                     ; 138 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x0000FF00) >>  8);
 426  00c5 7b0a          	ld	a,(OFST+5,sp)
 427  00c7 a4ff          	and	a,#255
 428  00c9 92cd12        	call	[_WIZCHIP+18.w]
 430                     ; 139 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x000000FF) >>  0);
 432  00cc 7b0b          	ld	a,(OFST+6,sp)
 433  00ce a4ff          	and	a,#255
 434  00d0 92cd12        	call	[_WIZCHIP+18.w]
 436                     ; 140 		for(i = 0; i < len; i++)
 438  00d3 5f            	clrw	x
 439  00d4 1f04          	ldw	(OFST-1,sp),x
 442  00d6 2010          	jra	L541
 443  00d8               L141:
 444                     ; 141 		   pBuf[i] = WIZCHIP.IF._SPI._read_byte();
 446  00d8 92cd10        	call	[_WIZCHIP+16.w]
 448  00db 1e0c          	ldw	x,(OFST+7,sp)
 449  00dd 72fb04        	addw	x,(OFST-1,sp)
 450  00e0 f7            	ld	(x),a
 451                     ; 140 		for(i = 0; i < len; i++)
 453  00e1 1e04          	ldw	x,(OFST-1,sp)
 454  00e3 1c0001        	addw	x,#1
 455  00e6 1f04          	ldw	(OFST-1,sp),x
 457  00e8               L541:
 460  00e8 1e04          	ldw	x,(OFST-1,sp)
 461  00ea 130e          	cpw	x,(OFST+9,sp)
 462  00ec 25ea          	jrult	L141
 464  00ee 2027          	jra	L151
 465  00f0               L531:
 466                     ; 145 		spi_data[0] = (AddrSel & 0x00FF0000) >> 16;
 468  00f0 7b09          	ld	a,(OFST+4,sp)
 469  00f2 a4ff          	and	a,#255
 470  00f4 6b01          	ld	(OFST-4,sp),a
 472                     ; 146 		spi_data[1] = (AddrSel & 0x0000FF00) >> 8;
 474  00f6 7b0a          	ld	a,(OFST+5,sp)
 475  00f8 a4ff          	and	a,#255
 476  00fa 6b02          	ld	(OFST-3,sp),a
 478                     ; 147 		spi_data[2] = (AddrSel & 0x000000FF) >> 0;
 480  00fc 7b0b          	ld	a,(OFST+6,sp)
 481  00fe a4ff          	and	a,#255
 482  0100 6b03          	ld	(OFST-2,sp),a
 484                     ; 148 		WIZCHIP.IF._SPI._write_burst(spi_data, 3);
 486  0102 ae0003        	ldw	x,#3
 487  0105 89            	pushw	x
 488  0106 96            	ldw	x,sp
 489  0107 1c0003        	addw	x,#OFST-2
 490  010a 92cd16        	call	[_WIZCHIP+22.w]
 492  010d 85            	popw	x
 493                     ; 149 		WIZCHIP.IF._SPI._read_burst(pBuf, len);
 495  010e 1e0e          	ldw	x,(OFST+9,sp)
 496  0110 89            	pushw	x
 497  0111 1e0e          	ldw	x,(OFST+9,sp)
 498  0113 92cd14        	call	[_WIZCHIP+20.w]
 500  0116 85            	popw	x
 501  0117               L151:
 502                     ; 152    WIZCHIP.CS._deselect();
 504  0117 92cd0e        	call	[_WIZCHIP+14.w]
 506                     ; 153    WIZCHIP_CRITICAL_EXIT();
 508  011a 92cd0a        	call	[_WIZCHIP+10.w]
 510                     ; 154 }
 513  011d 5b05          	addw	sp,#5
 514  011f 81            	ret
 587                     ; 156 void     WIZCHIP_WRITE_BUF(uint32_t AddrSel, uint8_t* pBuf, uint16_t len)
 587                     ; 157 {
 588                     	switch	.text
 589  0120               _WIZCHIP_WRITE_BUF:
 591  0120 5205          	subw	sp,#5
 592       00000005      OFST:	set	5
 595                     ; 161    WIZCHIP_CRITICAL_ENTER();
 597  0122 92cd08        	call	[_WIZCHIP+8.w]
 599                     ; 162    WIZCHIP.CS._select();
 601  0125 92cd0c        	call	[_WIZCHIP+12.w]
 603                     ; 164    AddrSel |= (_W5500_SPI_WRITE_ | _W5500_SPI_VDM_OP_);
 605  0128 7b0b          	ld	a,(OFST+6,sp)
 606  012a aa04          	or	a,#4
 607  012c 6b0b          	ld	(OFST+6,sp),a
 608                     ; 166    if(!WIZCHIP.IF._SPI._write_burst) 	// byte operation
 610  012e be16          	ldw	x,_WIZCHIP+22
 611  0130 2632          	jrne	L112
 612                     ; 168 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x00FF0000) >> 16);
 614  0132 7b09          	ld	a,(OFST+4,sp)
 615  0134 a4ff          	and	a,#255
 616  0136 92cd12        	call	[_WIZCHIP+18.w]
 618                     ; 169 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x0000FF00) >>  8);
 620  0139 7b0a          	ld	a,(OFST+5,sp)
 621  013b a4ff          	and	a,#255
 622  013d 92cd12        	call	[_WIZCHIP+18.w]
 624                     ; 170 		WIZCHIP.IF._SPI._write_byte((AddrSel & 0x000000FF) >>  0);
 626  0140 7b0b          	ld	a,(OFST+6,sp)
 627  0142 a4ff          	and	a,#255
 628  0144 92cd12        	call	[_WIZCHIP+18.w]
 630                     ; 171 		for(i = 0; i < len; i++)
 632  0147 5f            	clrw	x
 633  0148 1f04          	ldw	(OFST-1,sp),x
 636  014a 2010          	jra	L712
 637  014c               L312:
 638                     ; 172 			WIZCHIP.IF._SPI._write_byte(pBuf[i]);
 640  014c 1e0c          	ldw	x,(OFST+7,sp)
 641  014e 72fb04        	addw	x,(OFST-1,sp)
 642  0151 f6            	ld	a,(x)
 643  0152 92cd12        	call	[_WIZCHIP+18.w]
 645                     ; 171 		for(i = 0; i < len; i++)
 647  0155 1e04          	ldw	x,(OFST-1,sp)
 648  0157 1c0001        	addw	x,#1
 649  015a 1f04          	ldw	(OFST-1,sp),x
 651  015c               L712:
 654  015c 1e04          	ldw	x,(OFST-1,sp)
 655  015e 130e          	cpw	x,(OFST+9,sp)
 656  0160 25ea          	jrult	L312
 658  0162 2027          	jra	L322
 659  0164               L112:
 660                     ; 176 		spi_data[0] = (AddrSel & 0x00FF0000) >> 16;
 662  0164 7b09          	ld	a,(OFST+4,sp)
 663  0166 a4ff          	and	a,#255
 664  0168 6b01          	ld	(OFST-4,sp),a
 666                     ; 177 		spi_data[1] = (AddrSel & 0x0000FF00) >> 8;
 668  016a 7b0a          	ld	a,(OFST+5,sp)
 669  016c a4ff          	and	a,#255
 670  016e 6b02          	ld	(OFST-3,sp),a
 672                     ; 178 		spi_data[2] = (AddrSel & 0x000000FF) >> 0;
 674  0170 7b0b          	ld	a,(OFST+6,sp)
 675  0172 a4ff          	and	a,#255
 676  0174 6b03          	ld	(OFST-2,sp),a
 678                     ; 179 		WIZCHIP.IF._SPI._write_burst(spi_data, 3);
 680  0176 ae0003        	ldw	x,#3
 681  0179 89            	pushw	x
 682  017a 96            	ldw	x,sp
 683  017b 1c0003        	addw	x,#OFST-2
 684  017e 92cd16        	call	[_WIZCHIP+22.w]
 686  0181 85            	popw	x
 687                     ; 180 		WIZCHIP.IF._SPI._write_burst(pBuf, len);
 689  0182 1e0e          	ldw	x,(OFST+9,sp)
 690  0184 89            	pushw	x
 691  0185 1e0e          	ldw	x,(OFST+9,sp)
 692  0187 92cd16        	call	[_WIZCHIP+22.w]
 694  018a 85            	popw	x
 695  018b               L322:
 696                     ; 183    WIZCHIP.CS._deselect();
 698  018b 92cd0e        	call	[_WIZCHIP+14.w]
 700                     ; 184    WIZCHIP_CRITICAL_EXIT();
 702  018e 92cd0a        	call	[_WIZCHIP+10.w]
 704                     ; 185 }
 707  0191 5b05          	addw	sp,#5
 708  0193 81            	ret
 770                     ; 188 uint16_t getSn_TX_FSR(uint8_t sn)
 770                     ; 189 {
 771                     	switch	.text
 772  0194               _getSn_TX_FSR:
 774  0194 88            	push	a
 775  0195 5206          	subw	sp,#6
 776       00000006      OFST:	set	6
 779                     ; 190    uint16_t val=0,val1=0;
 781  0197 5f            	clrw	x
 782  0198 1f03          	ldw	(OFST-3,sp),x
 786                     ; 191    uint8_t  retry = 100; /* guard against SPI-noise causing an unstable read forever */
 788  019a a664          	ld	a,#100
 789  019c 6b02          	ld	(OFST-4,sp),a
 791  019e               L752:
 792                     ; 195       val1 = WIZCHIP_READ(Sn_TX_FSR(sn));
 794  019e 7b07          	ld	a,(OFST+1,sp)
 795  01a0 97            	ld	xl,a
 796  01a1 a604          	ld	a,#4
 797  01a3 42            	mul	x,a
 798  01a4 58            	sllw	x
 799  01a5 58            	sllw	x
 800  01a6 58            	sllw	x
 801  01a7 1c2008        	addw	x,#8200
 802  01aa cd0000        	call	c_itolx
 804  01ad be02          	ldw	x,c_lreg+2
 805  01af 89            	pushw	x
 806  01b0 be00          	ldw	x,c_lreg
 807  01b2 89            	pushw	x
 808  01b3 cd0000        	call	_WIZCHIP_READ
 810  01b6 5b04          	addw	sp,#4
 811  01b8 5f            	clrw	x
 812  01b9 97            	ld	xl,a
 813  01ba 1f05          	ldw	(OFST-1,sp),x
 815                     ; 196       val1 = (val1 << 8) + WIZCHIP_READ(WIZCHIP_OFFSET_INC(Sn_TX_FSR(sn),1));
 817  01bc 7b07          	ld	a,(OFST+1,sp)
 818  01be 97            	ld	xl,a
 819  01bf a604          	ld	a,#4
 820  01c1 42            	mul	x,a
 821  01c2 58            	sllw	x
 822  01c3 58            	sllw	x
 823  01c4 58            	sllw	x
 824  01c5 1c2108        	addw	x,#8456
 825  01c8 cd0000        	call	c_itolx
 827  01cb be02          	ldw	x,c_lreg+2
 828  01cd 89            	pushw	x
 829  01ce be00          	ldw	x,c_lreg
 830  01d0 89            	pushw	x
 831  01d1 cd0000        	call	_WIZCHIP_READ
 833  01d4 5b04          	addw	sp,#4
 834  01d6 6b01          	ld	(OFST-5,sp),a
 836  01d8 1e05          	ldw	x,(OFST-1,sp)
 837  01da 4f            	clr	a
 838  01db 02            	rlwa	x,a
 839  01dc 01            	rrwa	x,a
 840  01dd 1b01          	add	a,(OFST-5,sp)
 841  01df 2401          	jrnc	L61
 842  01e1 5c            	incw	x
 843  01e2               L61:
 844  01e2 02            	rlwa	x,a
 845  01e3 1f05          	ldw	(OFST-1,sp),x
 846  01e5 01            	rrwa	x,a
 848                     ; 197       if (val1 != 0)
 850  01e6 1e05          	ldw	x,(OFST-1,sp)
 851  01e8 2748          	jreq	L162
 852                     ; 199         val = WIZCHIP_READ(Sn_TX_FSR(sn));
 854  01ea 7b07          	ld	a,(OFST+1,sp)
 855  01ec 97            	ld	xl,a
 856  01ed a604          	ld	a,#4
 857  01ef 42            	mul	x,a
 858  01f0 58            	sllw	x
 859  01f1 58            	sllw	x
 860  01f2 58            	sllw	x
 861  01f3 1c2008        	addw	x,#8200
 862  01f6 cd0000        	call	c_itolx
 864  01f9 be02          	ldw	x,c_lreg+2
 865  01fb 89            	pushw	x
 866  01fc be00          	ldw	x,c_lreg
 867  01fe 89            	pushw	x
 868  01ff cd0000        	call	_WIZCHIP_READ
 870  0202 5b04          	addw	sp,#4
 871  0204 5f            	clrw	x
 872  0205 97            	ld	xl,a
 873  0206 1f03          	ldw	(OFST-3,sp),x
 875                     ; 200         val = (val << 8) + WIZCHIP_READ(WIZCHIP_OFFSET_INC(Sn_TX_FSR(sn),1));
 877  0208 7b07          	ld	a,(OFST+1,sp)
 878  020a 97            	ld	xl,a
 879  020b a604          	ld	a,#4
 880  020d 42            	mul	x,a
 881  020e 58            	sllw	x
 882  020f 58            	sllw	x
 883  0210 58            	sllw	x
 884  0211 1c2108        	addw	x,#8456
 885  0214 cd0000        	call	c_itolx
 887  0217 be02          	ldw	x,c_lreg+2
 888  0219 89            	pushw	x
 889  021a be00          	ldw	x,c_lreg
 890  021c 89            	pushw	x
 891  021d cd0000        	call	_WIZCHIP_READ
 893  0220 5b04          	addw	sp,#4
 894  0222 6b01          	ld	(OFST-5,sp),a
 896  0224 1e03          	ldw	x,(OFST-3,sp)
 897  0226 4f            	clr	a
 898  0227 02            	rlwa	x,a
 899  0228 01            	rrwa	x,a
 900  0229 1b01          	add	a,(OFST-5,sp)
 901  022b 2401          	jrnc	L02
 902  022d 5c            	incw	x
 903  022e               L02:
 904  022e 02            	rlwa	x,a
 905  022f 1f03          	ldw	(OFST-3,sp),x
 906  0231 01            	rrwa	x,a
 908  0232               L162:
 909                     ; 202    }while ((val != val1) && (--retry));
 911  0232 1e03          	ldw	x,(OFST-3,sp)
 912  0234 1305          	cpw	x,(OFST-1,sp)
 913  0236 2707          	jreq	L762
 915  0238 0a02          	dec	(OFST-4,sp)
 917  023a 2703          	jreq	L22
 918  023c cc019e        	jp	L752
 919  023f               L22:
 920  023f               L762:
 921                     ; 203    return val;
 923  023f 1e03          	ldw	x,(OFST-3,sp)
 926  0241 5b07          	addw	sp,#7
 927  0243 81            	ret
 989                     ; 207 uint16_t getSn_RX_RSR(uint8_t sn)
 989                     ; 208 {
 990                     	switch	.text
 991  0244               _getSn_RX_RSR:
 993  0244 88            	push	a
 994  0245 5206          	subw	sp,#6
 995       00000006      OFST:	set	6
 998                     ; 209    uint16_t val=0,val1=0;
1000  0247 5f            	clrw	x
1001  0248 1f03          	ldw	(OFST-3,sp),x
1005                     ; 210    uint8_t  retry = 100; /* guard against SPI-noise causing an unstable read forever */
1007  024a a664          	ld	a,#100
1008  024c 6b02          	ld	(OFST-4,sp),a
1010  024e               L323:
1011                     ; 214       val1 = WIZCHIP_READ(Sn_RX_RSR(sn));
1013  024e 7b07          	ld	a,(OFST+1,sp)
1014  0250 97            	ld	xl,a
1015  0251 a604          	ld	a,#4
1016  0253 42            	mul	x,a
1017  0254 58            	sllw	x
1018  0255 58            	sllw	x
1019  0256 58            	sllw	x
1020  0257 1c2608        	addw	x,#9736
1021  025a cd0000        	call	c_itolx
1023  025d be02          	ldw	x,c_lreg+2
1024  025f 89            	pushw	x
1025  0260 be00          	ldw	x,c_lreg
1026  0262 89            	pushw	x
1027  0263 cd0000        	call	_WIZCHIP_READ
1029  0266 5b04          	addw	sp,#4
1030  0268 5f            	clrw	x
1031  0269 97            	ld	xl,a
1032  026a 1f05          	ldw	(OFST-1,sp),x
1034                     ; 215       val1 = (val1 << 8) + WIZCHIP_READ(WIZCHIP_OFFSET_INC(Sn_RX_RSR(sn),1));
1036  026c 7b07          	ld	a,(OFST+1,sp)
1037  026e 97            	ld	xl,a
1038  026f a604          	ld	a,#4
1039  0271 42            	mul	x,a
1040  0272 58            	sllw	x
1041  0273 58            	sllw	x
1042  0274 58            	sllw	x
1043  0275 1c2708        	addw	x,#9992
1044  0278 cd0000        	call	c_itolx
1046  027b be02          	ldw	x,c_lreg+2
1047  027d 89            	pushw	x
1048  027e be00          	ldw	x,c_lreg
1049  0280 89            	pushw	x
1050  0281 cd0000        	call	_WIZCHIP_READ
1052  0284 5b04          	addw	sp,#4
1053  0286 6b01          	ld	(OFST-5,sp),a
1055  0288 1e05          	ldw	x,(OFST-1,sp)
1056  028a 4f            	clr	a
1057  028b 02            	rlwa	x,a
1058  028c 01            	rrwa	x,a
1059  028d 1b01          	add	a,(OFST-5,sp)
1060  028f 2401          	jrnc	L62
1061  0291 5c            	incw	x
1062  0292               L62:
1063  0292 02            	rlwa	x,a
1064  0293 1f05          	ldw	(OFST-1,sp),x
1065  0295 01            	rrwa	x,a
1067                     ; 216       if (val1 != 0)
1069  0296 1e05          	ldw	x,(OFST-1,sp)
1070  0298 2748          	jreq	L523
1071                     ; 218         val = WIZCHIP_READ(Sn_RX_RSR(sn));
1073  029a 7b07          	ld	a,(OFST+1,sp)
1074  029c 97            	ld	xl,a
1075  029d a604          	ld	a,#4
1076  029f 42            	mul	x,a
1077  02a0 58            	sllw	x
1078  02a1 58            	sllw	x
1079  02a2 58            	sllw	x
1080  02a3 1c2608        	addw	x,#9736
1081  02a6 cd0000        	call	c_itolx
1083  02a9 be02          	ldw	x,c_lreg+2
1084  02ab 89            	pushw	x
1085  02ac be00          	ldw	x,c_lreg
1086  02ae 89            	pushw	x
1087  02af cd0000        	call	_WIZCHIP_READ
1089  02b2 5b04          	addw	sp,#4
1090  02b4 5f            	clrw	x
1091  02b5 97            	ld	xl,a
1092  02b6 1f03          	ldw	(OFST-3,sp),x
1094                     ; 219         val = (val << 8) + WIZCHIP_READ(WIZCHIP_OFFSET_INC(Sn_RX_RSR(sn),1));
1096  02b8 7b07          	ld	a,(OFST+1,sp)
1097  02ba 97            	ld	xl,a
1098  02bb a604          	ld	a,#4
1099  02bd 42            	mul	x,a
1100  02be 58            	sllw	x
1101  02bf 58            	sllw	x
1102  02c0 58            	sllw	x
1103  02c1 1c2708        	addw	x,#9992
1104  02c4 cd0000        	call	c_itolx
1106  02c7 be02          	ldw	x,c_lreg+2
1107  02c9 89            	pushw	x
1108  02ca be00          	ldw	x,c_lreg
1109  02cc 89            	pushw	x
1110  02cd cd0000        	call	_WIZCHIP_READ
1112  02d0 5b04          	addw	sp,#4
1113  02d2 6b01          	ld	(OFST-5,sp),a
1115  02d4 1e03          	ldw	x,(OFST-3,sp)
1116  02d6 4f            	clr	a
1117  02d7 02            	rlwa	x,a
1118  02d8 01            	rrwa	x,a
1119  02d9 1b01          	add	a,(OFST-5,sp)
1120  02db 2401          	jrnc	L03
1121  02dd 5c            	incw	x
1122  02de               L03:
1123  02de 02            	rlwa	x,a
1124  02df 1f03          	ldw	(OFST-3,sp),x
1125  02e1 01            	rrwa	x,a
1127  02e2               L523:
1128                     ; 221    }while ((val != val1) && (--retry));
1130  02e2 1e03          	ldw	x,(OFST-3,sp)
1131  02e4 1305          	cpw	x,(OFST-1,sp)
1132  02e6 2707          	jreq	L333
1134  02e8 0a02          	dec	(OFST-4,sp)
1136  02ea 2703          	jreq	L23
1137  02ec cc024e        	jp	L323
1138  02ef               L23:
1139  02ef               L333:
1140                     ; 222    return val;
1142  02ef 1e03          	ldw	x,(OFST-3,sp)
1145  02f1 5b07          	addw	sp,#7
1146  02f3 81            	ret
1220                     ; 225 void wiz_send_data(uint8_t sn, uint8_t *wizdata, uint16_t len)
1220                     ; 226 {
1221                     	switch	.text
1222  02f4               _wiz_send_data:
1224  02f4 88            	push	a
1225  02f5 520a          	subw	sp,#10
1226       0000000a      OFST:	set	10
1229                     ; 227    uint16_t ptr = 0;
1231                     ; 228    uint32_t addrsel = 0;
1233                     ; 230    if(len == 0)  return;
1235  02f7 1e10          	ldw	x,(OFST+6,sp)
1236  02f9 2603          	jrne	L24
1237  02fb cc03c1        	jp	L04
1238  02fe               L24:
1241                     ; 231    ptr = getSn_TX_WR(sn);
1243  02fe 7b0b          	ld	a,(OFST+1,sp)
1244  0300 97            	ld	xl,a
1245  0301 a604          	ld	a,#4
1246  0303 42            	mul	x,a
1247  0304 58            	sllw	x
1248  0305 58            	sllw	x
1249  0306 58            	sllw	x
1250  0307 1c2508        	addw	x,#9480
1251  030a cd0000        	call	c_itolx
1253  030d be02          	ldw	x,c_lreg+2
1254  030f 89            	pushw	x
1255  0310 be00          	ldw	x,c_lreg
1256  0312 89            	pushw	x
1257  0313 cd0000        	call	_WIZCHIP_READ
1259  0316 5b04          	addw	sp,#4
1260  0318 6b04          	ld	(OFST-6,sp),a
1262  031a 7b0b          	ld	a,(OFST+1,sp)
1263  031c 97            	ld	xl,a
1264  031d a604          	ld	a,#4
1265  031f 42            	mul	x,a
1266  0320 58            	sllw	x
1267  0321 58            	sllw	x
1268  0322 58            	sllw	x
1269  0323 1c2408        	addw	x,#9224
1270  0326 cd0000        	call	c_itolx
1272  0329 be02          	ldw	x,c_lreg+2
1273  032b 89            	pushw	x
1274  032c be00          	ldw	x,c_lreg
1275  032e 89            	pushw	x
1276  032f cd0000        	call	_WIZCHIP_READ
1278  0332 5b04          	addw	sp,#4
1279  0334 5f            	clrw	x
1280  0335 97            	ld	xl,a
1281  0336 4f            	clr	a
1282  0337 02            	rlwa	x,a
1283  0338 01            	rrwa	x,a
1284  0339 1b04          	add	a,(OFST-6,sp)
1285  033b 2401          	jrnc	L63
1286  033d 5c            	incw	x
1287  033e               L63:
1288  033e 02            	rlwa	x,a
1289  033f 1f09          	ldw	(OFST-1,sp),x
1290  0341 01            	rrwa	x,a
1292                     ; 234    addrsel = ((uint32_t)ptr << 8) + (WIZCHIP_TXBUF_BLOCK(sn) << 3);
1294  0342 7b0b          	ld	a,(OFST+1,sp)
1295  0344 97            	ld	xl,a
1296  0345 a604          	ld	a,#4
1297  0347 42            	mul	x,a
1298  0348 58            	sllw	x
1299  0349 58            	sllw	x
1300  034a 58            	sllw	x
1301  034b 1c0010        	addw	x,#16
1302  034e cd0000        	call	c_itolx
1304  0351 96            	ldw	x,sp
1305  0352 1c0001        	addw	x,#OFST-9
1306  0355 cd0000        	call	c_rtol
1309  0358 1e09          	ldw	x,(OFST-1,sp)
1310  035a 90ae0100      	ldw	y,#256
1311  035e cd0000        	call	c_umul
1313  0361 96            	ldw	x,sp
1314  0362 1c0001        	addw	x,#OFST-9
1315  0365 cd0000        	call	c_ladd
1317  0368 96            	ldw	x,sp
1318  0369 1c0005        	addw	x,#OFST-5
1319  036c cd0000        	call	c_rtol
1322                     ; 236    WIZCHIP_WRITE_BUF(addrsel,wizdata, len);
1324  036f 1e10          	ldw	x,(OFST+6,sp)
1325  0371 89            	pushw	x
1326  0372 1e10          	ldw	x,(OFST+6,sp)
1327  0374 89            	pushw	x
1328  0375 1e0b          	ldw	x,(OFST+1,sp)
1329  0377 89            	pushw	x
1330  0378 1e0b          	ldw	x,(OFST+1,sp)
1331  037a 89            	pushw	x
1332  037b cd0120        	call	_WIZCHIP_WRITE_BUF
1334  037e 5b08          	addw	sp,#8
1335                     ; 238    ptr += len;
1337  0380 1e09          	ldw	x,(OFST-1,sp)
1338  0382 72fb10        	addw	x,(OFST+6,sp)
1339  0385 1f09          	ldw	(OFST-1,sp),x
1341                     ; 239    setSn_TX_WR(sn,ptr);
1343  0387 7b09          	ld	a,(OFST-1,sp)
1344  0389 88            	push	a
1345  038a 7b0c          	ld	a,(OFST+2,sp)
1346  038c 97            	ld	xl,a
1347  038d a604          	ld	a,#4
1348  038f 42            	mul	x,a
1349  0390 58            	sllw	x
1350  0391 58            	sllw	x
1351  0392 58            	sllw	x
1352  0393 1c2408        	addw	x,#9224
1353  0396 cd0000        	call	c_itolx
1355  0399 be02          	ldw	x,c_lreg+2
1356  039b 89            	pushw	x
1357  039c be00          	ldw	x,c_lreg
1358  039e 89            	pushw	x
1359  039f cd0055        	call	_WIZCHIP_WRITE
1361  03a2 5b05          	addw	sp,#5
1364  03a4 7b0a          	ld	a,(OFST+0,sp)
1365  03a6 88            	push	a
1366  03a7 7b0c          	ld	a,(OFST+2,sp)
1367  03a9 97            	ld	xl,a
1368  03aa a604          	ld	a,#4
1369  03ac 42            	mul	x,a
1370  03ad 58            	sllw	x
1371  03ae 58            	sllw	x
1372  03af 58            	sllw	x
1373  03b0 1c2508        	addw	x,#9480
1374  03b3 cd0000        	call	c_itolx
1376  03b6 be02          	ldw	x,c_lreg+2
1377  03b8 89            	pushw	x
1378  03b9 be00          	ldw	x,c_lreg
1379  03bb 89            	pushw	x
1380  03bc cd0055        	call	_WIZCHIP_WRITE
1382  03bf 5b05          	addw	sp,#5
1383                     ; 240 }
1384  03c1               L04:
1388  03c1 5b0b          	addw	sp,#11
1389  03c3 81            	ret
1463                     ; 242 void wiz_recv_data(uint8_t sn, uint8_t *wizdata, uint16_t len)
1463                     ; 243 {
1464                     	switch	.text
1465  03c4               _wiz_recv_data:
1467  03c4 88            	push	a
1468  03c5 520a          	subw	sp,#10
1469       0000000a      OFST:	set	10
1472                     ; 244    uint16_t ptr = 0;
1474                     ; 245    uint32_t addrsel = 0;
1476                     ; 247    if(len == 0) return;
1478  03c7 1e10          	ldw	x,(OFST+6,sp)
1479  03c9 2603          	jrne	L25
1480  03cb cc0491        	jp	L05
1481  03ce               L25:
1484                     ; 248    ptr = getSn_RX_RD(sn);
1486  03ce 7b0b          	ld	a,(OFST+1,sp)
1487  03d0 97            	ld	xl,a
1488  03d1 a604          	ld	a,#4
1489  03d3 42            	mul	x,a
1490  03d4 58            	sllw	x
1491  03d5 58            	sllw	x
1492  03d6 58            	sllw	x
1493  03d7 1c2908        	addw	x,#10504
1494  03da cd0000        	call	c_itolx
1496  03dd be02          	ldw	x,c_lreg+2
1497  03df 89            	pushw	x
1498  03e0 be00          	ldw	x,c_lreg
1499  03e2 89            	pushw	x
1500  03e3 cd0000        	call	_WIZCHIP_READ
1502  03e6 5b04          	addw	sp,#4
1503  03e8 6b04          	ld	(OFST-6,sp),a
1505  03ea 7b0b          	ld	a,(OFST+1,sp)
1506  03ec 97            	ld	xl,a
1507  03ed a604          	ld	a,#4
1508  03ef 42            	mul	x,a
1509  03f0 58            	sllw	x
1510  03f1 58            	sllw	x
1511  03f2 58            	sllw	x
1512  03f3 1c2808        	addw	x,#10248
1513  03f6 cd0000        	call	c_itolx
1515  03f9 be02          	ldw	x,c_lreg+2
1516  03fb 89            	pushw	x
1517  03fc be00          	ldw	x,c_lreg
1518  03fe 89            	pushw	x
1519  03ff cd0000        	call	_WIZCHIP_READ
1521  0402 5b04          	addw	sp,#4
1522  0404 5f            	clrw	x
1523  0405 97            	ld	xl,a
1524  0406 4f            	clr	a
1525  0407 02            	rlwa	x,a
1526  0408 01            	rrwa	x,a
1527  0409 1b04          	add	a,(OFST-6,sp)
1528  040b 2401          	jrnc	L64
1529  040d 5c            	incw	x
1530  040e               L64:
1531  040e 02            	rlwa	x,a
1532  040f 1f09          	ldw	(OFST-1,sp),x
1533  0411 01            	rrwa	x,a
1535                     ; 251    addrsel = ((uint32_t)ptr << 8) + (WIZCHIP_RXBUF_BLOCK(sn) << 3);
1537  0412 7b0b          	ld	a,(OFST+1,sp)
1538  0414 97            	ld	xl,a
1539  0415 a604          	ld	a,#4
1540  0417 42            	mul	x,a
1541  0418 58            	sllw	x
1542  0419 58            	sllw	x
1543  041a 58            	sllw	x
1544  041b 1c0018        	addw	x,#24
1545  041e cd0000        	call	c_itolx
1547  0421 96            	ldw	x,sp
1548  0422 1c0001        	addw	x,#OFST-9
1549  0425 cd0000        	call	c_rtol
1552  0428 1e09          	ldw	x,(OFST-1,sp)
1553  042a 90ae0100      	ldw	y,#256
1554  042e cd0000        	call	c_umul
1556  0431 96            	ldw	x,sp
1557  0432 1c0001        	addw	x,#OFST-9
1558  0435 cd0000        	call	c_ladd
1560  0438 96            	ldw	x,sp
1561  0439 1c0005        	addw	x,#OFST-5
1562  043c cd0000        	call	c_rtol
1565                     ; 253    WIZCHIP_READ_BUF(addrsel, wizdata, len);
1567  043f 1e10          	ldw	x,(OFST+6,sp)
1568  0441 89            	pushw	x
1569  0442 1e10          	ldw	x,(OFST+6,sp)
1570  0444 89            	pushw	x
1571  0445 1e0b          	ldw	x,(OFST+1,sp)
1572  0447 89            	pushw	x
1573  0448 1e0b          	ldw	x,(OFST+1,sp)
1574  044a 89            	pushw	x
1575  044b cd00ae        	call	_WIZCHIP_READ_BUF
1577  044e 5b08          	addw	sp,#8
1578                     ; 254    ptr += len;
1580  0450 1e09          	ldw	x,(OFST-1,sp)
1581  0452 72fb10        	addw	x,(OFST+6,sp)
1582  0455 1f09          	ldw	(OFST-1,sp),x
1584                     ; 256    setSn_RX_RD(sn,ptr);
1586  0457 7b09          	ld	a,(OFST-1,sp)
1587  0459 88            	push	a
1588  045a 7b0c          	ld	a,(OFST+2,sp)
1589  045c 97            	ld	xl,a
1590  045d a604          	ld	a,#4
1591  045f 42            	mul	x,a
1592  0460 58            	sllw	x
1593  0461 58            	sllw	x
1594  0462 58            	sllw	x
1595  0463 1c2808        	addw	x,#10248
1596  0466 cd0000        	call	c_itolx
1598  0469 be02          	ldw	x,c_lreg+2
1599  046b 89            	pushw	x
1600  046c be00          	ldw	x,c_lreg
1601  046e 89            	pushw	x
1602  046f cd0055        	call	_WIZCHIP_WRITE
1604  0472 5b05          	addw	sp,#5
1607  0474 7b0a          	ld	a,(OFST+0,sp)
1608  0476 88            	push	a
1609  0477 7b0c          	ld	a,(OFST+2,sp)
1610  0479 97            	ld	xl,a
1611  047a a604          	ld	a,#4
1612  047c 42            	mul	x,a
1613  047d 58            	sllw	x
1614  047e 58            	sllw	x
1615  047f 58            	sllw	x
1616  0480 1c2908        	addw	x,#10504
1617  0483 cd0000        	call	c_itolx
1619  0486 be02          	ldw	x,c_lreg+2
1620  0488 89            	pushw	x
1621  0489 be00          	ldw	x,c_lreg
1622  048b 89            	pushw	x
1623  048c cd0055        	call	_WIZCHIP_WRITE
1625  048f 5b05          	addw	sp,#5
1626                     ; 257 }
1627  0491               L05:
1631  0491 5b0b          	addw	sp,#11
1632  0493 81            	ret
1645                     	xdef	_wiz_recv_data
1646                     	xdef	_wiz_send_data
1647                     	xdef	_getSn_RX_RSR
1648                     	xdef	_getSn_TX_FSR
1649                     	xdef	_WIZCHIP_WRITE_BUF
1650                     	xdef	_WIZCHIP_READ_BUF
1651                     	xdef	_WIZCHIP_WRITE
1652                     	xdef	_WIZCHIP_READ
1653                     	xref.b	_WIZCHIP
1654                     	xref.b	c_lreg
1655                     	xref.b	c_x
1656                     	xref.b	c_y
1675                     	xref	c_ladd
1676                     	xref	c_rtol
1677                     	xref	c_umul
1678                     	xref	c_itolx
1679                     	end
