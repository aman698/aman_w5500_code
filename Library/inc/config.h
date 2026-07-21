#ifndef __CONFIG_H
#define __CONFIG_H

#include "stm8s.h"

/* ============================================================================
 * GPIO Pin Configuration
 * ========================================================================= */

 /* Digital Inputs (Vehicle sensors ) */

/* Digital Inputs (Vehicle sensors) */
#define DI1_PORT        GPIOD
#define DI1_PIN         GPIO_PIN_2
#define DI2_PORT        GPIOD
#define DI2_PIN         GPIO_PIN_3
#define DI3_PORT        GPIOD
#define DI3_PIN         GPIO_PIN_4
#define DI4_PORT        GPIOD
#define DI4_PIN         GPIO_PIN_7

/* Relay Outputs */
#define RELAY1_PORT     GPIOB
#define RELAY1_PIN      GPIO_PIN_3
#define RELAY2_PORT     GPIOB
#define RELAY2_PIN      GPIO_PIN_2
#define RELAY3_PORT     GPIOB
#define RELAY3_PIN      GPIO_PIN_1
#define RELAY4_PORT     GPIOB
#define RELAY4_PIN      GPIO_PIN_0
#define RELAY5_PORT     GPIOC
#define RELAY5_PIN      GPIO_PIN_3
#define RELAY6_PORT     GPIOC
#define RELAY6_PIN      GPIO_PIN_4

/* ============================================================================
 * UART1 Configuration (replaces the former W5500/SPI network interface -
 * board now talks over a plain serial COM port instead of Ethernet)
 * ========================================================================= */

/* UART1 default pins on STM8S003K3 (no remap) */
#define UART1_TX_PORT   GPIOD
#define UART1_TX_PIN    GPIO_PIN_5
#define UART1_RX_PORT   GPIOD
#define UART1_RX_PIN    GPIO_PIN_6

#define UART_BAUDRATE   115200UL

#endif
