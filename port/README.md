# Freespace Open for handhelds

[Freespace Open](https://www.hard-light.net/) (FSO) is the community-maintained engine for Volition's space combat game
**Freespace 2**. This port runs the current engine (v26.3, SDL3) on Linux handhelds with an ARM Mali GPU, flying with the
gamepad like a drone.

**You need your own copy of Freespace 2** (it is sold, for example, on GOG). No game data is included.

Tested on the **Anbernic RG40XX H** (Allwinner H700, Mali-G31) with MustardOS. It needs a 640x480 screen, two analog
sticks and an OpenGL ES 3.2 driver. Other Mali handhelds that use the same `libmali` "fbdev" driver may work, but are untested.

## Installing the game data

The port needs the data files of a retail copy of Freespace 2: 9 `.vp` files (about 1.2 GB) and, optionally, the 10
`.mve` cutscenes (about 0.7 GB). They must be the patched version 1.2 files; the GOG installer has those. The
FreeSpace Wiki page [Installing FreeSpace 2](https://wiki.hard-light.net/index.php/Installing_FreeSpace_2) has more
background.

### 1. Get the files

**GOG, on Linux or macOS (no install needed).** GOG sells Freespace 2 as one installer, `setup_freespace2_<version>.exe`
(download the offline "backup" installer from your GOG library). [innoextract](https://constexpr.org/innoextract/)
unpacks it without running it (on Debian/Ubuntu: `sudo apt install innoextract`; on macOS: `brew install innoextract`):

```
mkdir fs2 && cd fs2
innoextract /path/to/setup_freespace2_2.0.0.8.exe
```

This creates a folder `app/` with the game: the `.vp` files are directly in `app/`, the cutscenes are in `app/data2/` and
`app/data3/`. (Tested with `setup_freespace2_2.0.0.8.exe` and innoextract 1.9.)

**GOG, on Windows.** Run the installer (or install through GOG Galaxy). The install folder has the same layout as `app/`
above.

**Steam.** In Steam, right-click Freespace 2 > Manage > Browse local files to open the game folder; the `.vp` files are
there. (Not tested with a Steam copy.)

**CDs.** Install from the CDs on Windows (or Wine) and apply the
[1.2 patch](https://wiki.hard-light.net/index.php/Installing_FreeSpace_2) if your copy is older; on Linux/macOS,
[Unshield](https://github.com/twogood/unshield) can extract the files from the CD's `.cab` files instead. The cutscenes
are not installed: copy the `.mve` files from the CDs.

**Knossos.NET.** If you already use [Knossos.NET](https://knossoslauncher.com/) on a PC, it can install the retail game
from the GOG installer; the files above are then in its Freespace 2 folder.

### 2. Copy them to the SD card

| files | where they are | copy to |
|---|---|---|
| `Root_fs2.vp`, `smarty_fs2.vp`, `sparky_fs2.vp`, `sparky_hi_fs2.vp`, `stu_fs2.vp`, `tango1_fs2.vp`, `tango2_fs2.vp`, `tango3_fs2.vp`, `warble_fs2.vp` | the top of the game folder (`app/`) | `ports/freespaceopen/` |
| `INTRO.MVE`, `COLOSSUS.MVE`, `MONO1.MVE` | `data2/` | `ports/freespaceopen/data/movies/` (create it) |
| `BASTION.MVE`, `ENDPART1.MVE`, `ENDPRT2A.MVE`, `ENDPRT2B.MVE`, `MONO2.MVE`, `MONO3.MVE`, `MONO4.MVE` | `data3/` | `ports/freespaceopen/data/movies/` |

On muOS `ports/` is `/mnt/sdcard/ports/`. Ignore the other `.vp` files in `data2/` and `data3/` (copies, and the CD
versions `tangoA`/`tangoB`) and everything else (the Windows programs, FRED documentation). The cutscenes are optional,
and their names may stay in capitals: the launcher renames them. If `Root_fs2.vp` is missing, the game shows a message
instead of starting.

## Controls

The first time you start, create a pilot: at the pilot screen click the name field with the cursor, then press START to
type (see below).

**Flying** (the right stick aims; the full map with a diagram is in `docs/CONTROLS.md` of https://github.com/eturpin/fso-handheld):

| | |
|---|---|
| Right stick | pitch (up / down) and yaw (left / right) |
| Left stick | throttle up / down (it keeps its speed when you let go) and roll (left / right) |
| R2 / R1 | fire primary / secondary weapons |
| L1 | afterburner |
| L3 / R3 (stick clicks) | launch countermeasure / full throttle |
| D-pad | targeting: up = next closest hostile, down = closest attacker, left = ship in reticle, right = next ship |
| A / B | match target speed / equalize shields |
| X / Y | cycle primary / secondary weapons |
| SELECT | pause / back |

**Hold L2** for the rare commands: L2 + A = communications menu (wingman orders; keep L2 held and pick the entries by
number: D-pad = 1-4, left stick = 5-8 clockwise from up, L3 / R3 = 9 / 10, right stick down / up = next / previous page),
L2 + R1 = enter subspace (ends the mission when you are told to depart), L2 + B = request rearm, L2 + X = secondary firing
rate, L2 + Y = target escort ship, L2 + R2 = forward thrust, L2 + L1 / START = automatic speed matching / targeting,
L2 + SELECT = advanced options (in the Options screen).

**The tutorial** names keyboard keys; `docs/CONTROLS.md` has a table of which button each one is (for example "A" = hold
L2 + R2, "Alt-J" = L2 + R1, "C" = L2 + A).

**Menus:** left stick moves the cursor, A clicks, B right-clicks, SELECT is Esc.

**Typing** (pilot names): click the text field and press START. Then D-pad up / down cycles through the characters, right
or A adds the one shown, left or B deletes one, Y switches between capitals and lower case, START finishes and SELECT leaves.

All flight bindings can be changed in the game's Options > Controls screen (per pilot), or for everyone in
`freespaceopen/handheld/data/tables/controlconfigdefaults.tbl` and `freespaceopen/fso.gptk`; `docs/CONTROLS.md` of
https://github.com/eturpin/fso-handheld explains both, with the button numbers. Keep "Mouse Input Mode" on Joy-0.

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
