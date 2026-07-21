#include "stm8s.h"
#include "stm8s_gpio.h"
#include "stm8s_clk.h"
#include "stm8s_uart1.h"
#include "config.h"
#include <string.h>

/* RX ring buffer, filled by UART1_RX_IRQHandler() in stm8_interrupt_vector.c
 * and drained here - decouples byte arrival from the main loop's pacing so
 * a burst of incoming command bytes can't be lost between polls. */
#define UART_RXBUF_SIZE 32
volatile uint8_t uart_rxbuf[UART_RXBUF_SIZE];
volatile uint8_t uart_rx_head = 0;
volatile uint8_t uart_rx_tail = 0;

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
void UART1_Config(void)
{
    GPIO_Init(UART1_TX_PORT, UART1_TX_PIN, GPIO_MODE_OUT_PP_HIGH_FAST);
    GPIO_Init(UART1_RX_PORT, UART1_RX_PIN, GPIO_MODE_IN_FL_NO_IT);

    UART1_Init((uint32_t)UART_BAUDRATE, UART1_WORDLENGTH_8D, UART1_STOPBITS_1,
               UART1_PARITY_NO, UART1_SYNCMODE_CLOCK_DISABLE, UART1_MODE_TXRX_ENABLE);

    UART1_Cmd(ENABLE);

    UART1_ITConfig(UART1_IT_RXNE_OR, ENABLE);
}

void uart_send_byte(uint8_t b)
{
    while(UART1_GetFlagStatus(UART1_FLAG_TXE) == RESET);
    UART1_SendData8(b);
}

void uart_send_buf(uint8_t *buf, uint8_t len)
{
    uint8_t i;
    for(i=0; i<len; i++) uart_send_byte(buf[i]);
}

/* Bytes queued by the ISR and not yet drained by the main loop. */
uint8_t uart_rx_count(void)
{
    return (uint8_t)((uart_rx_head + UART_RXBUF_SIZE - uart_rx_tail) % UART_RXBUF_SIZE);
}

uint8_t uart_rx_pop(void)
{
    uint8_t c = uart_rxbuf[uart_rx_tail];
    uart_rx_tail = (uint8_t)((uart_rx_tail + 1) % UART_RXBUF_SIZE);
    return c;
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
}

/* "Board is up" indicator: pulse all 6 relays on together for 500ms,
 * then off, once at boot - before the watchdog/UART even start. */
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
    uint8_t txbuf[STATUS_LEN];
    uint8_t rxbuf[16];

    uint8_t curr_state[4] = {'0','0','0','0'};
    uint8_t prev_state[4] = {'0','0','0','0'};
    uint8_t raw_state[4]  = {'0','0','0','0'};
    uint8_t last_raw[4]   = {'0','0','0','0'};
    uint8_t changed;

    uint16_t send_timer = 0;

    uint8_t avail, i;

    CLK_HSIPrescalerConfig(CLK_PRESCALER_HSIDIV1);

    UART1_Config();
    GPIO_Config();
    boot_relay_indicator();
    IWDG_Config();

    enableInterrupts();

    while(1)
    {
        IWDG->KR = 0xAA;   /* refresh: proves the loop is still alive */

        /* RECEIVE COMMAND(S) - a burst can queue more than one "Rx,y" in the buffer */
        avail = uart_rx_count();

        if(avail >= 4)
        {
            if(avail > sizeof(rxbuf)) avail = sizeof(rxbuf);

            for(i=0; i<avail; i++) rxbuf[i] = uart_rx_pop();

            {
                uint8_t idx = 0;
                while((uint16_t)(idx + 4) <= avail)
                {
                    if(rxbuf[idx]=='R' && rxbuf[idx+2]==',')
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
            }
        }

        /* READ INPUT - debounced: only accept a reading once it's stable
         * across two consecutive loop passes (~10-20ms), so contact
         * bounce / EMI noise on the DI lines can't flood the link with
         * spurious instant-trigger sends. */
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

        /* TIMER FOR 300ms STREAM */
        send_timer++;

        if(send_timer >= 30)   // ~300ms (10ms loop delay below)
        {
            send_timer = 0;

            build_status_frame(txbuf, curr_state);
            uart_send_buf(txbuf, STATUS_LEN);
        }

        /* TRIGGER (instant send) on an input change */
        if(changed)
        {
            build_status_frame(txbuf, curr_state);
            uart_send_buf(txbuf, STATUS_LEN);

            prev_state[0]=curr_state[0];
            prev_state[1]=curr_state[1];
            prev_state[2]=curr_state[2];
            prev_state[3]=curr_state[3];
        }

        delay_ms(10);
    }
}
