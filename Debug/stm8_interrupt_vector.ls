   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.13.3 - 22 May 2025
   3                     ; Generator (Limited) V4.6.6 - 07 Jan 2026
  44                     ; 14 @far @interrupt void NonHandledInterrupt (void)
  44                     ; 15 {
  45                     	switch	.text
  46  0000               f_NonHandledInterrupt:
  50                     ; 19 	return;
  53  0000 80            	iret
  99                     ; 30 @far @interrupt void UART1_RX_IRQHandler(void)
  99                     ; 31 {
 100                     	switch	.text
 101  0001               f_UART1_RX_IRQHandler:
 103       00000002      OFST:	set	2
 104  0001 be00          	ldw	x,c_x
 105  0003 89            	pushw	x
 106  0004 89            	pushw	x
 109                     ; 32 	uint8_t c = UART1->DR;   /* reading DR clears the RXNE flag */
 111  0005 c65231        	ld	a,21041
 112  0008 6b01          	ld	(OFST-1,sp),a
 114                     ; 33 	uint8_t next = (uint8_t)((uart_rx_head + 1) % UART_RXBUF_SIZE);
 116  000a b600          	ld	a,_uart_rx_head
 117  000c 5f            	clrw	x
 118  000d 97            	ld	xl,a
 119  000e 5c            	incw	x
 120  000f a620          	ld	a,#32
 121  0011 cd0000        	call	c_smodx
 123  0014 9f            	ld	a,xl
 124  0015 6b02          	ld	(OFST+0,sp),a
 126                     ; 35 	if(next != uart_rx_tail)   /* drop the byte if full rather than overwrite unread data */
 128  0017 7b02          	ld	a,(OFST+0,sp)
 129  0019 b100          	cp	a,_uart_rx_tail
 130  001b 270c          	jreq	L34
 131                     ; 37 		uart_rxbuf[uart_rx_head] = c;
 133  001d b600          	ld	a,_uart_rx_head
 134  001f 5f            	clrw	x
 135  0020 97            	ld	xl,a
 136  0021 7b01          	ld	a,(OFST-1,sp)
 137  0023 e700          	ld	(_uart_rxbuf,x),a
 138                     ; 38 		uart_rx_head = next;
 140  0025 7b02          	ld	a,(OFST+0,sp)
 141  0027 b700          	ld	_uart_rx_head,a
 142  0029               L34:
 143                     ; 40 }
 146  0029 5b02          	addw	sp,#2
 147  002b 85            	popw	x
 148  002c bf00          	ldw	c_x,x
 149  002e 80            	iret
 151                     .const:	section	.text
 152  0000               __vectab:
 153  0000 82            	dc.b	130
 155  0001 00            	dc.b	page(__stext)
 156  0002 0000          	dc.w	__stext
 157  0004 82            	dc.b	130
 159  0005 00            	dc.b	page(f_NonHandledInterrupt)
 160  0006 0000          	dc.w	f_NonHandledInterrupt
 161  0008 82            	dc.b	130
 163  0009 00            	dc.b	page(f_NonHandledInterrupt)
 164  000a 0000          	dc.w	f_NonHandledInterrupt
 165  000c 82            	dc.b	130
 167  000d 00            	dc.b	page(f_NonHandledInterrupt)
 168  000e 0000          	dc.w	f_NonHandledInterrupt
 169  0010 82            	dc.b	130
 171  0011 00            	dc.b	page(f_NonHandledInterrupt)
 172  0012 0000          	dc.w	f_NonHandledInterrupt
 173  0014 82            	dc.b	130
 175  0015 00            	dc.b	page(f_NonHandledInterrupt)
 176  0016 0000          	dc.w	f_NonHandledInterrupt
 177  0018 82            	dc.b	130
 179  0019 00            	dc.b	page(f_NonHandledInterrupt)
 180  001a 0000          	dc.w	f_NonHandledInterrupt
 181  001c 82            	dc.b	130
 183  001d 00            	dc.b	page(f_NonHandledInterrupt)
 184  001e 0000          	dc.w	f_NonHandledInterrupt
 185  0020 82            	dc.b	130
 187  0021 00            	dc.b	page(f_NonHandledInterrupt)
 188  0022 0000          	dc.w	f_NonHandledInterrupt
 189  0024 82            	dc.b	130
 191  0025 00            	dc.b	page(f_NonHandledInterrupt)
 192  0026 0000          	dc.w	f_NonHandledInterrupt
 193  0028 82            	dc.b	130
 195  0029 00            	dc.b	page(f_NonHandledInterrupt)
 196  002a 0000          	dc.w	f_NonHandledInterrupt
 197  002c 82            	dc.b	130
 199  002d 00            	dc.b	page(f_NonHandledInterrupt)
 200  002e 0000          	dc.w	f_NonHandledInterrupt
 201  0030 82            	dc.b	130
 203  0031 00            	dc.b	page(f_NonHandledInterrupt)
 204  0032 0000          	dc.w	f_NonHandledInterrupt
 205  0034 82            	dc.b	130
 207  0035 00            	dc.b	page(f_NonHandledInterrupt)
 208  0036 0000          	dc.w	f_NonHandledInterrupt
 209  0038 82            	dc.b	130
 211  0039 00            	dc.b	page(f_NonHandledInterrupt)
 212  003a 0000          	dc.w	f_NonHandledInterrupt
 213  003c 82            	dc.b	130
 215  003d 00            	dc.b	page(f_NonHandledInterrupt)
 216  003e 0000          	dc.w	f_NonHandledInterrupt
 217  0040 82            	dc.b	130
 219  0041 00            	dc.b	page(f_NonHandledInterrupt)
 220  0042 0000          	dc.w	f_NonHandledInterrupt
 221  0044 82            	dc.b	130
 223  0045 00            	dc.b	page(f_NonHandledInterrupt)
 224  0046 0000          	dc.w	f_NonHandledInterrupt
 225  0048 82            	dc.b	130
 227  0049 00            	dc.b	page(f_NonHandledInterrupt)
 228  004a 0000          	dc.w	f_NonHandledInterrupt
 229  004c 82            	dc.b	130
 231  004d 00            	dc.b	page(f_NonHandledInterrupt)
 232  004e 0000          	dc.w	f_NonHandledInterrupt
 233  0050 82            	dc.b	130
 235  0051 01            	dc.b	page(f_UART1_RX_IRQHandler)
 236  0052 0001          	dc.w	f_UART1_RX_IRQHandler
 237  0054 82            	dc.b	130
 239  0055 00            	dc.b	page(f_NonHandledInterrupt)
 240  0056 0000          	dc.w	f_NonHandledInterrupt
 241  0058 82            	dc.b	130
 243  0059 00            	dc.b	page(f_NonHandledInterrupt)
 244  005a 0000          	dc.w	f_NonHandledInterrupt
 245  005c 82            	dc.b	130
 247  005d 00            	dc.b	page(f_NonHandledInterrupt)
 248  005e 0000          	dc.w	f_NonHandledInterrupt
 249  0060 82            	dc.b	130
 251  0061 00            	dc.b	page(f_NonHandledInterrupt)
 252  0062 0000          	dc.w	f_NonHandledInterrupt
 253  0064 82            	dc.b	130
 255  0065 00            	dc.b	page(f_NonHandledInterrupt)
 256  0066 0000          	dc.w	f_NonHandledInterrupt
 257  0068 82            	dc.b	130
 259  0069 00            	dc.b	page(f_NonHandledInterrupt)
 260  006a 0000          	dc.w	f_NonHandledInterrupt
 261  006c 82            	dc.b	130
 263  006d 00            	dc.b	page(f_NonHandledInterrupt)
 264  006e 0000          	dc.w	f_NonHandledInterrupt
 265  0070 82            	dc.b	130
 267  0071 00            	dc.b	page(f_NonHandledInterrupt)
 268  0072 0000          	dc.w	f_NonHandledInterrupt
 269  0074 82            	dc.b	130
 271  0075 00            	dc.b	page(f_NonHandledInterrupt)
 272  0076 0000          	dc.w	f_NonHandledInterrupt
 273  0078 82            	dc.b	130
 275  0079 00            	dc.b	page(f_NonHandledInterrupt)
 276  007a 0000          	dc.w	f_NonHandledInterrupt
 277  007c 82            	dc.b	130
 279  007d 00            	dc.b	page(f_NonHandledInterrupt)
 280  007e 0000          	dc.w	f_NonHandledInterrupt
 331                     	xdef	__vectab
 332                     	xref	__stext
 333                     	xdef	f_UART1_RX_IRQHandler
 334                     	xref.b	_uart_rx_tail
 335                     	xref.b	_uart_rx_head
 336                     	xref.b	_uart_rxbuf
 337                     	xdef	f_NonHandledInterrupt
 338                     	xref.b	c_x
 357                     	xref	c_smodx
 358                     	end
