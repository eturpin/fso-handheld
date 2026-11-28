# Freespace Open on Linux handhelds: input map

The layout puts aiming on the right stick (like FSO's joystick defaults and most space shooters), the weapons on the right
shoulder buttons, and everything you need *while* aiming on buttons that do not need the right thumb: the shoulders, the
D-pad (left thumb) and L3. Rare commands are on a layer: hold **L2** and press another button.

```
        L2 (hold: layer, see below)                  R2 (fire primary)
        L1 (afterburner)                             R1 (fire secondary)
   +---------------------------------------------------------------------+
   |                                                                     |
   |    D-pad: targeting                                Y  cycle         |
   |     up    next closest hostile                  X     secondary     |
   |     down  closest attacker              cycle primary       B shields|
   |     left  ship in reticle                             A match speed |
   |     right next ship                                                 |
   |   LEFT STICK                                      RIGHT STICK (aim) |
   |    up/down  = throttle                             up/down = pitch  |
   |    left/right = roll                            left/right = yaw    |
   |    click (L3) = countermeasure              click (R3) = full thr.  |
   |                                                                     |
   |        SELECT = pause / back         START = text entry             |
   +---------------------------------------------------------------------+
```

## Flying

| Input | Action |
|---|---|
| Right stick up / down | pitch |
| Right stick left / right | yaw (turn) |
| Left stick up / down | throttle up / down. It is a rate, not a position: it keeps its speed when you let go |
| Left stick left / right | roll |
| R2 | fire primary weapons |
| R1 | fire secondary weapons |
| L1 | afterburner (hold) |
| L3 (click left stick) | launch a countermeasure |
| R3 (click right stick) | full throttle |
| D-pad up | target the next closest hostile |
| D-pad down | target the closest ship that is attacking you |
| D-pad left | target the ship in your reticle |
| D-pad right | target the next ship |
| A | match the target's speed |
| B | equalize shields |
| X | cycle primary weapons |
| Y | cycle secondary weapons |
| SELECT | pause menu / back |

To slow down or stop, hold the left stick down.

## L2 layer (hold L2, then press)

While L2 is held the gamepad is hidden from the game, so these buttons only do what is listed here (and the ship keeps the
stick position it had when you pressed L2).

| Input | Action | FSO key |
|---|---|---|
| L2 + A | communications menu (wingman orders) | C |
| L2 + D-pad up / right / down / left | menu entries 1 / 2 / 3 / 4 | 1-4 |
| L2 + left stick up / right / down / left | menu entries 5 / 6 / 7 / 8 | 5-8 |
| L2 + L3 / R3 | menu entries 9 / 10 | 9 / 0 |
| L2 + right stick down / up | next / previous page of a long menu | Page Down / Up |
| L2 + R1 | enter subspace: ends the mission when you are told to depart | Alt-J |
| L2 + B | request rearm and repair | Shift-R |
| L2 + X | secondary weapon firing rate (single / dual) | Shift-/ |
| L2 + Y | target the next escort ship | E |
| L2 + R2 | forward thrust (hold) | A |
| L2 + L1 | toggle automatic speed matching | Alt-M |
| L2 + START | toggle automatic targeting | Alt-H |
| L2 + SELECT | open FSO's advanced options from the Options screen | F3 |

## The training missions

The tutorial tells you which **keyboard** key to press. On the gamepad:

| Tutorial says | Press |
|---|---|
| T (target next ship) | D-pad right |
| H (target closest hostile) | D-pad up |
| M (match speed) | A |
| A (forward thrust) | hold L2 + R2 |
| Tab (afterburner) | L1 |
| \ (full throttle) | R3 |
| Alt-J (subspace) | L2 + R1 |
| E (escort ship) | L2 + Y |
| . (cycle primary) | X |
| Shift-/ (firing rate) | L2 + X |
| C (communications) | L2 + A, then keep L2 held and pick the entry (see below) |
| Shift-R (rearm) | L2 + B |
| Alt-M (auto speed matching) | L2 + L1 |
| Alt-H (auto targeting) | L2 + START |

## Giving wingmen orders

Hold L2 the whole time: press A to open the communications menu, then pick each entry by its number (the menu shows them):
D-pad up / right / down / left = 1-4, left stick up / right / down / left = 5-8, L3 = 9, R3 = 10, right stick down / up =
next / previous page. Each level of the menu shows the numbers next to its entries. SELECT (Esc) closes the menu.

## Menus

| Input | Action |
|---|---|
| Left stick | move the cursor |
| A | left click |
| B | right click |
| SELECT | Esc (back) |
| START | text entry (below) |

## Text entry (START)

Click the text field first, then press START. While text entry is on, the buttons change and the menu clicks are off:

| Input | Action |
|---|---|
| D-pad up / down | cycle through the characters (A-Z, a-z, space, 0-9); the character appears in the field |
| D-pad right, or A | accept it and move on |
| D-pad left, or B | delete one character |
| Y | switch between capitals and lower case |
| START | finish (Enter) |
| SELECT | leave text entry |

## Changing the controls (for your device or your taste)

There are two ways; the first is per pilot, the second changes the defaults of the port.

**1. In the game, for one pilot.** Options > Controls lists every command with its two slots (usually a key and a gamepad
button). Select a slot and press the button you want; the screen shows what it detected (for example `Joy-0 Button 9`). When
you leave the screen after a change, FSO asks for a name for your custom preset (press START to type it). Your pilot then
uses that preset, so later changes to the port's defaults (below) no longer apply to it until you pick the defaults again
there.

**2. In the port's files, for everyone (and for new pilots).** Two files in `ports/freespaceopen/` on the SD card:

* `handheld/data/tables/controlconfigdefaults.tbl`: everything the game reads from the gamepad itself (sticks, fire,
  targeting, ...). Each `$Bind:` names a command and the button or axis for it. Pilots on the default preset pick up a
  change at the next start.
* `fso.gptk`: what [gptokeyb2](https://github.com/PortsMaster/gptokeyb2) turns into keyboard and mouse input: the menu
  cursor, text entry (START) and the L2 layer. Each line is `button = key`; the keys are FSO's keyboard bindings (they are
  listed in Options > Controls).

The numbers in the `.tbl` are SDL's standard gamepad numbers, the same on every device that SDL recognises as a gamepad:

| Button | Number | | Button | Number |
|---|---|---|---|---|
| A | 0 | | L3 / R3 | 7 / 8 |
| B | 1 | | L1 / R1 | 9 / 10 |
| X | 2 | | L2 / R2 | 26 / 27 |
| Y | 3 | | D-pad up / down / left / right | 129 / 128 / 130 / 131 (`$Flags: HAT`) |
| SELECT / START | 4 / 6 | | sticks | `X_AXIS` / `Y_AXIS` left, `Z_AXIS` / `RX_AXIS` right |

On the RG40XX H these names match the labels printed on the buttons; on another device, if a button does something else than
expected, its firmware maps the names to the buttons differently.

To check your device: start the game once and look at the newest log in `ports/freespaceopen/logs/`; under "Printing
joystick info" it should say `Is gamepad: YES`. If it says `NO`, the numbers above do not apply (the buttons then have the
device's raw numbering); rebind in Options > Controls instead, and please open an issue with the log so the port can
support the device.

If you change the controls for a device, please share the files (open an issue or a pull request), so others with the same
handheld can use them.

## Notes

* "Mouse Input Mode" in the options must stay on **Joy-0** (the launcher sets it on the first run).
* A and B also send mouse clicks for the menus, which FSO counts as joystick buttons 0 and 1 in Joy-0 mode; that is why they
  carry actions that do no harm if they happen twice.
* The views (look up / back / left / right) are not on the gamepad: the D-pad is used for targeting. They are on the keys
  Alt-Keypad 8 / 2 / 4 / 6 and can be bound to a button in Options > Controls.
* All bindings can be changed in Options > Controls. Pilots use the "default" preset, which comes from this port's table, so a
  change to the port's table applies to existing pilots unless their controls were customised.

Where this comes from: the flight bindings are in `port/freespaceopen/handheld/data/tables/controlconfigdefaults.tbl`; the
menu cursor, the text entry and the L2 layer are in `port/freespaceopen/fso.gptk`.
