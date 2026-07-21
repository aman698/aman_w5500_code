# AMAN_W5500_CODE

STM8S003K3 based UART/serial relay & digital-input controller.

The board talks over a plain UART (COM port) instead of a network. A PC
running **Hercules** (or any terminal that can do raw serial), a SCADA/HMI,
or a script connects to the board's serial port, sends short ASCII commands
to drive 6 relays, and continuously receives an ASCII status line reporting
the 4 digital inputs and the 6 relay outputs.

---

## 1. Hardware

| Function            | Pin    |
|---------------------|--------|
| UART1 TX (board->PC)| PD5    |
| UART1 RX (PC->board)| PD6    |
| Relay R1            | PB3    |
| Relay R2            | PB2    |
| Relay R3            | PB1    |
| Relay R4            | PB0    |
| Relay R5            | PC3    |
| Relay R6            | PC4    |
| Input DI1           | PD2    |
| Input DI2           | PD3    |
| Input DI3           | PD4    |
| Input DI4           | PD7    |

Inputs are pulled up internally and read **active when the pin is LOW**
(i.e. switch/contact pulls the pin to ground).

## 2. Serial defaults

| Setting     | Value                    |
|-------------|--------------------------|
| Baud rate   | `9600` (see `UART_BAUDRATE` in `Library/inc/config.h`) |
| Data bits   | 8                        |
| Parity      | None                     |
| Stop bits   | 1                        |
| Flow control| None                     |

PD5/PD6 need a UART-to-USB (or RS232) adapter wired to the PC's COM port:
board TX (PD5) -> adapter RX, board RX (PD6) -> adapter TX, plus a common
ground between board and adapter.

---

## 3. Connecting with Hercules (SETUP utility)

1. Open **Hercules**, go to the **Serial** tab.
2. Select the COM port your UART adapter enumerated as.
3. Set **9600 8N1** (baud 9600, 8 data bits, no parity, 1 stop bit) to match
   `UART_BAUDRATE` in `config.h`.
4. Click **Open**.
5. A status line appears automatically and repeats (see section 6) - e.g.:
   ```
   IN:0000 OUT:000000
   ```
6. To send a command, type it in Hercules's **Send** box (plain text, `HEX`
   checkbox left **unchecked**) and click **Send**. See section 4 for the
   exact command format.

---

## 4. Relay control command

Format: `R<n>,<state>` - always exactly 4 ASCII characters.

| Byte      | Meaning                                  |
|-----------|-------------------------------------------|
| `R`       | fixed command letter                     |
| `1` - `6` | relay number                             |
| `,`       | fixed separator                          |
| `1` / `0` | `1` = energize (ON), `0` = de-energize (OFF) |

**Examples** (type in Hercules Send box):

| Send    | Effect              |
|---------|---------------------|
| `R1,1`  | Relay 1 ON          |
| `R1,0`  | Relay 1 OFF         |
| `R5,1`  | Relay 5 ON          |
| `R6,0`  | Relay 6 OFF         |

Multiple relay commands can be sent back-to-back in a single Send
(e.g. `R1,1R2,0R5,1`) - the firmware scans the whole received chunk and
applies every complete command in it, not just the first one.

A relay change updates the `OUT:` field of the status line immediately
internally, but it only goes out over the serial link with the next
heartbeat/input-trigger send - so expect up to ~300 ms before you see it
reflected in Hercules if no input is changing at the same time.

---

## 5. Status output (board -> PC)

Every 20-byte ASCII line sent looks like:

```
IN:dddd OUT:dddddd
```

- `IN:` + 4 digits = `DI1 DI2 DI3 DI4`, in order.
- `OUT:` + 6 digits = `R1 R2 R3 R4 R5 R6`, in order.
- Each digit is `'1'` (input active / relay energized) or `'0'`
  (inactive / de-energized).

**Example:** `IN:0000 OUT:100010` = no inputs active, relay 1 and relay 5
are ON, everything else OFF.

It is sent:
- every ~300 ms as a heartbeat (lets the PC detect a stalled link even
  when nothing is changing),
- immediately whenever an input changes state ("instant trigger").

An input change is only reported once it reads the same on two
consecutive ~10 ms passes (debounce), so switch bounce / electrical noise
on the DI wiring can't flood Hercules with junk lines.

## 6. Power-on relay pulse ("board is up" indicator)

On every power-up/reset, all 6 relays click **ON together for ~3 s**,
then **OFF** - before the UART link even starts. This is purely a visual/
audible "the board booted" signal and has nothing to do with any serial
command; it happens whether or not anything is connected.

---

## 7. Implementation notes (background, for maintainers)

This board previously ran a WIZnet W5500 (SPI) TCP/IP stack; that whole
stack (`w5500.c/.h`, `socket.c/.h`, `wizchip_conf.c/.h`, `stm8s_spi.c/.h`,
IP-set command, EEPROM-persisted IP, the PB7 "reset IP" button) has been
removed and replaced with STM8S's built-in UART1 peripheral:

- `Library/src/stm8s_uart1.c` / `stm8s_uart1.h` drive UART1 directly
  (default STM8S003K3 pins, no remap: TX=PD5, RX=PD6).
- Incoming bytes are captured by a UART1 RX-complete interrupt
  (`UART1_RX_IRQHandler` in `stm8_interrupt_vector.c`, vector slot `irq18`)
  into a small ring buffer, because the UART data register is only 1 byte
  deep and the main loop's ~10 ms pacing would otherwise risk losing bytes
  between polls. `main.c` drains the ring buffer each pass and applies the
  same `Rx,y` command parsing/resync logic the old socket-receive path
  used.
- Status frames are sent with a simple blocking byte-by-byte UART send
  (`uart_send_buf()`) - there's no equivalent of the W5500's TX-free-space
  check needed since it's a direct serial link, not a socket.
- `CLK_GetClockFreq()` (in `stm8s_clk.c`) was restored - `stm8s_uart1.c`
  needs it for baud-rate calculation. It had previously been stripped as
  dead code when only SPI/W5500 were in use; only the HSI-clock-source
  path is implemented since this project never switches to HSE/LSI.
- An independent watchdog (IWDG, ~2 s timeout, refreshed once per main
  loop pass) remains as a last-resort recovery if the loop ever wedges.
  Note: a hardware debugger halting the MCU on a breakpoint will NOT feed
  the watchdog, so the board resets itself after ~2 s while halted -
  expected, not a bug.

### Changing the baud rate

Edit `UART_BAUDRATE` in `Library/inc/config.h` and rebuild - the
mantissa/fraction divider is computed by `UART1_Init()` at runtime from
`CLK_GetClockFreq()`, so no other code needs to change.
