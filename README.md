# Freespace Open for Linux handhelds (Mali fbdev)

A ready-to-install port of [Freespace Open](https://www.hard-light.net/) (FSO), the community engine for Volition's
**Freespace 2**, for Linux handhelds with an ARM Mali GPU and the vendor `libmali` "fbdev" driver, such as the Anbernic
H700 devices running muOS. It is packaged in the [PortMaster](https://portmaster.games/) format but is not part of the
official PortMaster catalogue: you install it by copying files.

**You need your own copy of Freespace 2** (for example from GOG). No game data is included.

## Install

1. Download `freespaceopen.zip` from the [latest release](https://github.com/eturpin/fso-handheld/releases/latest)
   (needs PortMaster installed on the device, which muOS and Knulli ship).
2. Unzip it and copy, on the SD card:
   * `Freespace Open.sh` into the Ports folder (`ROMS/PORTS/` on muOS),
   * the `freespaceopen/` folder into `ports/` (on muOS: `/mnt/sdcard/ports/freespaceopen/`).
3. Add the game data from your own Freespace 2: 9 `.vp` files into `ports/freespaceopen/` and, optionally, the cutscenes
   into `ports/freespaceopen/data/movies/`. [port/README.md](port/README.md#installing-the-game-data) explains how to get
   them out of the GOG installer (with innoextract, no Windows needed) or from a Steam or Windows install.
4. Start "Freespace Open" from the Ports menu.

Controls, settings and performance notes are in [port/README.md](port/README.md); the full control map, and how to change
the controls for your handheld, are in [docs/CONTROLS.md](docs/CONTROLS.md).

## Devices

| Device | Firmware | Status |
|---|---|---|
| Anbernic RG40XX H (Allwinner H700, Mali-G31) | muOS 2606 | tested: plays, about 50-60 FPS in the tutorial |
| Other H700 devices with a 640x480 screen (RG35XX H/Plus/SP, RG40XX V, ...) | muOS, Knulli | should work, untested |
| Devices with a rotated panel (RG28XX) | muOS | picture will be sideways (rotation is not implemented) |
| Rockchip devices with KMS/DRM (ArkOS, ROCKNIX, ...) | | the bundled SDL3 includes KMSDRM, untested |

Reports from other devices are welcome (open an issue).

## What is in here

* `port/`: the package sources (launcher, gptokeyb2 setup, the `handheld` mod with the gamepad controls, port.json).
* `patches/series/`: the changes to the FSO engine. The same changes, as 3 commits on current FSO, are on the branch
  [eturpin/fs2open.github.com `gles-handheld`](https://github.com/eturpin/fs2open.github.com/tree/gles-handheld)
  ([diff against FSO](https://github.com/eturpin/fs2open.github.com/compare/scp-fs2open:master...gles-handheld)):
  OpenGL ES on Linux without X11, support for GPUs with only 4 render targets, and several speedups for tile-based GPUs.
* `patches/sdl3/`: a video driver for SDL3 that runs on the Mali fbdev driver (plain `/dev/fb0`, EGL surfaces from
  `struct fbdev_window`, evdev input, a software mouse cursor). It is only used where `/dev/mali0` exists and there is no
  DRM device.
* `tools/`: scripts that build everything from scratch on an x86-64 Linux PC (cross toolchain, SDL3, FFmpeg, the
  package), plus the profiling helpers used while tuning. See [docs/BUILDING.md](docs/BUILDING.md).
* `docs/`: build instructions, the control map, design notes and notes on issues found in FSO.

## Known issues and open work

* **Rotated panels** (RG28XX) are not supported: muOS rotates inside its own SDL2, and this SDL3 driver does not.
  muOS' SDL2 driver ([JohnnyonFlame/SDL-malifbdev-rot](https://github.com/JohnnyonFlame/SDL-malifbdev-rot)) shows how.
* **Mouse in flight:** gptokeyb2 turns the left stick into the menu cursor, and that mouse movement also reaches FSO in
  flight. With "Mouse Input Mode" set to Joy-0 (the launcher's default) it is added to roll and throttle; an intermittent
  diagonal drift has been seen once and not reproduced. Making flight ignore the mouse entirely would be more robust.
* **Controls on other devices:** the layout (right stick aims, hold L2 for rare commands and the communications menu) was
  only tested on the RG40XX H. It uses SDL gamepad numbering, so other devices SDL recognises as a gamepad should map the
  same way, but devices without stick clicks or with different shoulder buttons may need changes.
* An SDL3-over-SDL2 shim ([bmdhacks/SDL `sdl2-backend`](https://github.com/bmdhacks/SDL/tree/sdl2-backend)) was tried
  instead of the driver: video works through muOS' SDL2, but there is no visible mouse cursor, so FSO's menus are unusable.

## Licenses

The files of this repository are under the [MIT license](LICENSE). The FSO patches are under the
[FSO license](https://github.com/scp-fs2open/fs2open.github.com/blob/master/Copying.md) (non-commercial) like FSO
itself, the SDL3 patches under SDL's zlib license. The release package bundles FSO, SDL3 (zlib), FFmpeg 6.1.2 (LGPL 2.1)
and libjpeg-turbo; their licenses are inside it, in `freespaceopen/licenses/`.

This port was developed with the help of Claude Code, an AI coding assistant.
