#include "stm8s.h"
#include "stm8s_gpio.h"
#include "stm8s_spi.h"
#include "stm8s_clk.h"
#include "wizchip_conf.h"
#include "socket.h"
#include "config.h"   /* single source of truth for all pin assignments */
#include <string.h>   // ADD THIS

#define SOCK_TCPS      0
#define TCP_PORT       5000


/* Only socket 0 is used - give it the whole 16KB tx/rx buffer instead of
 * splitting it with the unused socket 1, so a burst of input-status sends
 * has as much headroom as possible before TX_FSR runs out. */
uint8_t txsize[8]={16,0,0,0,0,0,0,0};
uint8_t rxsize[8]={16,0,0,0,0,0,0,0};
/* Up to 47 bytes are read per pass: the longest command,
 * "I192.168.100.222,G192.168.100.254\r\n" (35 bytes), must fit in one read,
 * or the gateway would be cut off and saved wrong. */
uint8_t rxbuf[48];

/* Compiled-in default for the last MAC byte - used until one is set via
 * the "M:XX" command, and restored by the reset button. */
#define DEFAULT_MAC_LAST  0x33

wiz_NetInfo netinfo=
{
    {0x00,0x08,0xDC,0x11,0x22,DEFAULT_MAC_LAST}, //MAC
    {192,168,100,111},               //IP
    {255,255,255,0},                 //MASK
    {192,168,100,1},                 //GW
    {8,8,8,8},                       //DNS
    NETINFO_STATIC
};

/* Persisted IP address in the STM8's 128-byte Data EEPROM, addressed
 * directly (0x4000 range) instead of via Cosmic's "@eeprom" qualifier -
 * that pulls in Cosmic's own runtime EEPROM-write helper (libm0.sm8
 * eeprom.o), which expects flat register symbols (_FLASH_CR2 etc.) that
 * ST's struct-based stm8s.h here doesn't provide, and fails to link.
 * Plain volatile pointer writes need no such helper: the DUKR unlock
 * below is all the hardware needs to accept a write at this address.
 * ee_magic marks "an IP has been explicitly saved"; on a factory-fresh
 * chip this reads as erased (0x00), so the compiled-in default above is
 * used until the user sets one via the "I..." command or the reset
 * button writes the default via apply_default_ip()+save_ip_to_eeprom().
 * The last MAC byte and the gateway work the same way, each with its own
 * marker, so IP, MAC and gateway can be saved independently of each other. */
#define EE_MAGIC          0xA5
#define EE_MAGIC_ADDR     ((volatile uint8_t*)0x4000)
#define EE_IP_ADDR        ((volatile uint8_t*)0x4001)  /* 0x4001..0x4004 */
#define EE_MAC_MAGIC_ADDR ((volatile uint8_t*)0x4005)
#define EE_MAC_ADDR       ((volatile uint8_t*)0x4006)
#define EE_GW_MAGIC_ADDR  ((volatile uint8_t*)0x4007)
#define EE_GW_ADDR        ((volatile uint8_t*)0x4008)  /* 0x4008..0x400B */

void ee_unlock(void)
{
    /* Already unlocked by an earlier save this power cycle - DUL stays set
     * until reset, so don't re-send the key sequence. */
    if(FLASH->IAPSR & FLASH_IAPSR_DUL) return;
    FLASH->DUKR = 0xAE;
    FLASH->DUKR = 0x56;
    while(!(FLASH->IAPSR & FLASH_IAPSR_DUL));
}

/* Each EEPROM byte write is its own programming cycle - wait for it to
 * finish before starting the next one, otherwise it can be lost/corrupted. */
void ee_wait_done(void)
{
    while(!(FLASH->IAPSR & FLASH_IAPSR_EOP));
}

void save_ip_to_eeprom(uint8_t *ip)
{
    ee_unlock();
    EE_IP_ADDR[0] = ip[0]; ee_wait_done();
    EE_IP_ADDR[1] = ip[1]; ee_wait_done();
    EE_IP_ADDR[2] = ip[2]; ee_wait_done();
    EE_IP_ADDR[3] = ip[3]; ee_wait_done();
    *EE_MAGIC_ADDR = EE_MAGIC; ee_wait_done();
}

void load_ip_from_eeprom(void)
{
    if(*EE_MAGIC_ADDR == EE_MAGIC)
    {
        netinfo.ip[0] = EE_IP_ADDR[0];
        netinfo.ip[1] = EE_IP_ADDR[1];
        netinfo.ip[2] = EE_IP_ADDR[2];
        netinfo.ip[3] = EE_IP_ADDR[3];
    }
}

void apply_default_ip(void)
{
    netinfo.ip[0] = 192;
    netinfo.ip[1] = 168;
    netinfo.ip[2] = 100;
    netinfo.ip[3] = 111;
}

void save_gw_to_eeprom(uint8_t *gw)
{
    ee_unlock();
    EE_GW_ADDR[0] = gw[0]; ee_wait_done();
    EE_GW_ADDR[1] = gw[1]; ee_wait_done();
    EE_GW_ADDR[2] = gw[2]; ee_wait_done();
    EE_GW_ADDR[3] = gw[3]; ee_wait_done();
    *EE_GW_MAGIC_ADDR = EE_MAGIC; ee_wait_done();
}

void load_gw_from_eeprom(void)
{
    if(*EE_GW_MAGIC_ADDR == EE_MAGIC)
    {
        netinfo.gw[0] = EE_GW_ADDR[0];
        netinfo.gw[1] = EE_GW_ADDR[1];
        netinfo.gw[2] = EE_GW_ADDR[2];
        netinfo.gw[3] = EE_GW_ADDR[3];
    }
}

void apply_default_gw(void)
{
    netinfo.gw[0] = 192;
    netinfo.gw[1] = 168;
    netinfo.gw[2] = 100;
    netinfo.gw[3] = 1;
}

void save_mac_to_eeprom(uint8_t last)
{
    ee_unlock();
    *EE_MAC_ADDR = last; ee_wait_done();
    *EE_MAC_MAGIC_ADDR = EE_MAGIC; ee_wait_done();
}

void load_mac_from_eeprom(void)
{
    if(*EE_MAC_MAGIC_ADDR == EE_MAGIC)
        netinfo.mac[5] = *EE_MAC_ADDR;
}

/* One ASCII hex digit -> 0..15, or 0xFF if c isn't a hex digit. */
uint8_t hex_nibble(uint8_t c)
{
    if(c >= '0' && c <= '9') return (uint8_t)(c - '0');
    c |= 0x20;   /* fold 'A'-'F' to 'a'-'f' */
    if(c >= 'a' && c <= 'f') return (uint8_t)(c - 'a' + 10);
    return 0xFF;
}

/* Parses "d.d.d.d" (1-3 decimal digits per octet) starting at s, stopping
 * at the first char that isn't a digit or '.', or after maxlen chars.
 * On success fills out[4] and returns how many chars the address used
 * (always >= 7), so the caller can look at what follows it; returns 0 if
 * the text isn't a valid IP. */
uint8_t parse_ip(uint8_t *s, uint8_t maxlen, uint8_t *out)
{
    uint8_t i, c, val = 0, oct = 0, got_digit = 0;

    for(i = 0; i < maxlen; i++)
    {
        c = s[i];
        if(c >= '0' && c <= '9')
        {
            val = (uint8_t)(val*10 + (c - '0'));
            got_digit = 1;
        }
        else if(c == '.')
        {
            if(!got_digit || oct >= 3) return 0;
            out[oct++] = val;
            val = 0;
            got_digit = 0;
        }
        else break;
    }
    if(!got_digit || oct != 3) return 0;
    out[3] = val;
    return i;
}

/* Status frame sent to the PC: "IN:dddd OUT:dddddd\r\n"
 * IN  = DI1..DI4 (4 digits), OUT = R1..R6 (6 digits), '1'=active/energized. */
#define STATUS_LEN 20
uint8_t relay_state[6] = {'0','0','0','0','0','0'};

void build_status_frame(uint8_t *buf, uint8_t *instate)
{
    buf[0]='I';  buf[1]='N';  buf[2]=':';
    buf[3]=instate[0]; buf[4]=instate[1]; buf[5]=instate[2]; buf[6]=instate[3];
    buf[7]=' ';
    buf[8]='O';  buf[9]='U'; buf[10]='T'; buf[11]=':';
    buf[12]=relay_state[0];
    buf[13]=relay_state[1];
    buf[14]=relay_state[2];
    buf[15]=relay_state[3];
    buf[16]=relay_state[4];
    buf[17]=relay_state[5];
    buf[18]='\r';
    buf[19]='\n';
}

void delay_ms(uint16_t ms)
{
    uint16_t i,j;

    for(i=0;i<ms;i++)
    {
        for(j=0;j<500;j++);
    }
}

////////////////////////////////////////////////////
void wizchip_select(void)
{
    GPIO_WriteLow(W5500_CS_PORT,W5500_CS_PIN);
}

void wizchip_deselect(void)
{
    GPIO_WriteHigh(W5500_CS_PORT,W5500_CS_PIN);
}

/* Bounds each SPI flag wait so a glitched peripheral (e.g. EMI from relay
 * switching) can't spin here forever - without this, the timeouts built
 * into every higher-level W5500 register access (WAIT_WHILE in socket.c,
 * the retry loops in w5500.c) never get a chance to run, since they all
 * assume this byte-level primitive always returns. */
#define SPI_BYTE_TIMEOUT  5000

////////////////////////////////////////////////////
void spi_writebyte(uint8_t wb)
{
    uint16_t wt;

    SPI_SendData(wb);

    wt = SPI_BYTE_TIMEOUT;
    while(SPI_GetFlagStatus(SPI_FLAG_TXE)==RESET) { if(--wt==0) return; }

    wt = SPI_BYTE_TIMEOUT;
    while(SPI_GetFlagStatus(SPI_FLAG_RXNE)==RESET) { if(--wt==0) return; }

    SPI_ReceiveData();
}

uint8_t spi_readbyte(void)
{
    uint16_t wt = SPI_BYTE_TIMEOUT;

    SPI_SendData(0xFF);

    while(SPI_GetFlagStatus(SPI_FLAG_RXNE)==RESET) { if(--wt==0) return 0xFF; }

    return SPI_ReceiveData();
}

////////////////////////////////////////////////////
void SPI_Config(void)
{
    GPIO_Init(GPIOC,GPIO_PIN_5,GPIO_MODE_OUT_PP_HIGH_FAST);
    GPIO_Init(GPIOC,GPIO_PIN_6,GPIO_MODE_OUT_PP_HIGH_FAST);
    GPIO_Init(GPIOC,GPIO_PIN_7,GPIO_MODE_IN_FL_NO_IT);

    GPIO_Init(W5500_CS_PORT,W5500_CS_PIN,GPIO_MODE_OUT_PP_HIGH_FAST);

    SPI_DeInit();

    SPI_Init(
        SPI_FIRSTBIT_MSB,
        SPI_BAUDRATEPRESCALER_4,
        SPI_MODE_MASTER,
        SPI_CLOCKPOLARITY_LOW,
        SPI_CLOCKPHASE_1EDGE,
        SPI_DATADIRECTION_2LINES_FULLDUPLEX,
        SPI_NSS_SOFT,
        0x07);

    SPI_Cmd(ENABLE);
}

////////////////////////////////////////////////////
void W5500_Reset(void)
{
    GPIO_Init(W5500_RST_PORT,
              W5500_RST_PIN,
              GPIO_MODE_OUT_PP_HIGH_FAST);

    GPIO_WriteLow(W5500_RST_PORT,W5500_RST_PIN);

    delay_ms(50);

    GPIO_WriteHigh(W5500_RST_PORT,W5500_RST_PIN);

    delay_ms(200);
}

////////////////////////////////////////////////////
void W5500_Init(void)
{
    reg_wizchip_cs_cbfunc(wizchip_select,wizchip_deselect);

    reg_wizchip_spi_cbfunc(spi_readbyte,
                           spi_writebyte);

    wizchip_init(txsize,rxsize);

    wizchip_setnetinfo(&netinfo);
}

/* Called when a socket op reports SOCKERR_TIMEOUT, i.e. the W5500 hardware
 * register polling itself timed out (SPI got corrupted/stuck, e.g. from
 * relay-switching EMI) rather than just a normal TCP disconnect. A plain
 * close()/disconnect() can't fix that, so re-do the full hardware reset. */
void wizchip_recover(void)
{
    close(SOCK_TCPS);
    W5500_Reset();
    W5500_Init();
}

////////////////////////////////////////////////////
void IWDG_Config(void)
{
    IWDG->KR  = 0xCC; /* start the independent watchdog */
    IWDG->KR  = 0x55; /* unlock PR/RLR */
    IWDG->PR  = 0x06; /* /256 prescaler */
    IWDG->RLR = 0xFF; /* ~2s timeout: last-resort recovery if the loop ever truly wedges */
}
void GPIO_Config(void)
{
        /* Relay Outputs */
    GPIO_Init(GPIOB, GPIO_PIN_3, GPIO_MODE_OUT_PP_LOW_FAST); // R1
    GPIO_Init(GPIOB, GPIO_PIN_2, GPIO_MODE_OUT_PP_LOW_FAST); // R2
    GPIO_Init(GPIOB, GPIO_PIN_1, GPIO_MODE_OUT_PP_LOW_FAST); // R3
    GPIO_Init(GPIOB, GPIO_PIN_0, GPIO_MODE_OUT_PP_LOW_FAST); // R4
    GPIO_Init(GPIOC, GPIO_PIN_3, GPIO_MODE_OUT_PP_LOW_FAST); // R5
    GPIO_Init(GPIOC, GPIO_PIN_4, GPIO_MODE_OUT_PP_LOW_FAST); // R6

    /* Inputs with pullups */
    GPIO_Init(GPIOD, GPIO_PIN_2, GPIO_MODE_IN_PU_NO_IT); // DI1
    GPIO_Init(GPIOD, GPIO_PIN_3, GPIO_MODE_IN_PU_NO_IT); // DI2
    GPIO_Init(GPIOD, GPIO_PIN_4, GPIO_MODE_IN_PU_NO_IT); // DI3
    GPIO_Init(GPIOD, GPIO_PIN_7, GPIO_MODE_IN_PU_NO_IT); // DI4

    /* Default-IP reset button, active low */
    GPIO_Init(HARDRST_PORT, HARDRST_PIN, GPIO_MODE_IN_PU_NO_IT);
}

/* "Board is up" indicator: pulse all 6 relays on together for 3s,
 * then off, once at boot - before the watchdog/network even start. */
void boot_relay_indicator(void)
{
    GPIO_WriteHigh(GPIOB, GPIO_PIN_3);
    GPIO_WriteHigh(GPIOB, GPIO_PIN_2);
    GPIO_WriteHigh(GPIOB, GPIO_PIN_1);
    GPIO_WriteHigh(GPIOB, GPIO_PIN_0);
    GPIO_WriteHigh(GPIOC, GPIO_PIN_3);
    GPIO_WriteHigh(GPIOC, GPIO_PIN_4);

    delay_ms(3000);

    GPIO_WriteLow(GPIOB, GPIO_PIN_3);
    GPIO_WriteLow(GPIOB, GPIO_PIN_2);
    GPIO_WriteLow(GPIOB, GPIO_PIN_1);
    GPIO_WriteLow(GPIOB, GPIO_PIN_0);
    GPIO_WriteLow(GPIOC, GPIO_PIN_3);
    GPIO_WriteLow(GPIOC, GPIO_PIN_4);
}

void main(void)
{
    uint16_t len;
    uint8_t txbuf[STATUS_LEN];

    uint8_t curr_state[4] = {'0','0','0','0'};
    uint8_t prev_state[4] = {'0','0','0','0'};
    uint8_t raw_state[4]  = {'0','0','0','0'};
    uint8_t last_raw[4]   = {'0','0','0','0'};
    uint8_t changed;

    int32_t rlen, slen;

    uint16_t send_timer = 0;

    uint16_t rst_btn_counter = 0;
    uint8_t  rst_btn_fired = 0;

    CLK_HSIPrescalerConfig(CLK_PRESCALER_HSIDIV1);

    SPI_Config();
    GPIO_Config();
    boot_relay_indicator();
    IWDG_Config();

    load_ip_from_eeprom();
    load_mac_from_eeprom();
    load_gw_from_eeprom();

    W5500_Reset();
    W5500_Init();

    while(1)
    {
        IWDG->KR = 0xAA;   /* refresh: proves the loop is still alive */

        /* Default-settings button: hold ~2-3s to avoid an accidental brush/bump
         * resetting the configured IP + MAC + gateway. One-shot per hold via rst_btn_fired. */
        if(GPIO_ReadInputPin(HARDRST_PORT, HARDRST_PIN) == RESET)
        {
            if(rst_btn_counter < 60000) rst_btn_counter++;
            if(!rst_btn_fired && rst_btn_counter >= 250)
            {
                rst_btn_fired = 1;
                apply_default_ip();
                save_ip_to_eeprom(netinfo.ip);
                netinfo.mac[5] = DEFAULT_MAC_LAST;
                save_mac_to_eeprom(DEFAULT_MAC_LAST);
                apply_default_gw();
                save_gw_to_eeprom(netinfo.gw);
                close(SOCK_TCPS);
                wizchip_setnetinfo(&netinfo);
            }
        }
        else
        {
            rst_btn_counter = 0;
            rst_btn_fired = 0;
        }

        switch(getSn_SR(SOCK_TCPS))
        {
        case SOCK_CLOSED:
            close(SOCK_TCPS);
            socket(SOCK_TCPS, Sn_MR_TCP, TCP_PORT, 0);
            break;

        case SOCK_INIT:
            listen(SOCK_TCPS);
            break;

        case SOCK_ESTABLISHED:

            /* ✅ Connection event */
            if(getSn_IR(SOCK_TCPS) & Sn_IR_CON)
            {
                setSn_IR(SOCK_TCPS, Sn_IR_CON);

                prev_state[0]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_2)==RESET)?'1':'0';
                prev_state[1]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_3)==RESET)?'1':'0';
                prev_state[2]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_4)==RESET)?'1':'0';
                prev_state[3]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_7)==RESET)?'1':'0';

                build_status_frame(txbuf, prev_state);

                if(getSn_TX_FSR(SOCK_TCPS) >= STATUS_LEN)
                {
                    slen = send(SOCK_TCPS, txbuf, STATUS_LEN);
                    if(slen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
                    else if(slen <= 0) { disconnect(SOCK_TCPS); break; }
                }
            }

            /* RECEIVE COMMAND(S) - a burst can queue more than one "Rx,y" in the buffer */
            len = getSn_RX_RSR(SOCK_TCPS);

            if(len >= 4)
            {
                if(len > sizeof(rxbuf)-1)
                    len = sizeof(rxbuf)-1;

                rlen = recv(SOCK_TCPS, rxbuf, len);

                if(rlen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
                else if(rlen < 0) { disconnect(SOCK_TCPS); break; }

                {
                    uint16_t idx = 0;
                    uint8_t  net_changed = 0;
                    while((idx + 4) <= (uint16_t)rlen)
                    {
                        if(rxbuf[idx]=='I')
                        {
                            /* "I192.168.10.222,G192.168.10.1" - set + persist the IP and
                             * the gateway together. Both are required: an IP alone, or a
                             * missing/invalid gateway, rejects the whole command and
                             * nothing changes. */
                            uint8_t  newip[4], newgw[4], n;
                            uint16_t p;
                            n = parse_ip(&rxbuf[idx+1], (uint8_t)(rlen - idx - 1), newip);
                            if(n)
                            {
                                p = idx + 1 + n;   /* first char after the IP */
                                if(!((p + 1) < (uint16_t)rlen && rxbuf[p]==',' && rxbuf[p+1]=='G' &&
                                     parse_ip(&rxbuf[p+2], (uint8_t)(rlen - p - 2), newgw)))
                                    n = 0;
                            }
                            if(n)
                            {
                                netinfo.ip[0]=newip[0];
                                netinfo.ip[1]=newip[1];
                                netinfo.ip[2]=newip[2];
                                netinfo.ip[3]=newip[3];
                                save_ip_to_eeprom(newip);
                                netinfo.gw[0]=newgw[0];
                                netinfo.gw[1]=newgw[1];
                                netinfo.gw[2]=newgw[2];
                                netinfo.gw[3]=newgw[3];
                                save_gw_to_eeprom(newgw);
                                close(SOCK_TCPS);
                                wizchip_setnetinfo(&netinfo);
                                net_changed = 1;
                            }
                            idx = (uint16_t)rlen; /* command consumes the rest of this receive */
                        }
                        else if(rxbuf[idx]=='M' && rxbuf[idx+1]==':')
                        {
                            /* "M:3A" - set + persist the last MAC byte (2 hex digits) */
                            uint8_t hi = hex_nibble(rxbuf[idx+2]);
                            uint8_t lo = hex_nibble(rxbuf[idx+3]);
                            if(hi != 0xFF && lo != 0xFF)
                            {
                                netinfo.mac[5] = (uint8_t)((hi << 4) | lo);
                                save_mac_to_eeprom(netinfo.mac[5]);
                                close(SOCK_TCPS);
                                wizchip_setnetinfo(&netinfo);
                                net_changed = 1;
                            }
                            idx = (uint16_t)rlen; /* command consumes the rest of this receive */
                        }
                        else if(rxbuf[idx]=='R' && rxbuf[idx+2]==',')
                        {
                            switch(rxbuf[idx+1])
                            {
                                case '1':
                                    if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_3); relay_state[0]='1'; }
                                    else { GPIO_WriteLow(GPIOB,GPIO_PIN_3); relay_state[0]='0'; }
                                    break;

                                case '2':
                                    if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_2); relay_state[1]='1'; }
                                    else { GPIO_WriteLow(GPIOB,GPIO_PIN_2); relay_state[1]='0'; }
                                    break;

                                case '3':
                                    if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_1); relay_state[2]='1'; }
                                    else { GPIO_WriteLow(GPIOB,GPIO_PIN_1); relay_state[2]='0'; }
                                    break;

                                case '4':
                                    if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOB,GPIO_PIN_0); relay_state[3]='1'; }
                                    else { GPIO_WriteLow(GPIOB,GPIO_PIN_0); relay_state[3]='0'; }
                                    break;

                                case '5':
                                    if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOC,GPIO_PIN_3); relay_state[4]='1'; }
                                    else { GPIO_WriteLow(GPIOC,GPIO_PIN_3); relay_state[4]='0'; }
                                    break;

                                case '6':
                                    if(rxbuf[idx+3]=='1') { GPIO_WriteHigh(GPIOC,GPIO_PIN_4); relay_state[5]='1'; }
                                    else { GPIO_WriteLow(GPIOC,GPIO_PIN_4); relay_state[5]='0'; }
                                    break;
                            }
                            idx += 4;
                        }
                        else
                        {
                            idx += 1;   /* resync on unexpected byte instead of losing the rest */
                        }
                    }
                    if(net_changed) break; /* socket just got closed under us - restart clean next pass */
                }
            }

            /* READ INPUT - debounced: only accept a reading once it's stable
             * across two consecutive loop passes (~10-20ms), so contact
             * bounce / EMI noise on the DI lines can't flood the socket
             * layer with spurious instant-trigger sends. */
            raw_state[0]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_2)==RESET)?'1':'0';
            raw_state[1]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_3)==RESET)?'1':'0';
            raw_state[2]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_4)==RESET)?'1':'0';
            raw_state[3]=(GPIO_ReadInputPin(GPIOD,GPIO_PIN_7)==RESET)?'1':'0';

            if(raw_state[0]==last_raw[0] && raw_state[1]==last_raw[1] &&
               raw_state[2]==last_raw[2] && raw_state[3]==last_raw[3])
            {
                curr_state[0]=raw_state[0];
                curr_state[1]=raw_state[1];
                curr_state[2]=raw_state[2];
                curr_state[3]=raw_state[3];
            }
            last_raw[0]=raw_state[0];
            last_raw[1]=raw_state[1];
            last_raw[2]=raw_state[2];
            last_raw[3]=raw_state[3];

            changed =
                (curr_state[0]!=prev_state[0]) ||
                (curr_state[1]!=prev_state[1]) ||
                (curr_state[2]!=prev_state[2]) ||
                (curr_state[3]!=prev_state[3]);

            /* ✅ TIMER FOR 300ms STREAM */
            send_timer++;

            if(send_timer >= 30)   // ~300ms (10ms loop delay below)
            {
                send_timer = 0;

                build_status_frame(txbuf, curr_state);

                if(getSn_TX_FSR(SOCK_TCPS) >= STATUS_LEN)
                {
                    slen = send(SOCK_TCPS, txbuf, STATUS_LEN);
                    if(slen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
                    else if(slen <= 0) { disconnect(SOCK_TCPS); break; }
                }
            }

            /* TRIGGER (instant send) - prev_state only advances once the
             * change has actually gone out, so a momentarily-full TX buffer
             * can't silently drop an input transition. */
            if(changed)
            {
                build_status_frame(txbuf, curr_state);

                if(getSn_TX_FSR(SOCK_TCPS) >= STATUS_LEN)
                {
                    slen = send(SOCK_TCPS, txbuf, STATUS_LEN);
                    if(slen == SOCKERR_TIMEOUT) { wizchip_recover(); break; }
                    else if(slen <= 0) { disconnect(SOCK_TCPS); break; }

                    prev_state[0]=curr_state[0];
                    prev_state[1]=curr_state[1];
                    prev_state[2]=curr_state[2];
                    prev_state[3]=curr_state[3];
                }
                /* else: TX buffer momentarily full - retry next pass, 'changed' stays true */
            }

            break;

        case SOCK_CLOSE_WAIT:
            disconnect(SOCK_TCPS);
            break;

        case SOCK_FIN_WAIT:
        case SOCK_CLOSING:
        case SOCK_TIME_WAIT:
        case SOCK_LAST_ACK:
            close(SOCK_TCPS);
            break;

        default:
            break;
        }

        /* Single, unconditional pacing for every state (including SOCK_LISTEN,
         * which has no case of its own and would otherwise spin with zero
         * delay while idle) - this is what makes the button hold-time above
         * actually correspond to real seconds regardless of connection state. */
        delay_ms(10);
    }
}