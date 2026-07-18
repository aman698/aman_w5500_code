# AMAN_W5500_CODE

STM8S003K3 + WIZnet W5500 based Ethernet relay/IO controller.

The board runs a single TCP server on the network. Any TCP client (a PC
running **Hercules**, a SCADA/HMI, a script, etc.) connects to it, sends
short ASCII commands to drive 6 relays and to (re)configure the card's IP,
and continuously receives an ASCII status line reporting the 4 digital
inputs and the 6 relay outputs.

---

## 1. Hardware

| Function            | Pin    |
|---------------------|--------|
| SPI SCK             | PC5    |
| SPI MOSI            | PC6    |
| SPI MISO            | PC7    |
| W5500 CS            | PA3    |
| W5500 RESET         | PE5    |
| W5500 INT           | PF4 (wired, not used by firmware) |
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
| Default-IP button   | PB7 (`HARDRST_PORT`/`HARDRST_PIN`) |

Inputs and the reset button are pulled up internally and read **active
when the pin is LOW** (i.e. switch/contact pulls the pin to ground).

## 2. Network defaults

| Setting     | Value             |
|-------------|-------------------|
| IP          | `192.168.100.111` (unless a different IP was saved - see section 5) |
| Subnet mask | `255.255.255.0`   |
| Gateway     | `192.168.100.1`   |
| TCP port    | `5000`            |
| Connections | 1 at a time (single socket) |

---

## 3. Connecting with Hercules (SETUP utility)

1. **Set your PC's IP first.** The board uses a static IP, no DHCP.
   Give your PC's Ethernet adapter a manual IP on the same subnet, e.g.
   `192.168.100.10` / mask `255.255.255.0`, and connect it directly to
   the board (or through a switch) with an Ethernet cable.
2. Open **Hercules**, go to the **TCP Client** tab.
3. Set:
   - **IP**: `192.168.100.111` (or whatever IP the board currently has)
   - **Port**: `5000`
4. Click **Connect**.
5. As soon as it connects, a status line appears automatically, e.g.:
   ```
   IN:0000 OUT:000000
   ```
   This repeats automatically (see section 7) - that's normal, not a bug.
6. To send a command, type it in Hercules's **Send** box (plain text,
   `HEX` checkbox left **unchecked**) and click **Send**. See sections 4-6
   for the exact command formats.
7. If the connection ever drops, just click **Connect** again - the
   board is always listening in the background and will accept the new
   connection immediately.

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
internally, but it only goes out over the network with the next
heartbeat/input-trigger send - so expect up to ~300 ms before you see it
reflected in Hercules if no input is changing at the same time.

---

## 5. Change the board's IP: `I<a>.<b>.<c>.<d>`

**Example:** send `I192.168.100.222` to change the IP to
`192.168.100.222`.

- Plain ASCII text, same as relay commands (any `\r\n` Hercules appends
  is ignored).
- Send it **on its own** - don't mix it with a relay command in the same
  Send.
- The new IP is written to the STM8's internal Data EEPROM immediately,
  so **it survives a power cycle** - next boot comes up on the new IP
  automatically (no need to send the command again).
- The current TCP connection drops right away (its own IP just changed
  under it). **Reconnect Hercules to the new IP**, same port `5000`.

## 6. Reset to the default IP (the button)

Press and **hold the button on PB7 for about 2-3 seconds** (a quick tap
does nothing - this is deliberate, so an accidental bump/brush of the
button can't wipe a configured IP).

Holding it past ~2-3 seconds:
- Re-applies the factory default IP `192.168.100.111`
- Saves it to EEPROM (so it also survives the next power cycle)
- Reopens the network socket on it immediately

Use this if a custom IP was set and forgotten, or the board is
unreachable at its last-known address.

---

## 7. Status output (board -> PC)

Every connected client continuously receives 20-byte ASCII lines:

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
- once immediately on connect,
- every ~300 ms as a heartbeat (lets the PC detect a stalled link even
  when nothing is changing),
- immediately whenever an input changes state ("instant trigger").

An input change is only reported once it reads the same on two
consecutive ~10 ms passes (debounce), so switch bounce / electrical noise
on the DI wiring can't flood Hercules with junk lines.

## 8. Power-on relay pulse ("board is up" indicator)

On every power-up/reset, all 6 relays click **ON together for ~500 ms**,
then **OFF** - before the network even starts. This is purely a visual/
audible "the board booted" signal and has nothing to do with any TCP
command; it happens whether or not anything is connected.

---

## 9. Stability notes (background, for maintainers)

The socket/input path used to be able to lock up under load (relays were
always fine - it was specifically input-heavy traffic that triggered it).
Root cause and fixes, in short:

- `socket.c` had several `while(getSn_CR(sn));`-style waits with **no
  timeout** - a corrupted SPI transaction (e.g. from relay-switching EMI)
  could spin one of these forever. All such waits are now bounded and
  return `SOCKERR_TIMEOUT` instead.
- `main.c` now reacts to that: a hardware-level timeout runs
  `wizchip_recover()` (full `W5500_Reset()` + `W5500_Init()`); a normal
  disconnect/status error just tears the TCP connection down so the state
  machine reopens it.
- Socket 0 now owns the entire 16 KB W5500 TX/RX buffer (previously split
  8/8 with the never-used socket 1).
- Input reads are debounced, and a state change only advances internally
  once it has actually been sent - a momentarily-full TX buffer can no
  longer silently drop a change.
- Every state in the main loop (including `SOCK_LISTEN`, i.e. idle/
  waiting-for-connection) now paces at a consistent ~10 ms per pass -
  earlier, the idle state had no delay at all, which also made the
  button hold-time in section 6 unreliable while nothing was connected.
- An independent watchdog (IWDG, ~2 s timeout, refreshed once per main
  loop pass) is a last-resort recovery if the loop ever wedges for a
  reason not covered above. Note: a hardware debugger halting the MCU on
  a breakpoint will NOT feed the watchdog, so the board resets itself
  after ~2 s while halted - expected, not a bug.
- The EEPROM code does **not** use Cosmic's `@eeprom` qualifier, because
  that pulls in Cosmic's runtime EEPROM-write helper which expects flat
  register symbols (`_FLASH_CR2` etc.) that ST's struct-based `stm8s.h`
  here doesn't provide, and fails to link. Instead, `main.c` unlocks
  `FLASH->DUKR` itself and writes through plain volatile pointers at the
  fixed EEPROM address `0x4000`.

### Hardware note (not a firmware fix, worth checking if resets persist)

Relays are inductive loads. Missing/undersized flyback diodes across the
relay coils, or a relay-driver ground sharing a noisy return path with
the W5500/SPI ground, can inject a glitch onto the SPI lines or sag the
supply when a relay switches. The fixes above make the firmware recover
automatically instead of hanging, but if resets are still frequent,
check the flyback diodes and the SPI/W5500 decoupling and ground layout.

## 10. Flash budget (STM8S003K3 = 8 KB)

The original build used 8054/8192 bytes (~138 bytes free - essentially no
headroom). Dead code that was linked in but never called anywhere in this
project was removed to make room for the fixes and features above:
`ctlwizchip()`, `ctlnetwork()`, all `wizphy_*()`, `wizchip_getnetinfo()`,
`wizchip_setnetmode()/getnetmode()`, `wizchip_settimeout()/gettimeout()`,
`wizchip_clrinterrupt()` and the other interrupt-mask helpers,
`reg_wizchip_cris_cbfunc()`, `reg_wizchip_bus_cbfunc()`,
`reg_wizchip_spiburst_cbfunc()`, `wiz_recv_ignore()`,
`CLK_PeripheralClockConfig()`, `CLK_GetClockFreq()`, `GPIO_Write()`.

After that cleanup plus the stability fixes, a real rebuild showed
**~1675 bytes free** (`.text 6268 + .const 148 + .bsct 93 + .init 8 =
6517/8192`) - confirmed by an actual compile at that point in time. The
IP-set/EEPROM/button/status-format/pacing features added afterward use
some of that headroom; rebuild and check `Debug/aman-w5500.map` for the
current exact number.

`Library/src/stm8s_uart1.c` and `Library/inc/config.h` are not part of
the build at all (not referenced by the `.lkf` link file / not
`#include`d by `main.c`), so they cost zero flash either way and were
left alone. If UART is ever wired up later: `stm8s_uart1.c` calls
`CLK_GetClockFreq()` for baud-rate calculation, which was removed above
as dead code - it would need to be restored at that point.
