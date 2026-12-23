# AMAN_W5500_CODE

STM8S003K3 + WIZnet W5500 relay/IO controller. The MCU runs a single TCP
server; a PC (or any TCP client) connects to it, sends short ASCII commands
to drive 6 relays and to (re)configure the card's IP and MAC, and receives a
continuous ASCII status stream of the 4 digital inputs and the 6 relay
outputs.

## Hardware

| Function        | Pin          |
|-----------------|--------------|
| SPI SCK         | PC5          |
| SPI MOSI        | PC6          |
| SPI MISO        | PC7          |
| W5500 CS        | PA3          |
| W5500 RESET     | PE5          |
| W5500 INT       | PF4 (wired, not used by firmware) |
| Relay R1..R4    | PB3, PB2, PB1, PB0 |
| Relay R5, R6    | PC3, PC4 |
| Input DI1..DI4  | PD2, PD3, PD4, PD7 (pulled up; input is ACTIVE when pin reads LOW) |
| Default-IP button | PB7 (`HARDRST_PORT`/`HARDRST_PIN`, pulled up; active when pin reads LOW) |

Network: static IP, configured in `main.c` (`netinfo`), default
`192.168.100.111`, mask `255.255.255.0`, gateway `192.168.100.1` - unless a
different IP has been saved (see below), in which case the saved one is
used instead. The gateway always follows the IP's series (`a.b.c.1`), so
it changes together with the IP. TCP server listens on **port 5000**, one connection at a
time (socket 0 only; socket 1 is not used).

## Command protocol (PC -> controller)

### Relay control: `R<n>,<state>` (4 bytes, no line ending required)

| Bytes  | Meaning                                   |
|--------|--------------------------------------------|
| `R`    | fixed command letter                       |
| `1`-`6`| relay number                                |
| `,`    | fixed separator                             |
| `1`/`0`| `1` = energize relay, `0` = de-energize     |

Examples: `R1,1` turns relay 1 ON, `R1,0` turns it OFF, `R6,1` turns relay 6 ON.

Commands can be sent back-to-back in one TCP write (e.g. `R1,1R2,0`) - the
firmware scans the whole received chunk for every complete 4-byte command
instead of only looking at the first one.

### Change the card's IP: `I<a>.<b>.<c>.<d>`

Example: `I192.168.100.222` sets the IP to `192.168.100.222`.

The same command also moves the card to a different network series: the
gateway is always set to the new IP's first three numbers + `.1`.

| Command            | IP                | Gateway         |
|--------------------|-------------------|-----------------|
| `I192.168.100.222` | `192.168.100.222` | `192.168.100.1` |
| `I192.168.1.50`    | `192.168.1.50`    | `192.168.1.1`   |
| `I10.0.5.20`       | `10.0.5.20`       | `10.0.5.1`      |

- The mask stays `255.255.255.0`.
- The gateway is not stored separately: it's worked out from the saved IP
  at every boot (`set_gw_from_ip()`), so a card flashed with this firmware
  that already has an IP saved gets the matching gateway with no extra step.
- Don't give the card an IP ending in `.1` - that is the gateway's address.
- Send it as plain ASCII text (same as relay commands) - any trailing
  `\r\n` your terminal appends is ignored.
- The new IP is written directly to the STM8's Data EEPROM (address
  0x4000, byte-pointer writes after unlocking `FLASH->DUKR` - not via
  Cosmic's `@eeprom` qualifier, see the flash-budget note below for why)
  immediately, so it survives a power cycle.
- The current TCP connection is dropped right away (the IP under it just
  changed) and the socket reopens listening on the **new** IP - reconnect
  your PC client to that new address on port 5000.
- Send this on its own, not mixed with a relay command in the same write.

### Change the last MAC byte: `M:<hh>` (4 bytes)

Example: `M:3A` sets the MAC to `00:08:DC:11:22:3A`. The default is
`00:08:DC:11:22:33` (`DEFAULT_MAC_LAST` in `main.c`).

- `<hh>` is exactly 2 hex digits (`00`-`FF`, upper or lower case). Anything
  else is ignored and the MAC is left unchanged.
- Saved to Data EEPROM (byte at 0x4006, valid-marker at 0x4005) right away,
  so it survives a power cycle. It is stored separately from the IP:
  changing one does not touch the other.
- Like the IP command, the current TCP connection is dropped and the socket
  reopens with the new MAC. Send it on its own, not mixed with other commands.
- The PC may still have the old MAC cached for this IP, so reconnecting can
  take a few seconds. If it won't connect, clear that ARP entry on the PC:
  run `arp -d <card-ip>` in an administrator command prompt.
- If several cards are on the same network, give each one a different
  last byte.

### Reset to defaults: hold the button on PB7 for ~2-3 seconds

Holding `HARDRST` low for about 2-3 seconds (not a quick tap, to avoid an
accidental reset from a brush/bump) re-applies the compiled-in default IP
`192.168.100.111` **and** default MAC `00:08:DC:11:22:33`, saves both to
EEPROM, and reopens the socket with them. Use this if a custom IP/MAC was
set and forgotten.

## Status stream (controller -> PC)

Every established connection receives a 20-byte ASCII frame:

```
IN:dddd OUT:dddddd\r\n
```

- `IN:` is followed by 4 digits, one per `DI1..DI4`, in order.
- `OUT:` is followed by 6 digits, one per `R1..R6`, in order.
- Each digit is `'1'` (input active/pulled low, or relay energized) or
  `'0'` (inactive/de-energized).

Example: `IN:0000 OUT:100010` means no inputs are active, and relays 1
and 5 are ON, everything else OFF.

The frame is sent:
- once immediately on connect,
- every ~300 ms as a heartbeat (so the PC can detect a stalled link even
  with nothing changing),
- immediately whenever an input changes state ("instant trigger").

A relay command (`Rx,y`) updates the `OUT:` field right away, but only
goes out on the wire with the next input-triggered send or the next
~300 ms heartbeat - there's no separate "instant echo" for a relay-only
change, so expect up to ~300 ms latency before you see it reflected if no
input is changing at the same time.

An input reading only counts as changed once it has been read identically
on two consecutive ~10 ms loop passes (debounce), so contact bounce or
electrical noise on the DI lines can't flood the link with spurious
frames.

## What was fixed for stability (relay control was fine; the input/socket
path used to lock up under load)

The firmware previously had no protection against a stuck W5500/SPI
transaction: several loops in `socket.c` (`while(getSn_CR(sn));` etc.) and
the free-space wait inside `send()` looped **forever** with no timeout.
Relay commands rarely triggered this (small, one-off, always acked
quickly), but a burst of input changes drives many more `send()` calls
back-to-back, which is exactly the condition that could stall the TX
buffer or catch a corrupted SPI transaction mid-flight and hang the whole
firmware (matches the "works fine until inputs change a lot" symptom).

Fixes applied:
- Every blocking wait on a W5500 register in `socket.c` and the
  read-stability loops in `w5500.c` (`getSn_TX_FSR`/`getSn_RX_RSR`) are now
  bounded. On timeout the call returns `SOCKERR_TIMEOUT` instead of
  spinning forever.
- `main.c` now checks `send()`/`recv()` return values. A hardware-level
  timeout triggers `wizchip_recover()` (full `W5500_Reset()` +
  `W5500_Init()`); a normal disconnect/socket-status error just tears the
  TCP connection down so the state machine reopens it.
- Socket 0 now gets the entire 16 KB W5500 TX/RX buffer (previously split
  8/8 with the unused socket 1), giving more headroom before a send burst
  can fill the buffer.
- Input reads are debounced (see above) and a state change only advances
  `prev_state` once it has actually been sent - previously, if the TX
  buffer was momentarily full, a changed input was silently dropped and
  never retried.
- Multi-command parsing: a receive that contains more than one `Rx,y`
  command no longer discards everything after the first one.
- An independent watchdog (IWDG, ~2 s timeout, refreshed once per main
  loop pass) was added as a last-resort recovery if the loop ever truly
  wedges for a reason not covered above. **Note:** a hardware debugger
  halting the MCU (breakpoint) will NOT feed the watchdog and the board
  will reset itself after ~2 s while halted - expected behavior, not a bug.

### Hardware note (not a firmware fix, but worth checking)

Relays are inductive loads. If the relay coil flyback diodes are
missing/undersized, or the relay driver ground shares a noisy return path
with the W5500/SPI ground, switching a relay (or a noisy field input)
can inject a glitch onto the SPI lines or momentarily sag the supply.
The software fixes above make the firmware recover automatically from
this instead of hanging, but if resets/glitches are still frequent in
practice, check flyback diodes across every relay coil and the
SPI/W5500 decoupling/ground layout.

## Flash budget (STM8S003K3 = 8 KB flash)

The original build used **8054 of 8192 bytes** (only ~138 bytes free) -
essentially no room left for any fix. Dead code that was being linked in
but never called anywhere in this project was removed to reclaim space:

- `wizchip_conf.c`: `ctlwizchip()`, `ctlnetwork()`, all `wizphy_*()`,
  `wizchip_getnetinfo()`, `wizchip_setnetmode()/getnetmode()`,
  `wizchip_settimeout()/gettimeout()`, `wizchip_clrinterrupt()` and the
  other interrupt-mask helpers, `reg_wizchip_cris_cbfunc()`,
  `reg_wizchip_bus_cbfunc()`, `reg_wizchip_spiburst_cbfunc()`.
- `w5500.c`: `wiz_recv_ignore()`.
- `Library/src/stm8s_clk.c`: `CLK_PeripheralClockConfig()`,
  `CLK_GetClockFreq()` and their lookup tables - only
  `CLK_HSIPrescalerConfig()` is actually used.
- `Library/src/stm8s_gpio.c`: `GPIO_Write()` (unused; the code always uses
  `GPIO_WriteHigh`/`GPIO_WriteLow`).

After that cleanup plus the stability fixes above, a real rebuild
(`Debug/aman-w5500.map`) showed:

```
.text  6268   .const  148   .bsct(from) 93   .init 8   ->  6517 / 8192 used
```

i.e. **~1675 bytes free** at that point - confirmed by an actual compile,
not an estimate. The IP-set command / EEPROM persistence / reset-button /
`IN:`+`OUT:` status-frame features added after that measurement use some
of that headroom; rebuild again to see the current exact number.

Note on the EEPROM code specifically: it does **not** use Cosmic's
`@eeprom` storage-class qualifier, because that pulls in Cosmic's own
runtime EEPROM-write helper (`libm0.sm8`'s `eeprom.o`), which expects flat
register symbols (`_FLASH_CR2`, `_FLASH_NCR2`, `_FLASH_IAPSR`) that ST's
struct-based `stm8s.h` here doesn't provide (`FLASH->CR2` etc. instead),
so it fails to link. `main.c` instead unlocks `FLASH->DUKR` itself and
writes through plain volatile pointers at the fixed EEPROM address
(`0x4000`), which needs no extra library code at all.

`Library/src/stm8s_uart1.c` and `Library/inc/config.h` are not part of the
build at all (not referenced by the `.lkf` link file / not `#include`d by
`main.c`), so they cost zero flash either way - left alone. If UART is
ever wired up later, note `stm8s_uart1.c` calls `CLK_GetClockFreq()` for
baud-rate calculation, which was removed as dead code above; it would
need to be restored at that point.
