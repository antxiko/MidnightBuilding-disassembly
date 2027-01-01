# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 5,886 bytes |
| Data | 10,498 bytes |
| Instructions | 2,707 |
| Commented | 1,167, 43.1% |
| Routines and labels | 302 |
| sha1 of the dump | `5460aa3be896ad949bea75444bc6e7e072a859b8` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 111 are written by hand, on top of the routine names; the rest say which variable, which data or which routine each thing is.

## The light is a piece of the map

The whole floor is always in memory, in a table of 32 by 21 squares. There is nothing on the screen. At each step, `pinta_lo_iluminado` (0x89E9) copies the nine by nine around you, and another routine **erases the row left behind**. Turning the light off means not copying.

## The walls are characters

To know whether you fit, the game looks at the character in the next square: 0 to 3, wall; 4 and up, floor. Keys, safe and door are floor with a different picture.

When half of the thief bumps into a corner, **the game nudges him** so that he fits into the corridor. Guards do not get that favour: they do not need it, since they always move squarely.

## Eight floors in 4.5 KB

Each one is 30 by 19 bytes, uncompressed, plus eight more: where the thief and the three guards start.

![the figures](imagenes/figuras.png)

*Every figure in the game is 8 by 8 dots: the thief and the guards, the shot and the guard on the ground.*

## Left over

- Two ways of clearing the screen that are never reached.
- The repeated piece of the music player, 302 bytes.
- The last 2,800 bytes, empty.

## What has been checked

- All eight floors, each one complete and with the keys only. We have not played them in a row.
- The program first asks the game how far one can walk and tries every step on a copy of the machine, which a player cannot do.
- Walking twice as fast with keyboard and joystick at once: checked on the emulator, 32 dots instead of 16 in the same time.
- It has not been tested on a real MSX.
