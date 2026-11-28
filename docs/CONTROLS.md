# Freespace Open on the RG40XX H: input map

```
        L2 (fire secondary)                          R2 (fire primary)
        L1 (match target speed)                      R1 (afterburner)
   +---------------------------------------------------------------------+
   |                                                                     |
   |    D-pad: look                                         Y  target    |
   |     up / left / right / back                         X     next     |
   |                                                        (hostile)  B |
   |                                                              A      |
   |   LEFT STICK                                      RIGHT STICK       |
   |    up/down  = throttle                             up/down = pitch  |
   |    left/right = yaw                           left/right = roll     |
   |    click (L3) = full throttle                click (R3) = zero thr. |
   |                                                                     |
   |        SELECT = pause / back         START = chord key (hold it)    |
   +---------------------------------------------------------------------+
```

## Flying

| Input | Action |
|---|---|
| Left stick up / down | throttle up / down. It is a rate, not a position: it keeps its speed when you let go |
| Left stick left / right | yaw (turn) |
| Right stick up / down | pitch |
| Right stick left / right | roll (bank) |
| L3 (click left stick) | full throttle |
| R3 (click right stick) | zero throttle |
| R2 | fire primary weapons |
| L2 | fire secondary weapons |
| R1 | afterburner (hold) |
| L1 | match target speed |
| X | target the next closest hostile |
| Y | target the next ship |
| A | target the closest ship that is attacking you |
| B | launch a countermeasure |
| SELECT | pause menu / back (also targets the ship in your reticle) |
| D-pad up / left / right / down | look up / left / right / back |

## Menus

| Input | Action |
|---|---|
| Left stick | move the cursor |
| A | left click |
| B | right click |
| SELECT | Esc (back) |

## START chord (hold START, then press)

| Chord | Action |
|---|---|
| START + Y | on-screen text entry (see below), for example to name a pilot |
| START + A | Enter |
| START + B | equalize shields (the Q key) |
| START + X | open FSO's advanced options (F3) from the Options screen |

Pressing START alone does nothing.

## Text entry (START + Y)

Click the text field first. While text entry is on, the buttons change and the menu clicks are off:

| Input | Action |
|---|---|
| D-pad up / down | cycle through the characters (A-Z, a-z, space, 0-9); the character appears in the field |
| D-pad right, or A | accept it and move on |
| D-pad left, or B | delete one character |
| Y | switch between capitals and lower case |
| START | finish |
| SELECT | leave text entry |

## Everything else

FSO has many more commands (cargo scan, wingmen orders, views, ...). They live on the keyboard and cannot be reached from the
gamepad. Their bindings can be seen in Options > Controls; the two slots of each command are a key and a joystick button, and
all joystick buttons are already used above. If you need a command often, swap it with one you do not use there.

Where this comes from: the flight bindings are in `port/freespaceopen/handheld/data/tables/controlconfigdefaults.tbl`, the menu cursor, the
text entry and the START chord are in `port/freespaceopen/fso.gptk`.
