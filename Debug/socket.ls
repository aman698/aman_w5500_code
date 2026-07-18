   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.13.3 - 22 May 2025
   3                     ; Generator (Limited) V4.6.6 - 07 Jan 2026
  14                     	bsct
  15  0000               L3_sock_any_port:
  16  0000 c000          	dc.w	-16384
  17  0002               L5_sock_io_mode:
  18  0002 0000          	dc.w	0
  19  0004               L7_sock_is_sending:
  20  0004 0000          	dc.w	0
  21  0006               L11_sock_remained_size:
  22  0006 0000          	dc.w	0
  23  0008 000000000000  	ds.b	14
  24  0016               _sock_pack_info:
  25  0016 00            	dc.b	0
  26  0017 000000000000  	ds.b	7
 129                     ; 27 int8_t socket(uint8_t sn, uint8_t protocol, uint16_t port, uint8_t flag) {
 131                     	switch	.text
 132  0000               _socket:
 134  0000 89            	pushw	x
 135  0001 5204          	subw	sp,#4
 136       00000004      OFST:	set	4
 139                     ; 28     CHECK_SOCKNUM();
 141  0003 7b05          	ld	a,(OFST+1,sp)
 142  0005 a108          	cp	a,#8
 143  0007 2504          	jrult	L701
 146  0009 a6ff          	ld	a,#255
 148  000b 200e          	jra	L22
 149  000d               L701:
 150                     ; 29     switch(protocol) {
 152  000d 7b06          	ld	a,(OFST+2,sp)
 154                     ; 39         default:
 154                     ; 40             return SOCKERR_SOCKMODE;
 155  000f 4a            	dec	a
 156  0010 270c          	jreq	L31
 157  0012 4a            	dec	a
 158  0013 272c          	jreq	L311
 159  0015 a002          	sub	a,#2
 160  0017 2728          	jreq	L311
 161  0019               L71:
 164  0019 a6fb          	ld	a,#251
 166  001b               L22:
 168  001b 5b06          	addw	sp,#6
 169  001d 81            	ret
 170  001e               L31:
 171                     ; 33                 getSIPR((uint8_t*)&taddr);
 173  001e ae0004        	ldw	x,#4
 174  0021 89            	pushw	x
 175  0022 96            	ldw	x,sp
 176  0023 1c0003        	addw	x,#OFST-1
 177  0026 89            	pushw	x
 178  0027 ae0f00        	ldw	x,#3840
 179  002a 89            	pushw	x
 180  002b ae0000        	ldw	x,#0
 181  002e 89            	pushw	x
 182  002f cd0000        	call	_WIZCHIP_READ_BUF
 184  0032 5b08          	addw	sp,#8
 185                     ; 34                 if(taddr == 0) return SOCKERR_SOCKINIT;
 187  0034 96            	ldw	x,sp
 188  0035 1c0001        	addw	x,#OFST-3
 189  0038 cd0000        	call	c_lzmp
 191  003b 2604          	jrne	L311
 194  003d a6fd          	ld	a,#253
 196  003f 20da          	jra	L22
 197  0041               L51:
 198                     ; 36         case Sn_MR_UDP:
 198                     ; 37         case Sn_MR_MACRAW:
 198                     ; 38             break;
 200  0041               L311:
 201                     ; 42     if((flag & 0x04) != 0) return SOCKERR_SOCKFLAG; // Invalid flag for W5500
 203  0041 7b0b          	ld	a,(OFST+7,sp)
 204  0043 a504          	bcp	a,#4
 205  0045 2704          	jreq	L711
 208  0047 a6fa          	ld	a,#250
 210  0049 20d0          	jra	L22
 211  004b               L711:
 212                     ; 44     if(flag != 0) {
 214  004b 0d0b          	tnz	(OFST+7,sp)
 215  004d 2734          	jreq	L121
 216                     ; 45         switch(protocol) {
 218  004f 7b06          	ld	a,(OFST+2,sp)
 220                     ; 57             default:
 220                     ; 58                 break;
 221  0051 4a            	dec	a
 222  0052 2705          	jreq	L12
 223  0054 4a            	dec	a
 224  0055 270c          	jreq	L32
 225  0057 202a          	jra	L121
 226  0059               L12:
 227                     ; 46             case Sn_MR_TCP:
 227                     ; 47                 if((flag & (SF_TCP_NODELAY|SF_IO_NONBLOCK))==0) return SOCKERR_SOCKFLAG;
 229  0059 7b0b          	ld	a,(OFST+7,sp)
 230  005b a521          	bcp	a,#33
 231  005d 2624          	jrne	L121
 234  005f a6fa          	ld	a,#250
 236  0061 20b8          	jra	L22
 237  0063               L32:
 238                     ; 49             case Sn_MR_UDP:
 238                     ; 50                 if(flag & SF_IGMP_VER2) {
 240  0063 7b0b          	ld	a,(OFST+7,sp)
 241  0065 a520          	bcp	a,#32
 242  0067 270a          	jreq	L131
 243                     ; 51                     if((flag & SF_MULTI_ENABLE)==0) return SOCKERR_SOCKFLAG;
 245  0069 7b0b          	ld	a,(OFST+7,sp)
 246  006b a580          	bcp	a,#128
 247  006d 2604          	jrne	L131
 250  006f a6fa          	ld	a,#250
 252  0071 20a8          	jra	L22
 253  0073               L131:
 254                     ; 53                 if(flag & SF_UNI_BLOCK) {
 256  0073 7b0b          	ld	a,(OFST+7,sp)
 257  0075 a510          	bcp	a,#16
 258  0077 270a          	jreq	L121
 259                     ; 54                     if((flag & SF_MULTI_ENABLE) == 0) return SOCKERR_SOCKFLAG;
 261  0079 7b0b          	ld	a,(OFST+7,sp)
 262  007b a580          	bcp	a,#128
 263  007d 2604          	jrne	L121
 266  007f a6fa          	ld	a,#250
 268  0081 2098          	jra	L22
 269  0083               L52:
 270                     ; 57             default:
 270                     ; 58                 break;
 272  0083               L521:
 273  0083               L121:
 274                     ; 61     close(sn);
 276  0083 7b05          	ld	a,(OFST+1,sp)
 277  0085 cd01da        	call	_close
 279                     ; 62     setSn_MR(sn, (protocol | (flag & 0xF0)));
 281  0088 7b0b          	ld	a,(OFST+7,sp)
 282  008a a4f0          	and	a,#240
 283  008c 1a06          	or	a,(OFST+2,sp)
 284  008e 88            	push	a
 285  008f 7b06          	ld	a,(OFST+2,sp)
 286  0091 97            	ld	xl,a
 287  0092 a604          	ld	a,#4
 288  0094 42            	mul	x,a
 289  0095 58            	sllw	x
 290  0096 58            	sllw	x
 291  0097 58            	sllw	x
 292  0098 1c0008        	addw	x,#8
 293  009b cd0000        	call	c_itolx
 295  009e be02          	ldw	x,c_lreg+2
 296  00a0 89            	pushw	x
 297  00a1 be00          	ldw	x,c_lreg
 298  00a3 89            	pushw	x
 299  00a4 cd0000        	call	_WIZCHIP_WRITE
 301  00a7 5b05          	addw	sp,#5
 302                     ; 63     if(!port) {
 304  00a9 1e09          	ldw	x,(OFST+5,sp)
 305  00ab 2618          	jrne	L141
 306                     ; 64         port = sock_any_port++;
 308  00ad be00          	ldw	x,L3_sock_any_port
 309  00af 1c0001        	addw	x,#1
 310  00b2 bf00          	ldw	L3_sock_any_port,x
 311  00b4 1d0001        	subw	x,#1
 312  00b7 1f09          	ldw	(OFST+5,sp),x
 313                     ; 65         if(sock_any_port == 0xFFF0) sock_any_port = SOCK_ANY_PORT_NUM;
 315  00b9 be00          	ldw	x,L3_sock_any_port
 316  00bb a3fff0        	cpw	x,#65520
 317  00be 2605          	jrne	L141
 320  00c0 aec000        	ldw	x,#49152
 321  00c3 bf00          	ldw	L3_sock_any_port,x
 322  00c5               L141:
 323                     ; 67     setSn_PORT(sn, port);
 325  00c5 7b09          	ld	a,(OFST+5,sp)
 326  00c7 88            	push	a
 327  00c8 7b06          	ld	a,(OFST+2,sp)
 328  00ca 97            	ld	xl,a
 329  00cb a604          	ld	a,#4
 330  00cd 42            	mul	x,a
 331  00ce 58            	sllw	x
 332  00cf 58            	sllw	x
 333  00d0 58            	sllw	x
 334  00d1 1c0408        	addw	x,#1032
 335  00d4 cd0000        	call	c_itolx
 337  00d7 be02          	ldw	x,c_lreg+2
 338  00d9 89            	pushw	x
 339  00da be00          	ldw	x,c_lreg
 340  00dc 89            	pushw	x
 341  00dd cd0000        	call	_WIZCHIP_WRITE
 343  00e0 5b05          	addw	sp,#5
 346  00e2 7b0a          	ld	a,(OFST+6,sp)
 347  00e4 88            	push	a
 348  00e5 7b06          	ld	a,(OFST+2,sp)
 349  00e7 97            	ld	xl,a
 350  00e8 a604          	ld	a,#4
 351  00ea 42            	mul	x,a
 352  00eb 58            	sllw	x
 353  00ec 58            	sllw	x
 354  00ed 58            	sllw	x
 355  00ee 1c0508        	addw	x,#1288
 356  00f1 cd0000        	call	c_itolx
 358  00f4 be02          	ldw	x,c_lreg+2
 359  00f6 89            	pushw	x
 360  00f7 be00          	ldw	x,c_lreg
 361  00f9 89            	pushw	x
 362  00fa cd0000        	call	_WIZCHIP_WRITE
 364  00fd 5b05          	addw	sp,#5
 365                     ; 68     setSn_CR(sn, Sn_CR_OPEN);
 368  00ff 4b01          	push	#1
 369  0101 7b06          	ld	a,(OFST+2,sp)
 370  0103 97            	ld	xl,a
 371  0104 a604          	ld	a,#4
 372  0106 42            	mul	x,a
 373  0107 58            	sllw	x
 374  0108 58            	sllw	x
 375  0109 58            	sllw	x
 376  010a 1c0108        	addw	x,#264
 377  010d cd0000        	call	c_itolx
 379  0110 be02          	ldw	x,c_lreg+2
 380  0112 89            	pushw	x
 381  0113 be00          	ldw	x,c_lreg
 382  0115 89            	pushw	x
 383  0116 cd0000        	call	_WIZCHIP_WRITE
 385  0119 5b05          	addw	sp,#5
 386                     ; 69     WAIT_WHILE(getSn_CR(sn), SOCKERR_TIMEOUT);
 388  011b ae0bb8        	ldw	x,#3000
 389  011e 1f03          	ldw	(OFST-1,sp),x
 392  0120 200f          	jra	L551
 393  0122               L151:
 396  0122 1e03          	ldw	x,(OFST-1,sp)
 397  0124 1d0001        	subw	x,#1
 398  0127 1f03          	ldw	(OFST-1,sp),x
 400  0129 2606          	jrne	L551
 403  012b a6f3          	ld	a,#243
 405  012d ac1b001b      	jpf	L22
 406  0131               L551:
 409  0131 7b05          	ld	a,(OFST+1,sp)
 410  0133 97            	ld	xl,a
 411  0134 a604          	ld	a,#4
 412  0136 42            	mul	x,a
 413  0137 58            	sllw	x
 414  0138 58            	sllw	x
 415  0139 58            	sllw	x
 416  013a 1c0108        	addw	x,#264
 417  013d cd0000        	call	c_itolx
 419  0140 be02          	ldw	x,c_lreg+2
 420  0142 89            	pushw	x
 421  0143 be00          	ldw	x,c_lreg
 422  0145 89            	pushw	x
 423  0146 cd0000        	call	_WIZCHIP_READ
 425  0149 5b04          	addw	sp,#4
 426  014b 4d            	tnz	a
 427  014c 26d4          	jrne	L151
 428                     ; 70     sock_io_mode &= ~(1 << sn);
 430  014e ae0001        	ldw	x,#1
 431  0151 7b05          	ld	a,(OFST+1,sp)
 432  0153 4d            	tnz	a
 433  0154 2704          	jreq	L6
 434  0156               L01:
 435  0156 58            	sllw	x
 436  0157 4a            	dec	a
 437  0158 26fc          	jrne	L01
 438  015a               L6:
 439  015a 53            	cplw	x
 440  015b 01            	rrwa	x,a
 441  015c b403          	and	a,L5_sock_io_mode+1
 442  015e 01            	rrwa	x,a
 443  015f b402          	and	a,L5_sock_io_mode
 444  0161 01            	rrwa	x,a
 445  0162 bf02          	ldw	L5_sock_io_mode,x
 446                     ; 71     sock_io_mode |= ((flag & SF_IO_NONBLOCK) << sn);
 448  0164 7b0b          	ld	a,(OFST+7,sp)
 449  0166 a401          	and	a,#1
 450  0168 5f            	clrw	x
 451  0169 97            	ld	xl,a
 452  016a 7b05          	ld	a,(OFST+1,sp)
 453  016c 4d            	tnz	a
 454  016d 2704          	jreq	L21
 455  016f               L41:
 456  016f 58            	sllw	x
 457  0170 4a            	dec	a
 458  0171 26fc          	jrne	L41
 459  0173               L21:
 460  0173 01            	rrwa	x,a
 461  0174 ba03          	or	a,L5_sock_io_mode+1
 462  0176 01            	rrwa	x,a
 463  0177 ba02          	or	a,L5_sock_io_mode
 464  0179 01            	rrwa	x,a
 465  017a bf02          	ldw	L5_sock_io_mode,x
 466                     ; 72     sock_is_sending &= ~(1 << sn);
 468  017c ae0001        	ldw	x,#1
 469  017f 7b05          	ld	a,(OFST+1,sp)
 470  0181 4d            	tnz	a
 471  0182 2704          	jreq	L61
 472  0184               L02:
 473  0184 58            	sllw	x
 474  0185 4a            	dec	a
 475  0186 26fc          	jrne	L02
 476  0188               L61:
 477  0188 53            	cplw	x
 478  0189 01            	rrwa	x,a
 479  018a b405          	and	a,L7_sock_is_sending+1
 480  018c 01            	rrwa	x,a
 481  018d b404          	and	a,L7_sock_is_sending
 482  018f 01            	rrwa	x,a
 483  0190 bf04          	ldw	L7_sock_is_sending,x
 484                     ; 73     sock_remained_size[sn] = 0;
 486  0192 7b05          	ld	a,(OFST+1,sp)
 487  0194 5f            	clrw	x
 488  0195 97            	ld	xl,a
 489  0196 58            	sllw	x
 490  0197 905f          	clrw	y
 491  0199 ef06          	ldw	(L11_sock_remained_size,x),y
 492                     ; 74     sock_pack_info[sn] = 0;
 494  019b 7b05          	ld	a,(OFST+1,sp)
 495  019d 5f            	clrw	x
 496  019e 97            	ld	xl,a
 497  019f 6f16          	clr	(_sock_pack_info,x)
 498                     ; 75     WAIT_WHILE(getSn_SR(sn) == SOCK_CLOSED, SOCKERR_TIMEOUT);
 500  01a1 ae0bb8        	ldw	x,#3000
 501  01a4 1f03          	ldw	(OFST-1,sp),x
 504  01a6 200f          	jra	L371
 505  01a8               L761:
 508  01a8 1e03          	ldw	x,(OFST-1,sp)
 509  01aa 1d0001        	subw	x,#1
 510  01ad 1f03          	ldw	(OFST-1,sp),x
 512  01af 2606          	jrne	L371
 515  01b1 a6f3          	ld	a,#243
 517  01b3 ac1b001b      	jpf	L22
 518  01b7               L371:
 521  01b7 7b05          	ld	a,(OFST+1,sp)
 522  01b9 97            	ld	xl,a
 523  01ba a604          	ld	a,#4
 524  01bc 42            	mul	x,a
 525  01bd 58            	sllw	x
 526  01be 58            	sllw	x
 527  01bf 58            	sllw	x
 528  01c0 1c0308        	addw	x,#776
 529  01c3 cd0000        	call	c_itolx
 531  01c6 be02          	ldw	x,c_lreg+2
 532  01c8 89            	pushw	x
 533  01c9 be00          	ldw	x,c_lreg
 534  01cb 89            	pushw	x
 535  01cc cd0000        	call	_WIZCHIP_READ
 537  01cf 5b04          	addw	sp,#4
 538  01d1 4d            	tnz	a
 539  01d2 27d4          	jreq	L761
 540                     ; 76     return (int8_t)sn;
 542  01d4 7b05          	ld	a,(OFST+1,sp)
 544  01d6 ac1b001b      	jpf	L22
 602                     ; 79 int8_t close(uint8_t sn) {
 603                     	switch	.text
 604  01da               _close:
 606  01da 88            	push	a
 607  01db 89            	pushw	x
 608       00000002      OFST:	set	2
 611                     ; 80     CHECK_SOCKNUM();
 613  01dc 7b03          	ld	a,(OFST+1,sp)
 614  01de a108          	cp	a,#8
 615  01e0 2504          	jrult	L332
 618  01e2 a6ff          	ld	a,#255
 620  01e4 202e          	jra	L63
 621  01e6               L332:
 622                     ; 81     setSn_CR(sn, Sn_CR_CLOSE);
 624  01e6 4b10          	push	#16
 625  01e8 7b04          	ld	a,(OFST+2,sp)
 626  01ea 97            	ld	xl,a
 627  01eb a604          	ld	a,#4
 628  01ed 42            	mul	x,a
 629  01ee 58            	sllw	x
 630  01ef 58            	sllw	x
 631  01f0 58            	sllw	x
 632  01f1 1c0108        	addw	x,#264
 633  01f4 cd0000        	call	c_itolx
 635  01f7 be02          	ldw	x,c_lreg+2
 636  01f9 89            	pushw	x
 637  01fa be00          	ldw	x,c_lreg
 638  01fc 89            	pushw	x
 639  01fd cd0000        	call	_WIZCHIP_WRITE
 641  0200 5b05          	addw	sp,#5
 642                     ; 82     WAIT_WHILE(getSn_CR(sn), SOCKERR_TIMEOUT);
 644  0202 ae0bb8        	ldw	x,#3000
 645  0205 1f01          	ldw	(OFST-1,sp),x
 648  0207 200e          	jra	L542
 649  0209               L142:
 652  0209 1e01          	ldw	x,(OFST-1,sp)
 653  020b 1d0001        	subw	x,#1
 654  020e 1f01          	ldw	(OFST-1,sp),x
 656  0210 2605          	jrne	L542
 659  0212 a6f3          	ld	a,#243
 661  0214               L63:
 663  0214 5b03          	addw	sp,#3
 664  0216 81            	ret
 665  0217               L542:
 668  0217 7b03          	ld	a,(OFST+1,sp)
 669  0219 97            	ld	xl,a
 670  021a a604          	ld	a,#4
 671  021c 42            	mul	x,a
 672  021d 58            	sllw	x
 673  021e 58            	sllw	x
 674  021f 58            	sllw	x
 675  0220 1c0108        	addw	x,#264
 676  0223 cd0000        	call	c_itolx
 678  0226 be02          	ldw	x,c_lreg+2
 679  0228 89            	pushw	x
 680  0229 be00          	ldw	x,c_lreg
 681  022b 89            	pushw	x
 682  022c cd0000        	call	_WIZCHIP_READ
 684  022f 5b04          	addw	sp,#4
 685  0231 4d            	tnz	a
 686  0232 26d5          	jrne	L142
 687                     ; 83     setSn_IR(sn, 0xFF);
 689  0234 4b1f          	push	#31
 690  0236 7b04          	ld	a,(OFST+2,sp)
 691  0238 97            	ld	xl,a
 692  0239 a604          	ld	a,#4
 693  023b 42            	mul	x,a
 694  023c 58            	sllw	x
 695  023d 58            	sllw	x
 696  023e 58            	sllw	x
 697  023f 1c0208        	addw	x,#520
 698  0242 cd0000        	call	c_itolx
 700  0245 be02          	ldw	x,c_lreg+2
 701  0247 89            	pushw	x
 702  0248 be00          	ldw	x,c_lreg
 703  024a 89            	pushw	x
 704  024b cd0000        	call	_WIZCHIP_WRITE
 706  024e 5b05          	addw	sp,#5
 707                     ; 84     sock_io_mode &= ~(1 << sn);
 709  0250 ae0001        	ldw	x,#1
 710  0253 7b03          	ld	a,(OFST+1,sp)
 711  0255 4d            	tnz	a
 712  0256 2704          	jreq	L62
 713  0258               L03:
 714  0258 58            	sllw	x
 715  0259 4a            	dec	a
 716  025a 26fc          	jrne	L03
 717  025c               L62:
 718  025c 53            	cplw	x
 719  025d 01            	rrwa	x,a
 720  025e b403          	and	a,L5_sock_io_mode+1
 721  0260 01            	rrwa	x,a
 722  0261 b402          	and	a,L5_sock_io_mode
 723  0263 01            	rrwa	x,a
 724  0264 bf02          	ldw	L5_sock_io_mode,x
 725                     ; 85     sock_is_sending &= ~(1 << sn);
 727  0266 ae0001        	ldw	x,#1
 728  0269 7b03          	ld	a,(OFST+1,sp)
 729  026b 4d            	tnz	a
 730  026c 2704          	jreq	L23
 731  026e               L43:
 732  026e 58            	sllw	x
 733  026f 4a            	dec	a
 734  0270 26fc          	jrne	L43
 735  0272               L23:
 736  0272 53            	cplw	x
 737  0273 01            	rrwa	x,a
 738  0274 b405          	and	a,L7_sock_is_sending+1
 739  0276 01            	rrwa	x,a
 740  0277 b404          	and	a,L7_sock_is_sending
 741  0279 01            	rrwa	x,a
 742  027a bf04          	ldw	L7_sock_is_sending,x
 743                     ; 86     sock_remained_size[sn] = 0;
 745  027c 7b03          	ld	a,(OFST+1,sp)
 746  027e 5f            	clrw	x
 747  027f 97            	ld	xl,a
 748  0280 58            	sllw	x
 749  0281 905f          	clrw	y
 750  0283 ef06          	ldw	(L11_sock_remained_size,x),y
 751                     ; 87     sock_pack_info[sn] = 0;
 753  0285 7b03          	ld	a,(OFST+1,sp)
 754  0287 5f            	clrw	x
 755  0288 97            	ld	xl,a
 756  0289 6f16          	clr	(_sock_pack_info,x)
 757                     ; 88     WAIT_WHILE(getSn_SR(sn) != SOCK_CLOSED, SOCKERR_TIMEOUT);
 759  028b ae0bb8        	ldw	x,#3000
 760  028e 1f01          	ldw	(OFST-1,sp),x
 763  0290 200f          	jra	L362
 764  0292               L752:
 767  0292 1e01          	ldw	x,(OFST-1,sp)
 768  0294 1d0001        	subw	x,#1
 769  0297 1f01          	ldw	(OFST-1,sp),x
 771  0299 2606          	jrne	L362
 774  029b a6f3          	ld	a,#243
 776  029d ac140214      	jpf	L63
 777  02a1               L362:
 780  02a1 7b03          	ld	a,(OFST+1,sp)
 781  02a3 97            	ld	xl,a
 782  02a4 a604          	ld	a,#4
 783  02a6 42            	mul	x,a
 784  02a7 58            	sllw	x
 785  02a8 58            	sllw	x
 786  02a9 58            	sllw	x
 787  02aa 1c0308        	addw	x,#776
 788  02ad cd0000        	call	c_itolx
 790  02b0 be02          	ldw	x,c_lreg+2
 791  02b2 89            	pushw	x
 792  02b3 be00          	ldw	x,c_lreg
 793  02b5 89            	pushw	x
 794  02b6 cd0000        	call	_WIZCHIP_READ
 796  02b9 5b04          	addw	sp,#4
 797  02bb 4d            	tnz	a
 798  02bc 26d4          	jrne	L752
 799                     ; 89     return SOCK_OK;
 801  02be a601          	ld	a,#1
 803  02c0 ac140214      	jpf	L63
 849                     ; 92 int8_t listen(uint8_t sn) {
 850                     	switch	.text
 851  02c4               _listen:
 853  02c4 88            	push	a
 854  02c5 89            	pushw	x
 855       00000002      OFST:	set	2
 858                     ; 93     CHECK_SOCKNUM();
 860  02c6 7b03          	ld	a,(OFST+1,sp)
 861  02c8 a108          	cp	a,#8
 862  02ca 2504          	jrult	L123
 865  02cc a6ff          	ld	a,#255
 867  02ce 2022          	jra	L24
 868  02d0               L123:
 869                     ; 94     CHECK_SOCKMODE(Sn_MR_TCP);
 871  02d0 7b03          	ld	a,(OFST+1,sp)
 872  02d2 97            	ld	xl,a
 873  02d3 a604          	ld	a,#4
 874  02d5 42            	mul	x,a
 875  02d6 58            	sllw	x
 876  02d7 58            	sllw	x
 877  02d8 58            	sllw	x
 878  02d9 1c0008        	addw	x,#8
 879  02dc cd0000        	call	c_itolx
 881  02df be02          	ldw	x,c_lreg+2
 882  02e1 89            	pushw	x
 883  02e2 be00          	ldw	x,c_lreg
 884  02e4 89            	pushw	x
 885  02e5 cd0000        	call	_WIZCHIP_READ
 887  02e8 5b04          	addw	sp,#4
 888  02ea a40f          	and	a,#15
 889  02ec a101          	cp	a,#1
 890  02ee 2705          	jreq	L723
 893  02f0 a6fb          	ld	a,#251
 895  02f2               L24:
 897  02f2 5b03          	addw	sp,#3
 898  02f4 81            	ret
 899  02f5               L723:
 900                     ; 95     CHECK_SOCKINIT();
 902  02f5 7b03          	ld	a,(OFST+1,sp)
 903  02f7 97            	ld	xl,a
 904  02f8 a604          	ld	a,#4
 905  02fa 42            	mul	x,a
 906  02fb 58            	sllw	x
 907  02fc 58            	sllw	x
 908  02fd 58            	sllw	x
 909  02fe 1c0308        	addw	x,#776
 910  0301 cd0000        	call	c_itolx
 912  0304 be02          	ldw	x,c_lreg+2
 913  0306 89            	pushw	x
 914  0307 be00          	ldw	x,c_lreg
 915  0309 89            	pushw	x
 916  030a cd0000        	call	_WIZCHIP_READ
 918  030d 5b04          	addw	sp,#4
 919  030f a113          	cp	a,#19
 920  0311 2704          	jreq	L333
 923  0313 a6fd          	ld	a,#253
 925  0315 20db          	jra	L24
 926  0317               L333:
 927                     ; 96     setSn_CR(sn, Sn_CR_LISTEN);
 929  0317 4b02          	push	#2
 930  0319 7b04          	ld	a,(OFST+2,sp)
 931  031b 97            	ld	xl,a
 932  031c a604          	ld	a,#4
 933  031e 42            	mul	x,a
 934  031f 58            	sllw	x
 935  0320 58            	sllw	x
 936  0321 58            	sllw	x
 937  0322 1c0108        	addw	x,#264
 938  0325 cd0000        	call	c_itolx
 940  0328 be02          	ldw	x,c_lreg+2
 941  032a 89            	pushw	x
 942  032b be00          	ldw	x,c_lreg
 943  032d 89            	pushw	x
 944  032e cd0000        	call	_WIZCHIP_WRITE
 946  0331 5b05          	addw	sp,#5
 947                     ; 97     WAIT_WHILE(getSn_CR(sn), SOCKERR_TIMEOUT);
 949  0333 ae0bb8        	ldw	x,#3000
 950  0336 1f01          	ldw	(OFST-1,sp),x
 953  0338 200d          	jra	L543
 954  033a               L143:
 957  033a 1e01          	ldw	x,(OFST-1,sp)
 958  033c 1d0001        	subw	x,#1
 959  033f 1f01          	ldw	(OFST-1,sp),x
 961  0341 2604          	jrne	L543
 964  0343 a6f3          	ld	a,#243
 966  0345 20ab          	jra	L24
 967  0347               L543:
 970  0347 7b03          	ld	a,(OFST+1,sp)
 971  0349 97            	ld	xl,a
 972  034a a604          	ld	a,#4
 973  034c 42            	mul	x,a
 974  034d 58            	sllw	x
 975  034e 58            	sllw	x
 976  034f 58            	sllw	x
 977  0350 1c0108        	addw	x,#264
 978  0353 cd0000        	call	c_itolx
 980  0356 be02          	ldw	x,c_lreg+2
 981  0358 89            	pushw	x
 982  0359 be00          	ldw	x,c_lreg
 983  035b 89            	pushw	x
 984  035c cd0000        	call	_WIZCHIP_READ
 986  035f 5b04          	addw	sp,#4
 987  0361 4d            	tnz	a
 988  0362 26d6          	jrne	L143
 990  0364 2009          	jra	L553
 991  0366               L353:
 992                     ; 99         close(sn);
 994  0366 7b03          	ld	a,(OFST+1,sp)
 995  0368 cd01da        	call	_close
 997                     ; 100         return SOCKERR_SOCKCLOSED;
 999  036b a6fc          	ld	a,#252
1001  036d 2083          	jra	L24
1002  036f               L553:
1003                     ; 98     while(getSn_SR(sn) != SOCK_LISTEN) {
1005  036f 7b03          	ld	a,(OFST+1,sp)
1006  0371 97            	ld	xl,a
1007  0372 a604          	ld	a,#4
1008  0374 42            	mul	x,a
1009  0375 58            	sllw	x
1010  0376 58            	sllw	x
1011  0377 58            	sllw	x
1012  0378 1c0308        	addw	x,#776
1013  037b cd0000        	call	c_itolx
1015  037e be02          	ldw	x,c_lreg+2
1016  0380 89            	pushw	x
1017  0381 be00          	ldw	x,c_lreg
1018  0383 89            	pushw	x
1019  0384 cd0000        	call	_WIZCHIP_READ
1021  0387 5b04          	addw	sp,#4
1022  0389 a114          	cp	a,#20
1023  038b 26d9          	jrne	L353
1024                     ; 102     return SOCK_OK;
1026  038d a601          	ld	a,#1
1028  038f acf202f2      	jpf	L24
1085                     ; 106 int8_t disconnect(uint8_t sn)
1085                     ; 107 {
1086                     	switch	.text
1087  0393               _disconnect:
1089  0393 88            	push	a
1090  0394 5206          	subw	sp,#6
1091       00000006      OFST:	set	6
1094                     ; 109    CHECK_SOCKNUM();
1096  0396 7b07          	ld	a,(OFST+1,sp)
1097  0398 a108          	cp	a,#8
1098  039a 2504          	jrult	L514
1101  039c a6ff          	ld	a,#255
1103  039e 2022          	jra	L65
1104  03a0               L514:
1105                     ; 110    CHECK_SOCKMODE(Sn_MR_TCP);
1107  03a0 7b07          	ld	a,(OFST+1,sp)
1108  03a2 97            	ld	xl,a
1109  03a3 a604          	ld	a,#4
1110  03a5 42            	mul	x,a
1111  03a6 58            	sllw	x
1112  03a7 58            	sllw	x
1113  03a8 58            	sllw	x
1114  03a9 1c0008        	addw	x,#8
1115  03ac cd0000        	call	c_itolx
1117  03af be02          	ldw	x,c_lreg+2
1118  03b1 89            	pushw	x
1119  03b2 be00          	ldw	x,c_lreg
1120  03b4 89            	pushw	x
1121  03b5 cd0000        	call	_WIZCHIP_READ
1123  03b8 5b04          	addw	sp,#4
1124  03ba a40f          	and	a,#15
1125  03bc a101          	cp	a,#1
1126  03be 2705          	jreq	L124
1129  03c0 a6fb          	ld	a,#251
1131  03c2               L65:
1133  03c2 5b07          	addw	sp,#7
1134  03c4 81            	ret
1135  03c5               L124:
1136                     ; 111 	setSn_CR(sn,Sn_CR_DISCON);
1138  03c5 4b08          	push	#8
1139  03c7 7b08          	ld	a,(OFST+2,sp)
1140  03c9 97            	ld	xl,a
1141  03ca a604          	ld	a,#4
1142  03cc 42            	mul	x,a
1143  03cd 58            	sllw	x
1144  03ce 58            	sllw	x
1145  03cf 58            	sllw	x
1146  03d0 1c0108        	addw	x,#264
1147  03d3 cd0000        	call	c_itolx
1149  03d6 be02          	ldw	x,c_lreg+2
1150  03d8 89            	pushw	x
1151  03d9 be00          	ldw	x,c_lreg
1152  03db 89            	pushw	x
1153  03dc cd0000        	call	_WIZCHIP_WRITE
1155  03df 5b05          	addw	sp,#5
1156                     ; 113 	WAIT_WHILE(getSn_CR(sn), SOCKERR_TIMEOUT);
1158  03e1 ae0bb8        	ldw	x,#3000
1159  03e4 1f01          	ldw	(OFST-5,sp),x
1162  03e6 200d          	jra	L334
1163  03e8               L724:
1166  03e8 1e01          	ldw	x,(OFST-5,sp)
1167  03ea 1d0001        	subw	x,#1
1168  03ed 1f01          	ldw	(OFST-5,sp),x
1170  03ef 2604          	jrne	L334
1173  03f1 a6f3          	ld	a,#243
1175  03f3 20cd          	jra	L65
1176  03f5               L334:
1179  03f5 7b07          	ld	a,(OFST+1,sp)
1180  03f7 97            	ld	xl,a
1181  03f8 a604          	ld	a,#4
1182  03fa 42            	mul	x,a
1183  03fb 58            	sllw	x
1184  03fc 58            	sllw	x
1185  03fd 58            	sllw	x
1186  03fe 1c0108        	addw	x,#264
1187  0401 cd0000        	call	c_itolx
1189  0404 be02          	ldw	x,c_lreg+2
1190  0406 89            	pushw	x
1191  0407 be00          	ldw	x,c_lreg
1192  0409 89            	pushw	x
1193  040a cd0000        	call	_WIZCHIP_READ
1195  040d 5b04          	addw	sp,#4
1196  040f 4d            	tnz	a
1197  0410 26d6          	jrne	L724
1198                     ; 114 	sock_is_sending &= ~(1<<sn);
1200  0412 ae0001        	ldw	x,#1
1201  0415 7b07          	ld	a,(OFST+1,sp)
1202  0417 4d            	tnz	a
1203  0418 2704          	jreq	L64
1204  041a               L05:
1205  041a 58            	sllw	x
1206  041b 4a            	dec	a
1207  041c 26fc          	jrne	L05
1208  041e               L64:
1209  041e 53            	cplw	x
1210  041f 01            	rrwa	x,a
1211  0420 b405          	and	a,L7_sock_is_sending+1
1212  0422 01            	rrwa	x,a
1213  0423 b404          	and	a,L7_sock_is_sending
1214  0425 01            	rrwa	x,a
1215  0426 bf04          	ldw	L7_sock_is_sending,x
1216                     ; 115    if(sock_io_mode & (1<<sn)) return SOCK_BUSY;
1218  0428 ae0001        	ldw	x,#1
1219  042b 7b07          	ld	a,(OFST+1,sp)
1220  042d 4d            	tnz	a
1221  042e 2704          	jreq	L25
1222  0430               L45:
1223  0430 58            	sllw	x
1224  0431 4a            	dec	a
1225  0432 26fc          	jrne	L45
1226  0434               L25:
1227  0434 01            	rrwa	x,a
1228  0435 b403          	and	a,L5_sock_io_mode+1
1229  0437 01            	rrwa	x,a
1230  0438 b402          	and	a,L5_sock_io_mode
1231  043a 01            	rrwa	x,a
1232  043b a30000        	cpw	x,#0
1233  043e 2705          	jreq	L144
1236  0440 4f            	clr	a
1238  0441 acc203c2      	jpf	L65
1239  0445               L144:
1240                     ; 116 	wt = 200000UL; /* backstop in case Sn_IR_TIMEOUT itself can't be read back (SPI noise) */
1242  0445 ae0d40        	ldw	x,#3392
1243  0448 1f05          	ldw	(OFST-1,sp),x
1244  044a ae0003        	ldw	x,#3
1245  044d 1f03          	ldw	(OFST-3,sp),x
1248  044f 2048          	jra	L744
1249  0451               L344:
1250                     ; 119 	   if(getSn_IR(sn) & Sn_IR_TIMEOUT)
1252  0451 7b07          	ld	a,(OFST+1,sp)
1253  0453 97            	ld	xl,a
1254  0454 a604          	ld	a,#4
1255  0456 42            	mul	x,a
1256  0457 58            	sllw	x
1257  0458 58            	sllw	x
1258  0459 58            	sllw	x
1259  045a 1c0208        	addw	x,#520
1260  045d cd0000        	call	c_itolx
1262  0460 be02          	ldw	x,c_lreg+2
1263  0462 89            	pushw	x
1264  0463 be00          	ldw	x,c_lreg
1265  0465 89            	pushw	x
1266  0466 cd0000        	call	_WIZCHIP_READ
1268  0469 5b04          	addw	sp,#4
1269  046b a41f          	and	a,#31
1270  046d a508          	bcp	a,#8
1271  046f 270b          	jreq	L354
1272                     ; 121 	      close(sn);
1274  0471 7b07          	ld	a,(OFST+1,sp)
1275  0473 cd01da        	call	_close
1277                     ; 122 	      return SOCKERR_TIMEOUT;
1279  0476 a6f3          	ld	a,#243
1281  0478 acc203c2      	jpf	L65
1282  047c               L354:
1283                     ; 124 	   if(--wt == 0)
1285  047c 96            	ldw	x,sp
1286  047d 1c0003        	addw	x,#OFST-3
1287  0480 a601          	ld	a,#1
1288  0482 cd0000        	call	c_lgsbc
1291  0485 96            	ldw	x,sp
1292  0486 1c0003        	addw	x,#OFST-3
1293  0489 cd0000        	call	c_lzmp
1295  048c 260b          	jrne	L744
1296                     ; 126 	      close(sn);
1298  048e 7b07          	ld	a,(OFST+1,sp)
1299  0490 cd01da        	call	_close
1301                     ; 127 	      return SOCKERR_TIMEOUT;
1303  0493 a6f3          	ld	a,#243
1305  0495 acc203c2      	jpf	L65
1306  0499               L744:
1307                     ; 117 	while(getSn_SR(sn) != SOCK_CLOSED)
1309  0499 7b07          	ld	a,(OFST+1,sp)
1310  049b 97            	ld	xl,a
1311  049c a604          	ld	a,#4
1312  049e 42            	mul	x,a
1313  049f 58            	sllw	x
1314  04a0 58            	sllw	x
1315  04a1 58            	sllw	x
1316  04a2 1c0308        	addw	x,#776
1317  04a5 cd0000        	call	c_itolx
1319  04a8 be02          	ldw	x,c_lreg+2
1320  04aa 89            	pushw	x
1321  04ab be00          	ldw	x,c_lreg
1322  04ad 89            	pushw	x
1323  04ae cd0000        	call	_WIZCHIP_READ
1325  04b1 5b04          	addw	sp,#4
1326  04b3 4d            	tnz	a
1327  04b4 269b          	jrne	L344
1328                     ; 130 	return SOCK_OK;
1330  04b6 a601          	ld	a,#1
1332  04b8 acc203c2      	jpf	L65
1428                     ; 133 int32_t send(uint8_t sn, uint8_t * buf, uint16_t len)
1428                     ; 134 {
1429                     	switch	.text
1430  04bc               _send:
1432  04bc 88            	push	a
1433  04bd 5205          	subw	sp,#5
1434       00000005      OFST:	set	5
1437                     ; 135    uint8_t tmp=0;
1439                     ; 136    uint16_t freesize=0;
1441                     ; 138    CHECK_SOCKNUM();
1443  04bf 7b06          	ld	a,(OFST+1,sp)
1444  04c1 a108          	cp	a,#8
1445  04c3 250c          	jrult	L335
1448  04c5 aeffff        	ldw	x,#65535
1449  04c8 bf02          	ldw	c_lreg+2,x
1450  04ca aeffff        	ldw	x,#-1
1451  04cd bf00          	ldw	c_lreg,x
1453  04cf 202a          	jra	L201
1454  04d1               L335:
1455                     ; 139    CHECK_SOCKMODE(Sn_MR_TCP);
1457  04d1 7b06          	ld	a,(OFST+1,sp)
1458  04d3 97            	ld	xl,a
1459  04d4 a604          	ld	a,#4
1460  04d6 42            	mul	x,a
1461  04d7 58            	sllw	x
1462  04d8 58            	sllw	x
1463  04d9 58            	sllw	x
1464  04da 1c0008        	addw	x,#8
1465  04dd cd0000        	call	c_itolx
1467  04e0 be02          	ldw	x,c_lreg+2
1468  04e2 89            	pushw	x
1469  04e3 be00          	ldw	x,c_lreg
1470  04e5 89            	pushw	x
1471  04e6 cd0000        	call	_WIZCHIP_READ
1473  04e9 5b04          	addw	sp,#4
1474  04eb a40f          	and	a,#15
1475  04ed a101          	cp	a,#1
1476  04ef 270d          	jreq	L145
1479  04f1 aefffb        	ldw	x,#65531
1480  04f4 bf02          	ldw	c_lreg+2,x
1481  04f6 aeffff        	ldw	x,#-1
1482  04f9 bf00          	ldw	c_lreg,x
1484  04fb               L201:
1486  04fb 5b06          	addw	sp,#6
1487  04fd 81            	ret
1488  04fe               L145:
1489                     ; 140    CHECK_SOCKDATA();
1491  04fe 1e0b          	ldw	x,(OFST+6,sp)
1492  0500 260c          	jrne	L545
1495  0502 aefff2        	ldw	x,#65522
1496  0505 bf02          	ldw	c_lreg+2,x
1497  0507 aeffff        	ldw	x,#-1
1498  050a bf00          	ldw	c_lreg,x
1500  050c 20ed          	jra	L201
1501  050e               L545:
1502                     ; 141    tmp = getSn_SR(sn);
1504  050e 7b06          	ld	a,(OFST+1,sp)
1505  0510 97            	ld	xl,a
1506  0511 a604          	ld	a,#4
1507  0513 42            	mul	x,a
1508  0514 58            	sllw	x
1509  0515 58            	sllw	x
1510  0516 58            	sllw	x
1511  0517 1c0308        	addw	x,#776
1512  051a cd0000        	call	c_itolx
1514  051d be02          	ldw	x,c_lreg+2
1515  051f 89            	pushw	x
1516  0520 be00          	ldw	x,c_lreg
1517  0522 89            	pushw	x
1518  0523 cd0000        	call	_WIZCHIP_READ
1520  0526 5b04          	addw	sp,#4
1521  0528 6b03          	ld	(OFST-2,sp),a
1523                     ; 142    if(tmp != SOCK_ESTABLISHED && tmp != SOCK_CLOSE_WAIT) return SOCKERR_SOCKSTATUS;
1525  052a 7b03          	ld	a,(OFST-2,sp)
1526  052c a117          	cp	a,#23
1527  052e 2712          	jreq	L745
1529  0530 7b03          	ld	a,(OFST-2,sp)
1530  0532 a11c          	cp	a,#28
1531  0534 270c          	jreq	L745
1534  0536 aefff9        	ldw	x,#65529
1535  0539 bf02          	ldw	c_lreg+2,x
1536  053b aeffff        	ldw	x,#-1
1537  053e bf00          	ldw	c_lreg,x
1539  0540 20b9          	jra	L201
1540  0542               L745:
1541                     ; 143    if( sock_is_sending & (1<<sn) )
1543  0542 ae0001        	ldw	x,#1
1544  0545 7b06          	ld	a,(OFST+1,sp)
1545  0547 4d            	tnz	a
1546  0548 2704          	jreq	L26
1547  054a               L46:
1548  054a 58            	sllw	x
1549  054b 4a            	dec	a
1550  054c 26fc          	jrne	L46
1551  054e               L26:
1552  054e 01            	rrwa	x,a
1553  054f b405          	and	a,L7_sock_is_sending+1
1554  0551 01            	rrwa	x,a
1555  0552 b404          	and	a,L7_sock_is_sending
1556  0554 01            	rrwa	x,a
1557  0555 a30000        	cpw	x,#0
1558  0558 2603          	jrne	L401
1559  055a cc05dc        	jp	L155
1560  055d               L401:
1561                     ; 145       tmp = getSn_IR(sn);
1563  055d 7b06          	ld	a,(OFST+1,sp)
1564  055f 97            	ld	xl,a
1565  0560 a604          	ld	a,#4
1566  0562 42            	mul	x,a
1567  0563 58            	sllw	x
1568  0564 58            	sllw	x
1569  0565 58            	sllw	x
1570  0566 1c0208        	addw	x,#520
1571  0569 cd0000        	call	c_itolx
1573  056c be02          	ldw	x,c_lreg+2
1574  056e 89            	pushw	x
1575  056f be00          	ldw	x,c_lreg
1576  0571 89            	pushw	x
1577  0572 cd0000        	call	_WIZCHIP_READ
1579  0575 5b04          	addw	sp,#4
1580  0577 a41f          	and	a,#31
1581  0579 6b03          	ld	(OFST-2,sp),a
1583                     ; 146       if(tmp & Sn_IR_SENDOK)
1585  057b 7b03          	ld	a,(OFST-2,sp)
1586  057d a510          	bcp	a,#16
1587  057f 2734          	jreq	L355
1588                     ; 148          setSn_IR(sn, Sn_IR_SENDOK);
1590  0581 4b10          	push	#16
1591  0583 7b07          	ld	a,(OFST+2,sp)
1592  0585 97            	ld	xl,a
1593  0586 a604          	ld	a,#4
1594  0588 42            	mul	x,a
1595  0589 58            	sllw	x
1596  058a 58            	sllw	x
1597  058b 58            	sllw	x
1598  058c 1c0208        	addw	x,#520
1599  058f cd0000        	call	c_itolx
1601  0592 be02          	ldw	x,c_lreg+2
1602  0594 89            	pushw	x
1603  0595 be00          	ldw	x,c_lreg
1604  0597 89            	pushw	x
1605  0598 cd0000        	call	_WIZCHIP_WRITE
1607  059b 5b05          	addw	sp,#5
1608                     ; 151          sock_is_sending &= ~(1<<sn);         
1610  059d ae0001        	ldw	x,#1
1611  05a0 7b06          	ld	a,(OFST+1,sp)
1612  05a2 4d            	tnz	a
1613  05a3 2704          	jreq	L66
1614  05a5               L07:
1615  05a5 58            	sllw	x
1616  05a6 4a            	dec	a
1617  05a7 26fc          	jrne	L07
1618  05a9               L66:
1619  05a9 53            	cplw	x
1620  05aa 01            	rrwa	x,a
1621  05ab b405          	and	a,L7_sock_is_sending+1
1622  05ad 01            	rrwa	x,a
1623  05ae b404          	and	a,L7_sock_is_sending
1624  05b0 01            	rrwa	x,a
1625  05b1 bf04          	ldw	L7_sock_is_sending,x
1627  05b3 2027          	jra	L155
1628  05b5               L355:
1629                     ; 153       else if(tmp & Sn_IR_TIMEOUT)
1631  05b5 7b03          	ld	a,(OFST-2,sp)
1632  05b7 a508          	bcp	a,#8
1633  05b9 2713          	jreq	L755
1634                     ; 155          close(sn);
1636  05bb 7b06          	ld	a,(OFST+1,sp)
1637  05bd cd01da        	call	_close
1639                     ; 156          return SOCKERR_TIMEOUT;
1641  05c0 aefff3        	ldw	x,#65523
1642  05c3 bf02          	ldw	c_lreg+2,x
1643  05c5 aeffff        	ldw	x,#-1
1644  05c8 bf00          	ldw	c_lreg,x
1646  05ca acfb04fb      	jpf	L201
1647  05ce               L755:
1648                     ; 158       else return SOCK_BUSY;
1650  05ce ae0000        	ldw	x,#0
1651  05d1 bf02          	ldw	c_lreg+2,x
1652  05d3 ae0000        	ldw	x,#0
1653  05d6 bf00          	ldw	c_lreg,x
1655  05d8 acfb04fb      	jpf	L201
1656  05dc               L155:
1657                     ; 160    freesize = getSn_TxMAX(sn);
1659  05dc 7b06          	ld	a,(OFST+1,sp)
1660  05de 97            	ld	xl,a
1661  05df a604          	ld	a,#4
1662  05e1 42            	mul	x,a
1663  05e2 58            	sllw	x
1664  05e3 58            	sllw	x
1665  05e4 58            	sllw	x
1666  05e5 1c1f08        	addw	x,#7944
1667  05e8 cd0000        	call	c_itolx
1669  05eb be02          	ldw	x,c_lreg+2
1670  05ed 89            	pushw	x
1671  05ee be00          	ldw	x,c_lreg
1672  05f0 89            	pushw	x
1673  05f1 cd0000        	call	_WIZCHIP_READ
1675  05f4 5b04          	addw	sp,#4
1676  05f6 5f            	clrw	x
1677  05f7 97            	ld	xl,a
1678  05f8 4f            	clr	a
1679  05f9 02            	rlwa	x,a
1680  05fa 58            	sllw	x
1681  05fb 58            	sllw	x
1682  05fc 1f04          	ldw	(OFST-1,sp),x
1684                     ; 161    if (len > freesize) len = freesize; // check size not to exceed MAX size.
1686  05fe 1e0b          	ldw	x,(OFST+6,sp)
1687  0600 1304          	cpw	x,(OFST-1,sp)
1688  0602 2304          	jrule	L365
1691  0604 1e04          	ldw	x,(OFST-1,sp)
1692  0606 1f0b          	ldw	(OFST+6,sp),x
1693  0608               L365:
1694                     ; 163       uint16_t wait = WIZ_REG_TIMEOUT; /* peer stopped reading -> don't wait forever for TX space */
1696  0608 ae0bb8        	ldw	x,#3000
1697  060b 1f01          	ldw	(OFST-4,sp),x
1699  060d               L565:
1700                     ; 166          freesize = getSn_TX_FSR(sn);
1702  060d 7b06          	ld	a,(OFST+1,sp)
1703  060f cd0000        	call	_getSn_TX_FSR
1705  0612 1f04          	ldw	(OFST-1,sp),x
1707                     ; 167          tmp = getSn_SR(sn);
1709  0614 7b06          	ld	a,(OFST+1,sp)
1710  0616 97            	ld	xl,a
1711  0617 a604          	ld	a,#4
1712  0619 42            	mul	x,a
1713  061a 58            	sllw	x
1714  061b 58            	sllw	x
1715  061c 58            	sllw	x
1716  061d 1c0308        	addw	x,#776
1717  0620 cd0000        	call	c_itolx
1719  0623 be02          	ldw	x,c_lreg+2
1720  0625 89            	pushw	x
1721  0626 be00          	ldw	x,c_lreg
1722  0628 89            	pushw	x
1723  0629 cd0000        	call	_WIZCHIP_READ
1725  062c 5b04          	addw	sp,#4
1726  062e 6b03          	ld	(OFST-2,sp),a
1728                     ; 168          if ((tmp != SOCK_ESTABLISHED) && (tmp != SOCK_CLOSE_WAIT))
1730  0630 7b03          	ld	a,(OFST-2,sp)
1731  0632 a117          	cp	a,#23
1732  0634 2719          	jreq	L175
1734  0636 7b03          	ld	a,(OFST-2,sp)
1735  0638 a11c          	cp	a,#28
1736  063a 2713          	jreq	L175
1737                     ; 170             close(sn);
1739  063c 7b06          	ld	a,(OFST+1,sp)
1740  063e cd01da        	call	_close
1742                     ; 171             return SOCKERR_SOCKSTATUS;
1744  0641 aefff9        	ldw	x,#65529
1745  0644 bf02          	ldw	c_lreg+2,x
1746  0646 aeffff        	ldw	x,#-1
1747  0649 bf00          	ldw	c_lreg,x
1749  064b acfb04fb      	jpf	L201
1750  064f               L175:
1751                     ; 173          if( (sock_io_mode & (1<<sn)) && (len > freesize) ) return SOCK_BUSY;
1753  064f ae0001        	ldw	x,#1
1754  0652 7b06          	ld	a,(OFST+1,sp)
1755  0654 4d            	tnz	a
1756  0655 2704          	jreq	L27
1757  0657               L47:
1758  0657 58            	sllw	x
1759  0658 4a            	dec	a
1760  0659 26fc          	jrne	L47
1761  065b               L27:
1762  065b 01            	rrwa	x,a
1763  065c b403          	and	a,L5_sock_io_mode+1
1764  065e 01            	rrwa	x,a
1765  065f b402          	and	a,L5_sock_io_mode
1766  0661 01            	rrwa	x,a
1767  0662 a30000        	cpw	x,#0
1768  0665 2714          	jreq	L375
1770  0667 1e0b          	ldw	x,(OFST+6,sp)
1771  0669 1304          	cpw	x,(OFST-1,sp)
1772  066b 230e          	jrule	L375
1775  066d ae0000        	ldw	x,#0
1776  0670 bf02          	ldw	c_lreg+2,x
1777  0672 ae0000        	ldw	x,#0
1778  0675 bf00          	ldw	c_lreg,x
1780  0677 acfb04fb      	jpf	L201
1781  067b               L375:
1782                     ; 174          if(len <= freesize) break;
1784  067b 1e0b          	ldw	x,(OFST+6,sp)
1785  067d 1304          	cpw	x,(OFST-1,sp)
1786  067f 2230          	jrugt	L575
1788                     ; 182    wiz_send_data(sn, buf, len);
1790  0681 1e0b          	ldw	x,(OFST+6,sp)
1791  0683 89            	pushw	x
1792  0684 1e0b          	ldw	x,(OFST+6,sp)
1793  0686 89            	pushw	x
1794  0687 7b0a          	ld	a,(OFST+5,sp)
1795  0689 cd0000        	call	_wiz_send_data
1797  068c 5b04          	addw	sp,#4
1798                     ; 184    setSn_CR(sn,Sn_CR_SEND);
1800  068e 4b20          	push	#32
1801  0690 7b07          	ld	a,(OFST+2,sp)
1802  0692 97            	ld	xl,a
1803  0693 a604          	ld	a,#4
1804  0695 42            	mul	x,a
1805  0696 58            	sllw	x
1806  0697 58            	sllw	x
1807  0698 58            	sllw	x
1808  0699 1c0108        	addw	x,#264
1809  069c cd0000        	call	c_itolx
1811  069f be02          	ldw	x,c_lreg+2
1812  06a1 89            	pushw	x
1813  06a2 be00          	ldw	x,c_lreg
1814  06a4 89            	pushw	x
1815  06a5 cd0000        	call	_WIZCHIP_WRITE
1817  06a8 5b05          	addw	sp,#5
1818                     ; 186    WAIT_WHILE(getSn_CR(sn), SOCKERR_TIMEOUT);
1820  06aa ae0bb8        	ldw	x,#3000
1821  06ad 1f04          	ldw	(OFST-1,sp),x
1824  06af 2036          	jra	L116
1825  06b1               L575:
1826                     ; 175          if(--wait == 0)
1828  06b1 1e01          	ldw	x,(OFST-4,sp)
1829  06b3 1d0001        	subw	x,#1
1830  06b6 1f01          	ldw	(OFST-4,sp),x
1832  06b8 2703          	jreq	L601
1833  06ba cc060d        	jp	L565
1834  06bd               L601:
1835                     ; 177             close(sn);
1837  06bd 7b06          	ld	a,(OFST+1,sp)
1838  06bf cd01da        	call	_close
1840                     ; 178             return SOCKERR_TIMEOUT;
1842  06c2 aefff3        	ldw	x,#65523
1843  06c5 bf02          	ldw	c_lreg+2,x
1844  06c7 aeffff        	ldw	x,#-1
1845  06ca bf00          	ldw	c_lreg,x
1847  06cc acfb04fb      	jpf	L201
1848  06d0               L506:
1849                     ; 186    WAIT_WHILE(getSn_CR(sn), SOCKERR_TIMEOUT);
1851  06d0 1e04          	ldw	x,(OFST-1,sp)
1852  06d2 1d0001        	subw	x,#1
1853  06d5 1f04          	ldw	(OFST-1,sp),x
1855  06d7 260e          	jrne	L116
1858  06d9 aefff3        	ldw	x,#65523
1859  06dc bf02          	ldw	c_lreg+2,x
1860  06de aeffff        	ldw	x,#-1
1861  06e1 bf00          	ldw	c_lreg,x
1863  06e3 acfb04fb      	jpf	L201
1864  06e7               L116:
1867  06e7 7b06          	ld	a,(OFST+1,sp)
1868  06e9 97            	ld	xl,a
1869  06ea a604          	ld	a,#4
1870  06ec 42            	mul	x,a
1871  06ed 58            	sllw	x
1872  06ee 58            	sllw	x
1873  06ef 58            	sllw	x
1874  06f0 1c0108        	addw	x,#264
1875  06f3 cd0000        	call	c_itolx
1877  06f6 be02          	ldw	x,c_lreg+2
1878  06f8 89            	pushw	x
1879  06f9 be00          	ldw	x,c_lreg
1880  06fb 89            	pushw	x
1881  06fc cd0000        	call	_WIZCHIP_READ
1883  06ff 5b04          	addw	sp,#4
1884  0701 4d            	tnz	a
1885  0702 26cc          	jrne	L506
1886                     ; 187    sock_is_sending |= (1 << sn);
1888  0704 ae0001        	ldw	x,#1
1889  0707 7b06          	ld	a,(OFST+1,sp)
1890  0709 4d            	tnz	a
1891  070a 2704          	jreq	L67
1892  070c               L001:
1893  070c 58            	sllw	x
1894  070d 4a            	dec	a
1895  070e 26fc          	jrne	L001
1896  0710               L67:
1897  0710 01            	rrwa	x,a
1898  0711 ba05          	or	a,L7_sock_is_sending+1
1899  0713 01            	rrwa	x,a
1900  0714 ba04          	or	a,L7_sock_is_sending
1901  0716 01            	rrwa	x,a
1902  0717 bf04          	ldw	L7_sock_is_sending,x
1903                     ; 190    return (int32_t)len;
1905  0719 1e0b          	ldw	x,(OFST+6,sp)
1906  071b cd0000        	call	c_uitolx
1909  071e acfb04fb      	jpf	L201
2005                     ; 194 int32_t recv(uint8_t sn, uint8_t * buf, uint16_t len)
2005                     ; 195 {
2006                     	switch	.text
2007  0722               _recv:
2009  0722 88            	push	a
2010  0723 5207          	subw	sp,#7
2011       00000007      OFST:	set	7
2014                     ; 196    uint8_t  tmp = 0;
2016                     ; 197    uint16_t recvsize = 0;
2018                     ; 198    CHECK_SOCKNUM();
2020  0725 7b08          	ld	a,(OFST+1,sp)
2021  0727 a108          	cp	a,#8
2022  0729 250c          	jrult	L376
2025  072b aeffff        	ldw	x,#65535
2026  072e bf02          	ldw	c_lreg+2,x
2027  0730 aeffff        	ldw	x,#-1
2028  0733 bf00          	ldw	c_lreg,x
2030  0735 202a          	jra	L611
2031  0737               L376:
2032                     ; 199    CHECK_SOCKMODE(Sn_MR_TCP);
2034  0737 7b08          	ld	a,(OFST+1,sp)
2035  0739 97            	ld	xl,a
2036  073a a604          	ld	a,#4
2037  073c 42            	mul	x,a
2038  073d 58            	sllw	x
2039  073e 58            	sllw	x
2040  073f 58            	sllw	x
2041  0740 1c0008        	addw	x,#8
2042  0743 cd0000        	call	c_itolx
2044  0746 be02          	ldw	x,c_lreg+2
2045  0748 89            	pushw	x
2046  0749 be00          	ldw	x,c_lreg
2047  074b 89            	pushw	x
2048  074c cd0000        	call	_WIZCHIP_READ
2050  074f 5b04          	addw	sp,#4
2051  0751 a40f          	and	a,#15
2052  0753 a101          	cp	a,#1
2053  0755 270d          	jreq	L107
2056  0757 aefffb        	ldw	x,#65531
2057  075a bf02          	ldw	c_lreg+2,x
2058  075c aeffff        	ldw	x,#-1
2059  075f bf00          	ldw	c_lreg,x
2061  0761               L611:
2063  0761 5b08          	addw	sp,#8
2064  0763 81            	ret
2065  0764               L107:
2066                     ; 200    CHECK_SOCKDATA();
2068  0764 1e0d          	ldw	x,(OFST+6,sp)
2069  0766 260c          	jrne	L507
2072  0768 aefff2        	ldw	x,#65522
2073  076b bf02          	ldw	c_lreg+2,x
2074  076d aeffff        	ldw	x,#-1
2075  0770 bf00          	ldw	c_lreg,x
2077  0772 20ed          	jra	L611
2078  0774               L507:
2079                     ; 202    recvsize = getSn_RxMAX(sn);
2081  0774 7b08          	ld	a,(OFST+1,sp)
2082  0776 97            	ld	xl,a
2083  0777 a604          	ld	a,#4
2084  0779 42            	mul	x,a
2085  077a 58            	sllw	x
2086  077b 58            	sllw	x
2087  077c 58            	sllw	x
2088  077d 1c1e08        	addw	x,#7688
2089  0780 cd0000        	call	c_itolx
2091  0783 be02          	ldw	x,c_lreg+2
2092  0785 89            	pushw	x
2093  0786 be00          	ldw	x,c_lreg
2094  0788 89            	pushw	x
2095  0789 cd0000        	call	_WIZCHIP_READ
2097  078c 5b04          	addw	sp,#4
2098  078e 5f            	clrw	x
2099  078f 97            	ld	xl,a
2100  0790 4f            	clr	a
2101  0791 02            	rlwa	x,a
2102  0792 58            	sllw	x
2103  0793 58            	sllw	x
2104  0794 1f06          	ldw	(OFST-1,sp),x
2106                     ; 203    if(recvsize < len) len = recvsize;
2108  0796 1e06          	ldw	x,(OFST-1,sp)
2109  0798 130d          	cpw	x,(OFST+6,sp)
2110  079a 2404          	jruge	L707
2113  079c 1e06          	ldw	x,(OFST-1,sp)
2114  079e 1f0d          	ldw	(OFST+6,sp),x
2115  07a0               L707:
2116                     ; 206          uint16_t wait = WIZ_REG_TIMEOUT;
2118  07a0 ae0bb8        	ldw	x,#3000
2119  07a3 1f03          	ldw	(OFST-4,sp),x
2121  07a5               L117:
2122                     ; 209             recvsize = getSn_RX_RSR(sn);
2124  07a5 7b08          	ld	a,(OFST+1,sp)
2125  07a7 cd0000        	call	_getSn_RX_RSR
2127  07aa 1f06          	ldw	(OFST-1,sp),x
2129                     ; 210             tmp = getSn_SR(sn);
2131  07ac 7b08          	ld	a,(OFST+1,sp)
2132  07ae 97            	ld	xl,a
2133  07af a604          	ld	a,#4
2134  07b1 42            	mul	x,a
2135  07b2 58            	sllw	x
2136  07b3 58            	sllw	x
2137  07b4 58            	sllw	x
2138  07b5 1c0308        	addw	x,#776
2139  07b8 cd0000        	call	c_itolx
2141  07bb be02          	ldw	x,c_lreg+2
2142  07bd 89            	pushw	x
2143  07be be00          	ldw	x,c_lreg
2144  07c0 89            	pushw	x
2145  07c1 cd0000        	call	_WIZCHIP_READ
2147  07c4 5b04          	addw	sp,#4
2148  07c6 6b05          	ld	(OFST-2,sp),a
2150                     ; 211             if (tmp != SOCK_ESTABLISHED)
2152  07c8 7b05          	ld	a,(OFST-2,sp)
2153  07ca a117          	cp	a,#23
2154  07cc 275e          	jreq	L517
2155                     ; 213                if(tmp == SOCK_CLOSE_WAIT)
2157  07ce 7b05          	ld	a,(OFST-2,sp)
2158  07d0 a11c          	cp	a,#28
2159  07d2 2645          	jrne	L717
2160                     ; 215                   if(recvsize != 0) break;
2162  07d4 1e06          	ldw	x,(OFST-1,sp)
2163  07d6 2703          	jreq	L021
2164  07d8 cc085a        	jp	L317
2165  07db               L021:
2168                     ; 216                   else if(getSn_TX_FSR(sn) == getSn_TxMAX(sn))
2170  07db 7b08          	ld	a,(OFST+1,sp)
2171  07dd 97            	ld	xl,a
2172  07de a604          	ld	a,#4
2173  07e0 42            	mul	x,a
2174  07e1 58            	sllw	x
2175  07e2 58            	sllw	x
2176  07e3 58            	sllw	x
2177  07e4 1c1f08        	addw	x,#7944
2178  07e7 cd0000        	call	c_itolx
2180  07ea be02          	ldw	x,c_lreg+2
2181  07ec 89            	pushw	x
2182  07ed be00          	ldw	x,c_lreg
2183  07ef 89            	pushw	x
2184  07f0 cd0000        	call	_WIZCHIP_READ
2186  07f3 5b04          	addw	sp,#4
2187  07f5 5f            	clrw	x
2188  07f6 97            	ld	xl,a
2189  07f7 4f            	clr	a
2190  07f8 02            	rlwa	x,a
2191  07f9 58            	sllw	x
2192  07fa 58            	sllw	x
2193  07fb 1f01          	ldw	(OFST-6,sp),x
2195  07fd 7b08          	ld	a,(OFST+1,sp)
2196  07ff cd0000        	call	_getSn_TX_FSR
2198  0802 1301          	cpw	x,(OFST-6,sp)
2199  0804 2626          	jrne	L517
2200                     ; 218                      close(sn);
2202  0806 7b08          	ld	a,(OFST+1,sp)
2203  0808 cd01da        	call	_close
2205                     ; 219                      return SOCKERR_SOCKSTATUS;
2207  080b aefff9        	ldw	x,#65529
2208  080e bf02          	ldw	c_lreg+2,x
2209  0810 aeffff        	ldw	x,#-1
2210  0813 bf00          	ldw	c_lreg,x
2212  0815 ac610761      	jpf	L611
2213  0819               L717:
2214                     ; 224                   close(sn);
2216  0819 7b08          	ld	a,(OFST+1,sp)
2217  081b cd01da        	call	_close
2219                     ; 225                   return SOCKERR_SOCKSTATUS;
2221  081e aefff9        	ldw	x,#65529
2222  0821 bf02          	ldw	c_lreg+2,x
2223  0823 aeffff        	ldw	x,#-1
2224  0826 bf00          	ldw	c_lreg,x
2226  0828 ac610761      	jpf	L611
2227  082c               L517:
2228                     ; 228             if((sock_io_mode & (1<<sn)) && (recvsize == 0)) return SOCK_BUSY;
2230  082c ae0001        	ldw	x,#1
2231  082f 7b08          	ld	a,(OFST+1,sp)
2232  0831 4d            	tnz	a
2233  0832 2704          	jreq	L211
2234  0834               L411:
2235  0834 58            	sllw	x
2236  0835 4a            	dec	a
2237  0836 26fc          	jrne	L411
2238  0838               L211:
2239  0838 01            	rrwa	x,a
2240  0839 b403          	and	a,L5_sock_io_mode+1
2241  083b 01            	rrwa	x,a
2242  083c b402          	and	a,L5_sock_io_mode
2243  083e 01            	rrwa	x,a
2244  083f a30000        	cpw	x,#0
2245  0842 2712          	jreq	L137
2247  0844 1e06          	ldw	x,(OFST-1,sp)
2248  0846 260e          	jrne	L137
2251  0848 ae0000        	ldw	x,#0
2252  084b bf02          	ldw	c_lreg+2,x
2253  084d ae0000        	ldw	x,#0
2254  0850 bf00          	ldw	c_lreg,x
2256  0852 ac610761      	jpf	L611
2257  0856               L137:
2258                     ; 229             if(recvsize != 0) break;
2260  0856 1e06          	ldw	x,(OFST-1,sp)
2261  0858 270c          	jreq	L337
2263  085a               L317:
2264                     ; 234    if(recvsize < len) len = recvsize;
2267  085a 1e06          	ldw	x,(OFST-1,sp)
2268  085c 130d          	cpw	x,(OFST+6,sp)
2269  085e 2420          	jruge	L737
2272  0860 1e06          	ldw	x,(OFST-1,sp)
2273  0862 1f0d          	ldw	(OFST+6,sp),x
2274  0864 201a          	jra	L737
2275  0866               L337:
2276                     ; 230             if(--wait == 0) return SOCKERR_TIMEOUT;
2278  0866 1e03          	ldw	x,(OFST-4,sp)
2279  0868 1d0001        	subw	x,#1
2280  086b 1f03          	ldw	(OFST-4,sp),x
2282  086d 2703          	jreq	L221
2283  086f cc07a5        	jp	L117
2284  0872               L221:
2287  0872 aefff3        	ldw	x,#65523
2288  0875 bf02          	ldw	c_lreg+2,x
2289  0877 aeffff        	ldw	x,#-1
2290  087a bf00          	ldw	c_lreg,x
2292  087c ac610761      	jpf	L611
2293  0880               L737:
2294                     ; 235    wiz_recv_data(sn, buf, len);
2296  0880 1e0d          	ldw	x,(OFST+6,sp)
2297  0882 89            	pushw	x
2298  0883 1e0d          	ldw	x,(OFST+6,sp)
2299  0885 89            	pushw	x
2300  0886 7b0c          	ld	a,(OFST+5,sp)
2301  0888 cd0000        	call	_wiz_recv_data
2303  088b 5b04          	addw	sp,#4
2304                     ; 236    setSn_CR(sn,Sn_CR_RECV);
2306  088d 4b40          	push	#64
2307  088f 7b09          	ld	a,(OFST+2,sp)
2308  0891 97            	ld	xl,a
2309  0892 a604          	ld	a,#4
2310  0894 42            	mul	x,a
2311  0895 58            	sllw	x
2312  0896 58            	sllw	x
2313  0897 58            	sllw	x
2314  0898 1c0108        	addw	x,#264
2315  089b cd0000        	call	c_itolx
2317  089e be02          	ldw	x,c_lreg+2
2318  08a0 89            	pushw	x
2319  08a1 be00          	ldw	x,c_lreg
2320  08a3 89            	pushw	x
2321  08a4 cd0000        	call	_WIZCHIP_WRITE
2323  08a7 5b05          	addw	sp,#5
2324                     ; 237    WAIT_WHILE(getSn_CR(sn), SOCKERR_TIMEOUT);
2326  08a9 ae0bb8        	ldw	x,#3000
2327  08ac 1f06          	ldw	(OFST-1,sp),x
2330  08ae 2017          	jra	L157
2331  08b0               L547:
2334  08b0 1e06          	ldw	x,(OFST-1,sp)
2335  08b2 1d0001        	subw	x,#1
2336  08b5 1f06          	ldw	(OFST-1,sp),x
2338  08b7 260e          	jrne	L157
2341  08b9 aefff3        	ldw	x,#65523
2342  08bc bf02          	ldw	c_lreg+2,x
2343  08be aeffff        	ldw	x,#-1
2344  08c1 bf00          	ldw	c_lreg,x
2346  08c3 ac610761      	jpf	L611
2347  08c7               L157:
2350  08c7 7b08          	ld	a,(OFST+1,sp)
2351  08c9 97            	ld	xl,a
2352  08ca a604          	ld	a,#4
2353  08cc 42            	mul	x,a
2354  08cd 58            	sllw	x
2355  08ce 58            	sllw	x
2356  08cf 58            	sllw	x
2357  08d0 1c0108        	addw	x,#264
2358  08d3 cd0000        	call	c_itolx
2360  08d6 be02          	ldw	x,c_lreg+2
2361  08d8 89            	pushw	x
2362  08d9 be00          	ldw	x,c_lreg
2363  08db 89            	pushw	x
2364  08dc cd0000        	call	_WIZCHIP_READ
2366  08df 5b04          	addw	sp,#4
2367  08e1 4d            	tnz	a
2368  08e2 26cc          	jrne	L547
2369                     ; 239    return (int32_t)len;
2371  08e4 1e0d          	ldw	x,(OFST+6,sp)
2372  08e6 cd0000        	call	c_uitolx
2375  08e9 ac610761      	jpf	L611
2437                     	xdef	_sock_pack_info
2438                     	xdef	_recv
2439                     	xdef	_send
2440                     	xdef	_disconnect
2441                     	xdef	_listen
2442                     	xdef	_close
2443                     	xdef	_socket
2444                     	xref	_wiz_recv_data
2445                     	xref	_wiz_send_data
2446                     	xref	_getSn_RX_RSR
2447                     	xref	_getSn_TX_FSR
2448                     	xref	_WIZCHIP_READ_BUF
2449                     	xref	_WIZCHIP_WRITE
2450                     	xref	_WIZCHIP_READ
2451                     	xref.b	c_lreg
2470                     	xref	c_uitolx
2471                     	xref	c_lgsbc
2472                     	xref	c_itolx
2473                     	xref	c_lzmp
2474                     	end
