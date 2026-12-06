# Contributing to Muster

Muster is meant to grow through profiles written by players. Most contributions are a single data file: you should not need to touch `Core.lua`.

There are three kinds of profile, kept apart on purpose:

| Kind | Folder | Answers | Example |
|---|---|---|---|
| Class | `Classes/` | What goes on each of the 12 buttons, normally and with Shift / Alt / stealth or forms | `Classes/Rogue.lua` |
| Device | `Devices/` | Which keys or gamepad buttons press those 12 buttons | `Devices/Naga.lua`, `Devices/SteamDeck.lua` |
| Layout | `Layouts/` | Where the Bartender4 bars sit on screen | `Layouts/Default.lua` (`home`, `deck`) |

A class profile works with every device, and a device works with every class. If you add a mage, you do not touch the gamepad; if you add a new mouse, you do not touch any class.

## Add a class

1. Copy `Classes/_Template.lua` to `Classes/<Class>.lua` and follow the comments in it.
2. Add the file to `Muster.toc` under `# Classes`.
3. In game: `/reload`, then `/muster`. Check the bars, train a new rank and run `/muster` again to see it update.
4. Low-level characters will not know everything yet: Muster lists what is missing instead of failing. That is expected.

Rules for class profiles:

- Use spell IDs, never spell names. List every rank, lowest first.
- Macro text uses `H.N("key")` for spell names, so it works in every client language.
- Macro names: 16 characters at most, prefixed (the rogue uses `N-`).
- Shared helpers live in `Classes/Common.lua`: `C.Macros(prefix)` gives bandage, potion, drink and food macros; `C.Help(key)` casts on mouseover, friendly target or yourself; `C.Attack(key)` starts auto attack too.
- `basic = true` marks a profile nobody has tested in game: the panel says so and invites players to capture their bars.
- Keep the 3x4 grid idea: the most used abilities on 1-6, situational ones on 7-12.
- Comment each spell key with its English name.

### Styles of play

A class can be played in more than one way (ranged or melee hunter, a PvP rogue...). Instead of a second file, give the profile `variants`:

```lua
defaultVariant = "distancia",
variants = {
  distancia = { name = "Ranged" },                      -- the class's bars as they are
  cuerpo    = { name = "Melee", bars = { main = { [1] = "m:H-Raptor", [2] = "mangosta" } } },
},
```

A style's `bars` only list the buttons that change; everything else comes from the class's `bars` (use `"-"` to leave a button empty). Spells and macros stay in the class, so every style can use them. Players switch with `/muster estilo <name>` or the Style button in the panel; their own editor changes are kept per style. See `Classes/Hunter.lua`.

## Add a device

Copy `Devices/Naga.lua` (keyboard keys) or `Devices/SteamDeck.lua` (WoW gamepad mode). A device lists:

- `buttons`: `{ key, button number }`. Muster also binds `SHIFT-key` and `ALT-key` to the side bars.
- `actions` (optional): `{ key, binding name, fallback... }` for things that are not action buttons (jump, interact, map).
- `cvars` (optional): console variables the device needs, such as `GamePadEnable`.

Add it to `Muster.toc` under `# Devices`. Players bind it with `/muster keys <name>`.

## Add a layout

Layouts live in `Layouts/`. A layout can start from another with `base = "home"` and change only some bars. Set `clamp = true` to pull anything off screen back inside. Use `/muster check` to see what falls off screen at a given resolution.

## Draw a device on screen

`Shapes.lua` lays a bar's 12 buttons out like the device that presses them: button number -> `{ column, row }`. A layout bar uses it with `shape = "name"`; `paging = { shift = 5, alt = 6 }` makes one bar show each layer while its modifier is held, and `hidden = true` hides a bar whose keys should still work. `deck` draws the Steam Deck; a shape for another gamepad or mouse is welcome.

## Texts

In-game texts are in `Locales.lua`. Add a language by copying the `enUS` table and translating the values. Missing texts fall back to English.

## Testing checklist

- `/reload` shows no Lua errors (install BugSack/BugGrabber to see them).
- `/muster`, `/muster ui`, `/muster check` and `/muster list` run without errors.
- Your class or device appears in `/muster list`.
- Nothing happens in combat: commands wait until you leave combat.

## Pull requests

1. Fork the repository and create a branch (`class-warrior`, `device-g600`...).
2. One profile per pull request when possible.
3. Describe the client (WoW Forever, Classic Era...), language and level you tested with, and add a screenshot of the bars if you can.

By contributing you agree that your work is released under the MIT license of this repository.

## Releases

Releases are automatic. Pushing a tag that starts with `v` (for example `git tag v3.14 && git push origin v3.14`) runs `.github/workflows/release.yml`: the BigWigs packager builds `Muster-v3.14.zip` (only the addon files, see `.pkgmeta`) and uploads it to CurseForge (project 1856837) and to GitHub Releases.

Before tagging: bump `## Version` in `Muster.toc`, and make sure `main` loads in game. Commits without a tag are never published.
