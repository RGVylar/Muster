# Muster

A WoW Forever addon that sets up your way of playing on any device with one command: it places your class abilities and macros, binds the keys of your mouse, keyboard or gamepad, and arranges the UI for the screen you are on.

Profiles are plain data files, so anyone can add a class, a device or a screen layout. See [CONTRIBUTING.md](CONTRIBUTING.md).

It used to be called NagaPicaro.

## What is included

| Kind | Profiles |
|---|---|
| Classes | Rogue |
| Devices | `naga` (Razer Naga, 12 side buttons), `deck` (Steam Deck / gamepad in WoW's gamepad mode) |
| Layouts | `home` (16:9 monitor), `deck` (Steam Deck, 1280x800) |

Your class is not there yet? Copy `Classes/_Template.lua` and open a pull request.

## Install or update

This repository is the addon folder as is: clone it into `Interface/AddOns/Muster`.

PC (Windows):

```
cd "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns"
git clone https://github.com/RGVylar/Muster.git
```

Steam Deck: the same, inside the `_forever_/Interface/AddOns` folder in the Proton prefix.

To update: `git pull` in the addon folder and `/reload` in game.

If you still have the old `NagaPicaro` folder, delete it: the two addons clash if both are loaded.

Muster places bars through [Bartender4](https://www.curseforge.com/wow/addons/bartender4); abilities and key bindings work without it.

## Commands

`/muster`, `/mu` or `/naga` (the old name still works):

- `/muster`: places your class abilities and macros (bar 1 normal and in stealth or form, Shift layer, Alt layer) and binds the Naga keys.
- `/muster ui [layout]`: positions the Bartender4 bars. Without a name it uses `home`; `/muster ui deck` fits the Steam Deck screen.
- `/muster check`: lists which bars or frames fall off screen, and by how much.
- `/muster mando` (or `/muster gamepad`): binds the gamepad. LT = Shift and RT = Alt (CVars `GamePadEmulateShift`/`GamePadEmulateAlt`). A jump, LB next enemy, L3 interact, R3 autorun, Start game menu, Select map, RT+Select bags. The Deck's back buttons send 9, 0, - and = through Steam Input.
- `/muster mando off`: turns gamepad mode off again (WoW keeps it in your account, so it follows you from the Deck to your PC).
- `/muster keys <device>`: binds any registered device.
- `/muster list`: classes, devices and layouts available.
- `/muster help`: this list in game.
- `/muster options` (or `opciones`, `config`): opens the Muster panel in Options > AddOns.
- `/muster minimap`: shows or hides the minimap button.

## Interface

Everything above is also available without typing, which helps on the Steam Deck:

- **Minimap button**: left click opens the Muster options; right click opens a quick menu with every action; drag it to move it around the minimap.
- **Options > AddOns > Muster**: the same actions as buttons, what Muster detects (class profile, Bartender4, gamepad mode) and a box to hide the minimap button.

Every button just runs the matching `/muster` command, so the commands keep working exactly as before.

## How the 12 buttons work

The 12 buttons form a 3x4 grid (the Naga side panel, or the gamepad buttons):

```
 1  2  3
 4  5  6
 7  8  9
10 11 12
```

Shift + button = left bar; Alt + button = right bar. Bar 1 changes by itself in stealth or forms.

## Project rule

Every change, on the PC or on the Deck, is pushed here and pulled on the other. That way there are never two different versions.

## License

MIT, see [LICENSE](LICENSE).
