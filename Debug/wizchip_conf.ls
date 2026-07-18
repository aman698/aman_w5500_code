   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.13.3 - 22 May 2025
   3                     ; Generator (Limited) V4.6.6 - 07 Jan 2026
  42                     ; 67 void 	  wizchip_cris_enter(void)           {}
  44                     	switch	.text
  45  0000               _wizchip_cris_enter:
  52  0000 81            	ret
  75                     ; 75 void 	  wizchip_cris_exit(void)          {}
  76                     	switch	.text
  77  0001               _wizchip_cris_exit:
  84  0001 81            	ret
 107                     ; 83 void 	wizchip_cs_select(void)            {}
 108                     	switch	.text
 109  0002               _wizchip_cs_select:
 116  0002 81            	ret
 140                     ; 91 void 	wizchip_cs_deselect(void)          {}
 141                     	switch	.text
 142  0003               _wizchip_cs_deselect:
 149  0003 81            	ret
 184                     ; 100 iodata_t wizchip_bus_readdata(uint32_t AddrSel) { return * ((volatile iodata_t *)((ptrdiff_t) AddrSel)); }
 185                     	switch	.text
 186  0004               _wizchip_bus_readdata:
 188       00000000      OFST:	set	0
 193  0004 1e05          	ldw	x,(OFST+5,sp)
 194  0006 f6            	ld	a,(x)
 197  0007 81            	ret
 241                     ; 109 void 	wizchip_bus_writedata(uint32_t AddrSel, iodata_t wb)  { *((volatile iodata_t*)((ptrdiff_t)AddrSel)) = wb; }
 242                     	switch	.text
 243  0008               _wizchip_bus_writedata:
 245       00000000      OFST:	set	0
 250  0008 7b07          	ld	a,(OFST+7,sp)
 251  000a 1e05          	ldw	x,(OFST+5,sp)
 252  000c f7            	ld	(x),a
 256  000d 81            	ret
 280                     ; 117 uint8_t wizchip_spi_readbyte(void)        {return 0;}
 281                     	switch	.text
 282  000e               _wizchip_spi_readbyte:
 288  000e 4f            	clr	a
 291  000f 81            	ret
 326                     ; 125 void 	wizchip_spi_writebyte(uint8_t wb) {}
 327                     	switch	.text
 328  0010               _wizchip_spi_writebyte:
 335  0010 81            	ret
 371                     ; 133 void 	wizchip_spi_readburst(uint8_t* pBuf, uint16_t len) 	{}
 372                     	switch	.text
 373  0011               _wizchip_spi_readburst:
 380  0011 81            	ret
 416                     ; 141 void 	wizchip_spi_writeburst(uint8_t* pBuf, uint16_t len) {}
 417                     	switch	.text
 418  0012               _wizchip_spi_writeburst:
 425  0012 81            	ret
 428                     	bsct
 429  0000               _WIZCHIP:
 430  0000 0201          	dc.w	513
 431  0002 57            	dc.b	87
 432  0003 35            	dc.b	53
 433  0004 35            	dc.b	53
 434  0005 30            	dc.b	48
 435  0006 30            	dc.b	48
 436  0007 00            	dc.b	0
 438  0008 0000          	dc.w	_wizchip_cris_enter
 440  000a 0001          	dc.w	_wizchip_cris_exit
 442  000c 0002          	dc.w	_wizchip_cs_select
 444  000e 0003          	dc.w	_wizchip_cs_deselect
 446  0010 0004          	dc.w	_wizchip_bus_readdata
 448  0012 0008          	dc.w	_wizchip_bus_writedata
 449  0014 00000000      	ds.b	4
 500                     ; 186 void reg_wizchip_cs_cbfunc(void(*cs_sel)(void), void(*cs_desel)(void))
 500                     ; 187 {
 501                     	switch	.text
 502  0013               _reg_wizchip_cs_cbfunc:
 504  0013 89            	pushw	x
 505       00000000      OFST:	set	0
 508                     ; 188    if(!cs_sel || !cs_desel)
 510  0014 a30000        	cpw	x,#0
 511  0017 2704          	jreq	L322
 513  0019 1e05          	ldw	x,(OFST+5,sp)
 514  001b 260c          	jrne	L122
 515  001d               L322:
 516                     ; 190       WIZCHIP.CS._select   = wizchip_cs_select;
 518  001d ae0002        	ldw	x,#_wizchip_cs_select
 519  0020 bf0c          	ldw	_WIZCHIP+12,x
 520                     ; 191       WIZCHIP.CS._deselect = wizchip_cs_deselect;
 522  0022 ae0003        	ldw	x,#_wizchip_cs_deselect
 523  0025 bf0e          	ldw	_WIZCHIP+14,x
 525  0027               L522:
 526                     ; 198 }
 529  0027 85            	popw	x
 530  0028 81            	ret
 531  0029               L122:
 532                     ; 195       WIZCHIP.CS._select   = cs_sel;
 534  0029 1e01          	ldw	x,(OFST+1,sp)
 535  002b bf0c          	ldw	_WIZCHIP+12,x
 536                     ; 196       WIZCHIP.CS._deselect = cs_desel;
 538  002d 1e05          	ldw	x,(OFST+5,sp)
 539  002f bf0e          	ldw	_WIZCHIP+14,x
 540  0031 20f4          	jra	L522
 593                     ; 200 void reg_wizchip_spi_cbfunc(uint8_t (*spi_rb)(void), void (*spi_wb)(uint8_t wb))
 593                     ; 201 {
 594                     	switch	.text
 595  0033               _reg_wizchip_spi_cbfunc:
 597  0033 89            	pushw	x
 598       00000000      OFST:	set	0
 601  0034               L352:
 602                     ; 202    while(!(WIZCHIP.if_mode & _WIZCHIP_IO_MODE_SPI_));
 604  0034 b600          	ld	a,_WIZCHIP
 605  0036 a502          	bcp	a,#2
 606  0038 27fa          	jreq	L352
 607                     ; 204    if(!spi_rb || !spi_wb)
 609  003a 1e01          	ldw	x,(OFST+1,sp)
 610  003c 2704          	jreq	L162
 612  003e 1e05          	ldw	x,(OFST+5,sp)
 613  0040 260c          	jrne	L752
 614  0042               L162:
 615                     ; 206       WIZCHIP.IF._SPI._read_byte   = wizchip_spi_readbyte;
 617  0042 ae000e        	ldw	x,#_wizchip_spi_readbyte
 618  0045 bf10          	ldw	_WIZCHIP+16,x
 619                     ; 207       WIZCHIP.IF._SPI._write_byte  = wizchip_spi_writebyte;
 621  0047 ae0010        	ldw	x,#_wizchip_spi_writebyte
 622  004a bf12          	ldw	_WIZCHIP+18,x
 624  004c               L362:
 625                     ; 214 }
 628  004c 85            	popw	x
 629  004d 81            	ret
 630  004e               L752:
 631                     ; 211       WIZCHIP.IF._SPI._read_byte   = spi_rb;
 633  004e 1e01          	ldw	x,(OFST+1,sp)
 634  0050 bf10          	ldw	_WIZCHIP+16,x
 635                     ; 212       WIZCHIP.IF._SPI._write_byte  = spi_wb;
 637  0052 1e05          	ldw	x,(OFST+5,sp)
 638  0054 bf12          	ldw	_WIZCHIP+18,x
 639  0056 20f4          	jra	L362
 708                     ; 216 void wizchip_sw_reset(void)
 708                     ; 217 {
 709                     	switch	.text
 710  0058               _wizchip_sw_reset:
 712  0058 5212          	subw	sp,#18
 713       00000012      OFST:	set	18
 716                     ; 226    getSHAR(mac);
 718  005a ae0006        	ldw	x,#6
 719  005d 89            	pushw	x
 720  005e 96            	ldw	x,sp
 721  005f 1c000f        	addw	x,#OFST-3
 722  0062 89            	pushw	x
 723  0063 ae0900        	ldw	x,#2304
 724  0066 89            	pushw	x
 725  0067 ae0000        	ldw	x,#0
 726  006a 89            	pushw	x
 727  006b cd0000        	call	_WIZCHIP_READ_BUF
 729  006e 5b08          	addw	sp,#8
 730                     ; 227    getGAR(gw);  getSUBR(sn);  getSIPR(sip);
 732  0070 ae0004        	ldw	x,#4
 733  0073 89            	pushw	x
 734  0074 96            	ldw	x,sp
 735  0075 1c0003        	addw	x,#OFST-15
 736  0078 89            	pushw	x
 737  0079 ae0100        	ldw	x,#256
 738  007c 89            	pushw	x
 739  007d ae0000        	ldw	x,#0
 740  0080 89            	pushw	x
 741  0081 cd0000        	call	_WIZCHIP_READ_BUF
 743  0084 5b08          	addw	sp,#8
 746  0086 ae0004        	ldw	x,#4
 747  0089 89            	pushw	x
 748  008a 96            	ldw	x,sp
 749  008b 1c0007        	addw	x,#OFST-11
 750  008e 89            	pushw	x
 751  008f ae0500        	ldw	x,#1280
 752  0092 89            	pushw	x
 753  0093 ae0000        	ldw	x,#0
 754  0096 89            	pushw	x
 755  0097 cd0000        	call	_WIZCHIP_READ_BUF
 757  009a 5b08          	addw	sp,#8
 760  009c ae0004        	ldw	x,#4
 761  009f 89            	pushw	x
 762  00a0 96            	ldw	x,sp
 763  00a1 1c000b        	addw	x,#OFST-7
 764  00a4 89            	pushw	x
 765  00a5 ae0f00        	ldw	x,#3840
 766  00a8 89            	pushw	x
 767  00a9 ae0000        	ldw	x,#0
 768  00ac 89            	pushw	x
 769  00ad cd0000        	call	_WIZCHIP_READ_BUF
 771  00b0 5b08          	addw	sp,#8
 772                     ; 228    setMR(MR_RST);
 774  00b2 4b80          	push	#128
 775  00b4 ae0000        	ldw	x,#0
 776  00b7 89            	pushw	x
 777  00b8 ae0000        	ldw	x,#0
 778  00bb 89            	pushw	x
 779  00bc cd0000        	call	_WIZCHIP_WRITE
 781  00bf 5b05          	addw	sp,#5
 782                     ; 229    getMR(); // for delay
 784  00c1 ae0000        	ldw	x,#0
 785  00c4 89            	pushw	x
 786  00c5 ae0000        	ldw	x,#0
 787  00c8 89            	pushw	x
 788  00c9 cd0000        	call	_WIZCHIP_READ
 790  00cc 5b04          	addw	sp,#4
 791                     ; 235    setSHAR(mac);
 793  00ce ae0006        	ldw	x,#6
 794  00d1 89            	pushw	x
 795  00d2 96            	ldw	x,sp
 796  00d3 1c000f        	addw	x,#OFST-3
 797  00d6 89            	pushw	x
 798  00d7 ae0900        	ldw	x,#2304
 799  00da 89            	pushw	x
 800  00db ae0000        	ldw	x,#0
 801  00de 89            	pushw	x
 802  00df cd0000        	call	_WIZCHIP_WRITE_BUF
 804  00e2 5b08          	addw	sp,#8
 805                     ; 236    setGAR(gw);
 807  00e4 ae0004        	ldw	x,#4
 808  00e7 89            	pushw	x
 809  00e8 96            	ldw	x,sp
 810  00e9 1c0003        	addw	x,#OFST-15
 811  00ec 89            	pushw	x
 812  00ed ae0100        	ldw	x,#256
 813  00f0 89            	pushw	x
 814  00f1 ae0000        	ldw	x,#0
 815  00f4 89            	pushw	x
 816  00f5 cd0000        	call	_WIZCHIP_WRITE_BUF
 818  00f8 5b08          	addw	sp,#8
 819                     ; 237    setSUBR(sn);
 821  00fa ae0004        	ldw	x,#4
 822  00fd 89            	pushw	x
 823  00fe 96            	ldw	x,sp
 824  00ff 1c0007        	addw	x,#OFST-11
 825  0102 89            	pushw	x
 826  0103 ae0500        	ldw	x,#1280
 827  0106 89            	pushw	x
 828  0107 ae0000        	ldw	x,#0
 829  010a 89            	pushw	x
 830  010b cd0000        	call	_WIZCHIP_WRITE_BUF
 832  010e 5b08          	addw	sp,#8
 833                     ; 238    setSIPR(sip);
 835  0110 ae0004        	ldw	x,#4
 836  0113 89            	pushw	x
 837  0114 96            	ldw	x,sp
 838  0115 1c000b        	addw	x,#OFST-7
 839  0118 89            	pushw	x
 840  0119 ae0f00        	ldw	x,#3840
 841  011c 89            	pushw	x
 842  011d ae0000        	ldw	x,#0
 843  0120 89            	pushw	x
 844  0121 cd0000        	call	_WIZCHIP_WRITE_BUF
 846  0124 5b08          	addw	sp,#8
 847                     ; 239 }
 850  0126 5b12          	addw	sp,#18
 851  0128 81            	ret
 916                     ; 241 int8_t wizchip_init(uint8_t* txsize, uint8_t* rxsize)
 916                     ; 242 {
 917                     	switch	.text
 918  0129               _wizchip_init:
 920  0129 89            	pushw	x
 921  012a 89            	pushw	x
 922       00000002      OFST:	set	2
 925                     ; 244    int8_t tmp = 0;
 927                     ; 245    wizchip_sw_reset();
 929  012b cd0058        	call	_wizchip_sw_reset
 931                     ; 246    if(txsize)
 933  012e 1e03          	ldw	x,(OFST+1,sp)
 934  0130 275e          	jreq	L153
 935                     ; 248       tmp = 0;
 937  0132 0f01          	clr	(OFST-1,sp)
 939                     ; 259       for(i = 0 ; i < _WIZCHIP_SOCK_NUM_; i++)
 941  0134 0f02          	clr	(OFST+0,sp)
 943  0136               L353:
 944                     ; 261          tmp += txsize[i];
 946  0136 7b02          	ld	a,(OFST+0,sp)
 947  0138 5f            	clrw	x
 948  0139 4d            	tnz	a
 949  013a 2a01          	jrpl	L04
 950  013c 53            	cplw	x
 951  013d               L04:
 952  013d 97            	ld	xl,a
 953  013e 72fb03        	addw	x,(OFST+1,sp)
 954  0141 7b01          	ld	a,(OFST-1,sp)
 955  0143 fb            	add	a,(x)
 956  0144 6b01          	ld	(OFST-1,sp),a
 958                     ; 262          if(tmp > 16) return -1;
 960  0146 9c            	rvf
 961  0147 7b01          	ld	a,(OFST-1,sp)
 962  0149 a111          	cp	a,#17
 963  014b 2f04          	jrslt	L163
 966  014d a6ff          	ld	a,#255
 968  014f 2060          	jra	L45
 969  0151               L163:
 970                     ; 259       for(i = 0 ; i < _WIZCHIP_SOCK_NUM_; i++)
 972  0151 0c02          	inc	(OFST+0,sp)
 976  0153 9c            	rvf
 977  0154 7b02          	ld	a,(OFST+0,sp)
 978  0156 a108          	cp	a,#8
 979  0158 2fdc          	jrslt	L353
 980                     ; 265       for(i = 0 ; i < _WIZCHIP_SOCK_NUM_; i++)
 982  015a 0f02          	clr	(OFST+0,sp)
 984  015c               L363:
 985                     ; 266          setSn_TXBUF_SIZE(i, txsize[i]);
 987  015c 7b02          	ld	a,(OFST+0,sp)
 988  015e 5f            	clrw	x
 989  015f 4d            	tnz	a
 990  0160 2a01          	jrpl	L24
 991  0162 53            	cplw	x
 992  0163               L24:
 993  0163 97            	ld	xl,a
 994  0164 72fb03        	addw	x,(OFST+1,sp)
 995  0167 f6            	ld	a,(x)
 996  0168 88            	push	a
 997  0169 7b03          	ld	a,(OFST+1,sp)
 998  016b 5f            	clrw	x
 999  016c 4d            	tnz	a
1000  016d 2a01          	jrpl	L44
1001  016f 53            	cplw	x
1002  0170               L44:
1003  0170 97            	ld	xl,a
1004  0171 58            	sllw	x
1005  0172 58            	sllw	x
1006  0173 58            	sllw	x
1007  0174 58            	sllw	x
1008  0175 58            	sllw	x
1009  0176 1c1f08        	addw	x,#7944
1010  0179 cd0000        	call	c_itolx
1012  017c be02          	ldw	x,c_lreg+2
1013  017e 89            	pushw	x
1014  017f be00          	ldw	x,c_lreg
1015  0181 89            	pushw	x
1016  0182 cd0000        	call	_WIZCHIP_WRITE
1018  0185 5b05          	addw	sp,#5
1019                     ; 265       for(i = 0 ; i < _WIZCHIP_SOCK_NUM_; i++)
1021  0187 0c02          	inc	(OFST+0,sp)
1025  0189 9c            	rvf
1026  018a 7b02          	ld	a,(OFST+0,sp)
1027  018c a108          	cp	a,#8
1028  018e 2fcc          	jrslt	L363
1029  0190               L153:
1030                     ; 268    if(rxsize)
1032  0190 1e07          	ldw	x,(OFST+5,sp)
1033  0192 275f          	jreq	L173
1034                     ; 270       tmp = 0;
1036  0194 0f01          	clr	(OFST-1,sp)
1038                     ; 280       for(i = 0 ; i < _WIZCHIP_SOCK_NUM_; i++)
1040  0196 0f02          	clr	(OFST+0,sp)
1042  0198               L373:
1043                     ; 282          tmp += rxsize[i];
1045  0198 7b02          	ld	a,(OFST+0,sp)
1046  019a 5f            	clrw	x
1047  019b 4d            	tnz	a
1048  019c 2a01          	jrpl	L64
1049  019e 53            	cplw	x
1050  019f               L64:
1051  019f 97            	ld	xl,a
1052  01a0 72fb07        	addw	x,(OFST+5,sp)
1053  01a3 7b01          	ld	a,(OFST-1,sp)
1054  01a5 fb            	add	a,(x)
1055  01a6 6b01          	ld	(OFST-1,sp),a
1057                     ; 283          if(tmp > 16) return -1;
1059  01a8 9c            	rvf
1060  01a9 7b01          	ld	a,(OFST-1,sp)
1061  01ab a111          	cp	a,#17
1062  01ad 2f05          	jrslt	L104
1065  01af a6ff          	ld	a,#255
1067  01b1               L45:
1069  01b1 5b04          	addw	sp,#4
1070  01b3 81            	ret
1071  01b4               L104:
1072                     ; 280       for(i = 0 ; i < _WIZCHIP_SOCK_NUM_; i++)
1074  01b4 0c02          	inc	(OFST+0,sp)
1078  01b6 9c            	rvf
1079  01b7 7b02          	ld	a,(OFST+0,sp)
1080  01b9 a108          	cp	a,#8
1081  01bb 2fdb          	jrslt	L373
1082                     ; 287       for(i = 0 ; i < _WIZCHIP_SOCK_NUM_; i++)
1084  01bd 0f02          	clr	(OFST+0,sp)
1086  01bf               L304:
1087                     ; 288          setSn_RXBUF_SIZE(i, rxsize[i]);
1089  01bf 7b02          	ld	a,(OFST+0,sp)
1090  01c1 5f            	clrw	x
1091  01c2 4d            	tnz	a
1092  01c3 2a01          	jrpl	L05
1093  01c5 53            	cplw	x
1094  01c6               L05:
1095  01c6 97            	ld	xl,a
1096  01c7 72fb07        	addw	x,(OFST+5,sp)
1097  01ca f6            	ld	a,(x)
1098  01cb 88            	push	a
1099  01cc 7b03          	ld	a,(OFST+1,sp)
1100  01ce 5f            	clrw	x
1101  01cf 4d            	tnz	a
1102  01d0 2a01          	jrpl	L25
1103  01d2 53            	cplw	x
1104  01d3               L25:
1105  01d3 97            	ld	xl,a
1106  01d4 58            	sllw	x
1107  01d5 58            	sllw	x
1108  01d6 58            	sllw	x
1109  01d7 58            	sllw	x
1110  01d8 58            	sllw	x
1111  01d9 1c1e08        	addw	x,#7688
1112  01dc cd0000        	call	c_itolx
1114  01df be02          	ldw	x,c_lreg+2
1115  01e1 89            	pushw	x
1116  01e2 be00          	ldw	x,c_lreg
1117  01e4 89            	pushw	x
1118  01e5 cd0000        	call	_WIZCHIP_WRITE
1120  01e8 5b05          	addw	sp,#5
1121                     ; 287       for(i = 0 ; i < _WIZCHIP_SOCK_NUM_; i++)
1123  01ea 0c02          	inc	(OFST+0,sp)
1127  01ec 9c            	rvf
1128  01ed 7b02          	ld	a,(OFST+0,sp)
1129  01ef a108          	cp	a,#8
1130  01f1 2fcc          	jrslt	L304
1131  01f3               L173:
1132                     ; 290    return 0;
1134  01f3 4f            	clr	a
1136  01f4 20bb          	jra	L45
1263                     ; 293 void wizchip_setnetinfo(wiz_NetInfo* pnetinfo)
1263                     ; 294 {
1264                     	switch	.text
1265  01f6               _wizchip_setnetinfo:
1267  01f6 89            	pushw	x
1268       00000000      OFST:	set	0
1271                     ; 295    setSHAR(pnetinfo->mac);
1273  01f7 ae0006        	ldw	x,#6
1274  01fa 89            	pushw	x
1275  01fb 1e03          	ldw	x,(OFST+3,sp)
1276  01fd 89            	pushw	x
1277  01fe ae0900        	ldw	x,#2304
1278  0201 89            	pushw	x
1279  0202 ae0000        	ldw	x,#0
1280  0205 89            	pushw	x
1281  0206 cd0000        	call	_WIZCHIP_WRITE_BUF
1283  0209 5b08          	addw	sp,#8
1284                     ; 296    setGAR(pnetinfo->gw);
1286  020b ae0004        	ldw	x,#4
1287  020e 89            	pushw	x
1288  020f 1e03          	ldw	x,(OFST+3,sp)
1289  0211 1c000e        	addw	x,#14
1290  0214 89            	pushw	x
1291  0215 ae0100        	ldw	x,#256
1292  0218 89            	pushw	x
1293  0219 ae0000        	ldw	x,#0
1294  021c 89            	pushw	x
1295  021d cd0000        	call	_WIZCHIP_WRITE_BUF
1297  0220 5b08          	addw	sp,#8
1298                     ; 297    setSUBR(pnetinfo->sn);
1300  0222 ae0004        	ldw	x,#4
1301  0225 89            	pushw	x
1302  0226 1e03          	ldw	x,(OFST+3,sp)
1303  0228 1c000a        	addw	x,#10
1304  022b 89            	pushw	x
1305  022c ae0500        	ldw	x,#1280
1306  022f 89            	pushw	x
1307  0230 ae0000        	ldw	x,#0
1308  0233 89            	pushw	x
1309  0234 cd0000        	call	_WIZCHIP_WRITE_BUF
1311  0237 5b08          	addw	sp,#8
1312                     ; 298    setSIPR(pnetinfo->ip);
1314  0239 ae0004        	ldw	x,#4
1315  023c 89            	pushw	x
1316  023d 1e03          	ldw	x,(OFST+3,sp)
1317  023f 1c0006        	addw	x,#6
1318  0242 89            	pushw	x
1319  0243 ae0f00        	ldw	x,#3840
1320  0246 89            	pushw	x
1321  0247 ae0000        	ldw	x,#0
1322  024a 89            	pushw	x
1323  024b cd0000        	call	_WIZCHIP_WRITE_BUF
1325  024e 5b08          	addw	sp,#8
1326                     ; 299    _DNS_[0] = pnetinfo->dns[0];
1328  0250 1e01          	ldw	x,(OFST+1,sp)
1329  0252 e612          	ld	a,(18,x)
1330  0254 b701          	ld	L371__DNS_,a
1331                     ; 300    _DNS_[1] = pnetinfo->dns[1];
1333  0256 1e01          	ldw	x,(OFST+1,sp)
1334  0258 e613          	ld	a,(19,x)
1335  025a b702          	ld	L371__DNS_+1,a
1336                     ; 301    _DNS_[2] = pnetinfo->dns[2];
1338  025c 1e01          	ldw	x,(OFST+1,sp)
1339  025e e614          	ld	a,(20,x)
1340  0260 b703          	ld	L371__DNS_+2,a
1341                     ; 302    _DNS_[3] = pnetinfo->dns[3];
1343  0262 1e01          	ldw	x,(OFST+1,sp)
1344  0264 e615          	ld	a,(21,x)
1345  0266 b704          	ld	L371__DNS_+3,a
1346                     ; 303    _DHCP_   = pnetinfo->dhcp;
1348  0268 1e01          	ldw	x,(OFST+1,sp)
1349  026a e616          	ld	a,(22,x)
1350  026c b700          	ld	L571__DHCP_,a
1351                     ; 304 }
1354  026e 85            	popw	x
1355  026f 81            	ret
1619                     	switch	.ubsct
1620  0000               L571__DHCP_:
1621  0000 00            	ds.b	1
1622  0001               L371__DNS_:
1623  0001 00000000      	ds.b	4
1624                     	xdef	_wizchip_spi_writeburst
1625                     	xdef	_wizchip_spi_readburst
1626                     	xdef	_wizchip_spi_writebyte
1627                     	xdef	_wizchip_spi_readbyte
1628                     	xdef	_wizchip_bus_writedata
1629                     	xdef	_wizchip_bus_readdata
1630                     	xdef	_wizchip_cs_deselect
1631                     	xdef	_wizchip_cs_select
1632                     	xdef	_wizchip_cris_exit
1633                     	xdef	_wizchip_cris_enter
1634                     	xdef	_wizchip_setnetinfo
1635                     	xdef	_wizchip_init
1636                     	xdef	_wizchip_sw_reset
1637                     	xdef	_reg_wizchip_spi_cbfunc
1638                     	xdef	_reg_wizchip_cs_cbfunc
1639                     	xdef	_WIZCHIP
1640                     	xref	_WIZCHIP_WRITE_BUF
1641                     	xref	_WIZCHIP_READ_BUF
1642                     	xref	_WIZCHIP_WRITE
1643                     	xref	_WIZCHIP_READ
1644                     	xref.b	c_lreg
1664                     	xref	c_itolx
1665                     	end
