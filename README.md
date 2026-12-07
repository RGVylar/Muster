# Muster

[![CurseForge](https://img.shields.io/badge/CurseForge-MusterForever-F16436?logo=curseforge&logoColor=white)](https://www.curseforge.com/wow/addons/musterforever)

A WoW Forever addon that sets up your way of playing on any device with one click: it places your class abilities and macros, binds the keys of your mouse, keyboard or gamepad, and arranges the UI for the screen you are on.

**Download it from CurseForge: [MusterForever](https://www.curseforge.com/wow/addons/musterforever)** (install it with the CurseForge app and it updates itself).

Profiles are plain data files, so anyone can add a class, a device or a screen layout. See [CONTRIBUTING.md](CONTRIBUTING.md).

It used to be called NagaPicaro.

## What is included

| Kind | Profiles |
|---|---|
| Classes | All nine: Rogue, Warrior, Hunter, Mage, Warlock, Priest, Paladin, Shaman, Druid |
| Devices | `naga` (Razer Naga, 12 side buttons), `deck` (Steam Deck), `steamcontroller` (Steam Controller, 2026), `xbox` and `ps` (Xbox and PlayStation pads on a PC) |
| Layouts | `home` (16:9 monitor), `deck` (Steam Deck, 1280x800) |

Your class is not there yet? Copy `Classes/_Template.lua` and open a pull request.

## Install or update

**The easy way: [CurseForge](https://www.curseforge.com/wow/addons/musterforever).** Install MusterForever with the CurseForge app (it keeps it up to date), or download the zip from the Files tab and unzip it into `_forever_/Interface/AddOns`. Every release on GitHub is uploaded there automatically.

**From the source** (to try changes before a release): this repository is the addon folder as is, so clone it into `Interface/AddOns/Muster`.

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
- `/muster ui [layout]`: positions the Bartender4 bars. Without a name it uses `home`; `/muster ui deck` fits the Steam Deck screen and draws the Deck on screen: d-pad on the left, X Y B RB on the right, back buttons underneath. Holding LT or RT switches it to that layer's abilities, the way the Naga grid stands for the Naga at home.
- `/muster check`: lists which bars or frames fall off screen, and by how much.
- `/muster mando` (or `/muster gamepad`): binds the gamepad. LT = Shift and RT = Alt (CVars `GamePadEmulateShift`/`GamePadEmulateAlt`). A jump, LB next enemy, L3 interact, R3 autorun, Start game menu, Select map, RT+Select bags. The Deck's back buttons send 9, 0, - and = through Steam Input.
- `/muster mando xbox|ps|steamcontroller|deck`: picks your gamepad and binds it (also in the panel: "Which gamepad"). Muster remembers it; on the Deck's own screen it always uses `deck`. Xbox and PlayStation pads have no back buttons, so LB / L1 held turns X Y B RB into buttons 9-12 (LB emulates Ctrl); next enemy moves to R3 and autorun to LB + up. The Steam Controller has the Deck's four grip buttons: set them in Steam Input to send 9, 0, - and =.
- `/muster mando off`: turns gamepad mode off again (WoW keeps it in your account, so it follows you from the Deck to your PC).
- `/muster keys <device>`: binds any registered device.
- `/muster list`: classes, devices and layouts available.
- `/muster help`: this list in game.
- `/muster estilo [name]` (or `style`): list your class's styles of play, or switch to one and place it. The hunter has two: ranged (`distancia`) and melee (`cuerpo`).
- `/muster deshacer` (or `undo`): puts bars, keys, gamepad settings and bar positions back as they were before the last change.
- `/muster auto [on|off]`: detects the device on its own. A Steam Deck screen (1280x800) turns the gamepad on and uses the `deck` bars; any other screen turns it off and uses `home`.
- `/muster aprender [ask|auto|off]` (or `learn`): what to do when you learn a new spell or rank: ask before placing it (default), place it on its own, or nothing. It only fills empty buttons or upgrades the same spell, never something you put there yourself.
- `/muster options` (or `opciones`, `config`): opens the Muster panel in Options > AddOns.
- `/muster minimap`: shows or hides the minimap button.
- `/muster graficos deck|tv|antes` (or `graphics`): lighter graphics for the Steam Deck (`deck` for its screen, `tv` adds a 77 % render scale for a 1080p screen); `antes` puts back the settings from before. Graphics live in each computer's Config.wtf, so this never changes another PC.

## Interface

Everything above is also available without typing, which helps on the Steam Deck:

- **Minimap button**: left click opens the Muster options; right click opens a quick menu with every action; drag it to move it around the minimap.
- **Options > AddOns > Muster**: the same actions as buttons, what Muster detects (class profile, Bartender4, gamepad mode) and a box to hide the minimap button.

- **Options > AddOns > Muster > Buttons**: your Naga or Steam Deck drawn, with what each button does right now. Pick the layer at the top (normal, stealth or stance, Shift/LT, Alt/RT); fixed actions such as jump, interact or map are shown too. It is also the editor: drag a spell, macro or item onto a button to change it for your class (it stays when you run `/muster`), right click to put back the profile's choice. Changed buttons are marked with `*`.
- **Options > AddOns > Muster > Share**: your button changes as one line of text, to copy and paste between players.

Every button just runs the matching `/muster` command, so the commands keep working exactly as before.

## Make a profile for your class

Install Muster and type `/muster capture` (or Options > Muster > Share > Capture my current bars). It reads the abilities, macros and keys on your bars and writes them as text; it changes nothing. Send that text to the Muster maintainer and it becomes a profile for your class.

Muster does nothing on its own (device detection, placing new spells) until you have used one of its commands once, so installing it just to capture is safe.

## Also automatic

- Button hotkeys stay short: with gamepad mode on they show the gamepad key (`X`, `LT+X`, `RT+D^`, and `L4`-`R5` for the Deck back buttons); with it off, the keyboard or Naga key.
- Commands that change bars or keys wait until combat ends instead of failing.
- Bandage and potion macros refresh when your bags change.
- Before every change Muster keeps a copy, so `/muster deshacer` can bring it back.

## Classes

Rogue (tested, with three styles: leveling, Subtlety, PvP), Warrior and Hunter (not tested in game yet: Classic spell IDs, Forever may differ). The warrior has one page per stance.

Mage, Warlock, Priest, Paladin, Shaman and Druid have a **basic profile**: one levelling setup, not tested in game. The druid has pages for Cat and Bear Form. Heals go to your mouseover, else your friendly target, else yourself. If you play one of these, set your bars the way you like and press "Capture my current bars" in the panel: share that text (an issue on GitHub is fine) and it becomes the real profile.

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
