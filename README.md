# Muster

A WoW Forever addon (esES client) that sets up your way of playing on any device with one command: it places abilities and macros, binds the mouse or gamepad buttons, and arranges the UI for the screen.

It used to be called NagaPicaro. Right now it ships the rogue profile for a 12-button Razer Naga V2 Pro; the plan is to add more classes and devices as profiles.

This repository is the addon folder as is: clone it into `Interface/AddOns/Muster`.

## Install or update

PC (Windows):

```
cd "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns"
git clone https://github.com/RGVylar/Muster.git
```

Steam Deck: the same, inside the `_forever_/Interface/AddOns` folder in the Proton prefix.

To update: `git pull` in the addon folder and `/reload` in game.

If you still have the old `NagaPicaro` folder, delete it: the two addons clash if both are loaded.

## Commands

`/muster`, `/mu` or `/naga` (the old name still works):

- `/muster`: places abilities and macros (bar 1 normal and in stealth, bar 5 = Shift, bar 6 = Alt) and binds keys 1-9, 0, - and = (also ' and ¡ on a Spanish keyboard).
- `/muster ui`: positions the Bartender4 bars as on the home PC.
- `/muster ui deck`: the same bars, then moves anything that falls off screen back inside (Steam Deck, 1280x800); the experience bar is centred at the bottom. Back home, `/muster ui` restores the usual layout.
- `/muster check`: reports which bars or frames fall off screen, and by how much.
- `/muster mando`: binds the gamepad buttons (WoW's native gamepad mode) to the same bars. LT = Shift and RT = Alt (CVars `GamePadEmulateShift`/`GamePadEmulateAlt`). A jump, LB next enemy, L3 interact, R3 autorun, Start game menu, Select map, RT+Select bags. The Deck's back buttons send 9, 0, - and = through Steam Input.

## Naga keys

Central 3x4 block = buttons 1 to 12 (keys 1..=). Shift + button = left bar; Alt + button = right bar (bandage, potion, hearthstone).

## Rule

Every change, on the PC or on the Deck, is pushed here and pulled on the other. That way there are never two different versions.
