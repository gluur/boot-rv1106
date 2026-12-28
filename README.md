# Gluur boot chain for the RV1106

> [!IMPORTANT]
> **This repository has moved** to [`soc/rv1106/boot`](https://github.com/gluur/gluur/tree/main/soc/rv1106/boot) in `gluur/gluur`, next to the kernel for the same chip.
> Nothing changes here any more. The first stage in the new place also has no code that writes the fuses of the chip. The one from here has such code, but only reads with it.

This repository builds the first stage (SPL) and U-Boot for KVM devices with a Rockchip RV1106. For now that is the Luckfox PicoKVM, as a test board. The JetKVM has the same chip.

It is a part of Gluur, open source software to see and control a computer from a browser.

> [!WARNING]
> This is in development. It goes on in `gluur/gluur`.

## Where it goes

| Place on the card | What | From |
|---|---|---|
| 32 KiB | Header, Rockchip's memory file, first stage (SPL) | `spl.bin` from here; [`gluur/gluur`](https://github.com/gluur/gluur) adds the rest |
| 8 MiB | U-Boot | `u-boot.itb` from here |
| 16 MiB | FAT16 partition with kernel, device tree and a small system | `gluur/gluur` |

Rockchip's memory file is closed. It is in `firmware/rv1106` of `gluur/gluur`.

## Building

You need a PC with Linux, GCC 14 for `arm-linux-gnueabihf`, `flex`, `bison`, `bc` and about 300 MB of space.

1. Set `WORK` to a build folder.
2. Put `sysdrv/source/uboot/u-boot` of `LuckfoxTECH/luckfox-pico`, commit `9765a709db7dc0732a53f1665e0c0f0074764ec7`, in `$WORK/uboot/src`, with its path.
3. `scripts/env.sh` names the places of the tools. For other places, write your own file and set `ENV`.
4. Run `scripts/build.sh`. The results are `spl.bin` and `u-boot.itb` in `$WORK/uboot/result`.

## Why this U-Boot

The standard U-Boot has no RV1106. `dormancygrace/NanoKVM-OS` has patches for it, but by its own words they never ran. Luckfox's is the one these boards ship with, so for the first start there are fewer unknowns. The standard one is the better choice later.

What we changed:

- no OP-TEE: Linux runs in the secure state, as the kernel patches expect
- no A/B systems, and a normal partition table
- a fixed start command, which loads `zimage`, `board.dtb` and `initrd.gz` from the first partition of the card

`uenv.txt` on that partition can change U-Boot's settings.

The start command never uses the eMMC. The first stage and U-Boot do initialise it and may read it. We found no write to it on this way, but did not check all of U-Boot.

## Tested

- The first stage packed by `gluur/gluur` is equal, byte for byte, to that of U-Boot's `mkimage`, with random bytes in place of the memory file.
- **Not** tested: the memory file, the first stage and U-Boot on a board.

## Licence

| Part | Licence |
|---|---|
| `patches/`, `config/` | GPL-2.0-or-later, like U-Boot, in [`LICENSE`](LICENSE) |
| `scripts/` and texts | BSD 3-Clause, in [`LICENSE-BSD`](LICENSE-BSD) |
