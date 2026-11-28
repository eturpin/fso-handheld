#!/bin/bash
# PORTMASTER: freespaceopen.zip, Freespace Open.sh

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/freespaceopen"
cd "$GAMEDIR"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# --- the retail game data is not part of the port ---------------------------------------------------------------------
if [ ! -f "$GAMEDIR/Root_fs2.vp" ]; then
  msg="Freespace 2 data not found. Copy the .vp files of your own copy of Freespace 2 (for example from GOG) into ports/freespaceopen/ - see the README."
  echo "$msg"
  command -v pm_message >/dev/null && pm_message "$msg"
  sleep 5
  pm_finish
  exit 1
fi

# The movies are looked up with their exact (lower case) names; a Windows install has them in capitals.
if [ -d "$GAMEDIR/data/movies" ]; then
  for f in "$GAMEDIR"/data/movies/*; do
    lower="$(dirname "$f")/$(basename "$f" | tr 'A-Z' 'a-z')"
    [ "$f" != "$lower" ] && [ ! -e "$lower" ] && mv "$f" "$lower"
  done
fi

# --- environment ------------------------------------------------------------------------------------------------------
export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$LD_LIBRARY_PATH"
[ -e "$GAMEDIR/libs.${CFW_NAME}.${DEVICE_ARCH}" ] && export LD_LIBRARY_PATH="$GAMEDIR/libs.${CFW_NAME}.${DEVICE_ARCH}:$LD_LIBRARY_PATH"

# Video: devices with a DRM device (Rockchip, ROCKNIX with Panfrost, ...) use SDL's own KMSDRM driver; the others (muOS,
# Knulli on the H700) have only /dev/fb0 and use the Mali fbdev driver of the bundled SDL3.
if ls /dev/dri/card* >/dev/null 2>&1; then
  unset SDL_VIDEODRIVER
else
  export SDL_VIDEODRIVER=mali
fi
# muOS rotates its panels inside its own SDL2; the Mali driver of the bundled SDL3 does not do that yet.
[ "${SDL_ROTATION:-0}" != "0" ] && echo "WARNING: this device's panel is rotated (SDL_ROTATION=$SDL_ROTATION); the picture will be sideways."
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/var/run}" # where muOS' PipeWire socket is
export XDG_DATA_HOME="$GAMEDIR/conf"                 # pilots, settings and logs live in ports/freespaceopen/conf
mkdir -p "$XDG_DATA_HOME"
FSO_DATA="$XDG_DATA_HOME/HardLightProductions/FreeSpaceOpen/data"

$ESUDO chmod 666 /dev/tty1 /dev/uinput 2>/dev/null

# --- first run: tell the game which controller to use -----------------------------------------------------------------
# FSO only reads a joystick that is named in its settings, by GUID, and the GUID differs between devices. -joy_info prints
# the connected ones. UseMouse=true is shown as "Joy-0" in the options: FSO then adds the mouse (gptokeyb2's left-stick
# cursor) to the stick's yaw/throttle axes. With "Mouse" it would apply FSO's default mouse bindings and also pitch.
SETTINGS="$FSO_DATA/handheld_settings.ini"
if ! grep -q '^Joystick=' "$SETTINGS" 2>/dev/null; then
  guid=$(./fs2_open.${DEVICE_ARCH} -joy_info 2>/dev/null | sed -n 's/.*"guid": *"\([0-9A-Fa-f]*\)".*/\1/p' | head -n1)
  if [ -n "$guid" ]; then
    mkdir -p "$FSO_DATA"
    if grep -q '^\[Input\]' "$SETTINGS" 2>/dev/null; then
      sed -i "/^\[Input\]/a Joystick={\"guid\":\"$guid\",\"id\":-1}" "$SETTINGS"
    else
      printf '\n[Input]\nUseMouse=true\nJoystick={"guid":"%s","id":-1}\n' "$guid" >> "$SETTINGS"
    fi
  fi
fi

# --- controls ---------------------------------------------------------------------------------------------------------
# gptokeyb2 only provides the menu cursor and the on-screen text entry; flying is bound inside the game
# (freespaceopen/handheld/data/tables/controlconfigdefaults.tbl).
$GPTOKEYB2 "fs2_open.${DEVICE_ARCH}" -c "$GAMEDIR/fso.gptk" > /dev/null &

# SDL looks for input devices once, at start-up, so make sure gptokeyb2's virtual keyboard and mouse exist first.
for _ in 1 2 3 4 5 6 7 8 9 10 11 12; do
  grep -q "Fake Absolute Mouse" /proc/bus/input/devices && break
  sleep 0.25
done

pm_platform_helper "$GAMEDIR/fs2_open.${DEVICE_ARCH}" >/dev/null

# The game reads the raw joystick: with a gamepad mapping SDL reports every button twice (raw and gamepad numbering).
unset SDL_GAMECONTROLLERCONFIG SDL_GAMECONTROLLERCONFIG_FILE

# --- run --------------------------------------------------------------------------------------------------------------
# Extra command line flags can be put in extra_args.txt (see the README).
./fs2_open.${DEVICE_ARCH} -window -res ${DISPLAY_WIDTH}x${DISPLAY_HEIGHT} -mod handheld -simple_strokes $(cat "$GAMEDIR/extra_args.txt" 2>/dev/null)

# keep the last few game logs: problems that only show on some launches are otherwise overwritten by the next run
mkdir -p "$GAMEDIR/logs"
cp "$FSO_DATA/fs2_open.log" "$GAMEDIR/logs/fs2_open-$(date +%Y%m%d-%H%M%S).log" 2>/dev/null
ls -1t "$GAMEDIR"/logs/fs2_open-*.log 2>/dev/null | tail -n +8 | xargs -r rm -f

pm_finish
