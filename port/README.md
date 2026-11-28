# Freespace Open for handhelds

[Freespace Open](https://www.hard-light.net/) (FSO) is the community-maintained engine for Volition's space combat game
**Freespace 2**. This port runs the current engine (v26.3, SDL3) on Linux handhelds with an ARM Mali GPU, flying with the
gamepad like a drone.

**You need your own copy of Freespace 2** (it is sold, for example, on GOG). No game data is included.

Tested on the **Anbernic RG40XX H** (Allwinner H700, Mali-G31) with MustardOS. It needs a 640x480 screen, two analog
sticks and an OpenGL ES 3.2 driver. Other Mali handhelds that use the same `libmali` "fbdev" driver may work, but are untested.

## Installing the game data

Copy these files from your Freespace 2 installation into `ports/freespaceopen/` on the SD card:

| from the install | to |
|---|---|
| `Root_fs2.vp`, `smarty_fs2.vp`, `sparky_fs2.vp`, `sparky_hi_fs2.vp`, `stu_fs2.vp`, `tango1_fs2.vp`, `tango2_fs2.vp`, `tango3_fs2.vp`, `warble_fs2.vp` | `ports/freespaceopen/` |
| the `.mve` cutscenes (`INTRO.MVE`, `COLOSSUS.MVE`, `MONO1-4.MVE`, `BASTION.MVE`, `ENDPART1.MVE`, `ENDPRT2A/B.MVE`; on GOG in `data2/` and `data3/`) | `ports/freespaceopen/data/movies/` |

The cutscenes are optional. File names may be in capitals; the launcher converts them.

## Controls

The first time you start, create a pilot: at the pilot screen click the name field with the cursor, then hold START and
press Y to type (see below).

**Flying** (drone-style, "mode 2"; the full map with a diagram is in `docs/CONTROLS.md` of https://github.com/eturpin/fso-handheld):

| | |
|---|---|
| Left stick up / down | throttle up / down (it keeps its speed when you let go) |
| Left stick left / right | yaw |
| Right stick up / down | pitch |
| Right stick left / right | roll |
| R2 / L2 | fire primary / secondary weapons |
| R1 / L1 | afterburner / match target speed |
| X / Y | target next closest hostile / next ship |
| A / B | target closest attacker / launch countermeasure |
| L3 / R3 (stick clicks) | full throttle / zero throttle |
| D-pad | look up / left / right / back |
| SELECT | pause / back (also targets the ship in the reticle) |

**Menus:** left stick moves the cursor, A clicks, B right-clicks, SELECT is Esc.

**START chord** (hold START, then press): Y = on-screen text entry, A = Enter, B = equalize shields, X = FSO's advanced options
(from the Options screen).

**Typing** (pilot names): click the text field, hold START and press Y. Then D-pad up / down cycles through the characters, right
or A adds the one shown, left or B deletes one, Y switches between capitals and lower case, START finishes and SELECT leaves.

All flight bindings can be changed in the game's Options > Controls screen.

## Performance

The tutorial mission runs at about 50-60 FPS, depending on the graphics settings (the screen refreshes at 60 Hz). Some notes:

* The handheld heats up quickly in the "performance" CPU governor and then slows its GPU down to protect itself; the
  default governor gives smoother results in long sessions.
* Bloom can be turned down or off in the advanced options (START + X in the Options screen) if a scene is too slow.
* Extra command line flags can be put in `ports/freespaceopen/extra_args.txt` (for example `-no_post_process`).
  See the [command line reference](https://wiki.hard-light.net/index.php/Command-Line_Reference).

Settings, pilots and logs are in `ports/freespaceopen/conf/`; the last launches' game logs are in `ports/freespaceopen/logs/`.

## What is in the port

* `fs2_open.aarch64` - Freespace Open built from the upstream sources plus the patches listed below.
* `libs.aarch64/` - SDL3 with a Mali fbdev video driver, and a small LGPL build of FFmpeg for the cutscenes. The rest comes
  from the system (OpenAL, libpng, ...).
* `handheld/` - a mod with the control layout for the gamepad.
* `fso.gptk` - the [gptokeyb2](https://github.com/PortsMaster/gptokeyb2) setup for the menu cursor and text entry.

The changes that make the engine run well on this class of GPU (a shader fix for GPUs with 4 render targets, a different
way to feed small 2D draws to the driver, a cheaper bloom, ...) are on the branch `gles-handheld` of
https://github.com/eturpin/fs2open.github.com. The port's sources: https://github.com/eturpin/fso-handheld

## Building

Everything is reproducible from the scripts in `tools/` of https://github.com/eturpin/fso-handheld (cross toolchain, SDL3,
FFmpeg, FSO and the package itself); see `docs/BUILDING.md` there.

## Licenses

Freespace Open is released under the [FSO license](freespaceopen/licenses/FreespaceOpen-Copying.md) (non-commercial). SDL3 is under the zlib
license, FFmpeg under the LGPL 2.1 (its source is available from ffmpeg.org, version 6.1.2, configured as in
`tools/build-ffmpeg-slim.sh`), libjpeg-turbo under the BSD / IJG licenses. The licenses are in `freespaceopen/licenses/`.
