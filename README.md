# Tylesser - Spellweave

A World of Warcraft addon for **WoW Forever**: your cast bar takes the **look of what you cast**. Fire, frost,
arcane, shadow, holy, nature and physical spells each get their own fill, moving texture and edge, and everyday
casts get a picture of the task: your hearthstone, a mount, fishing, crafting, mining, herbs, skinning, opening a
lock, a bandage. It is also a module of [Tylesser - Codex](https://tylesser.com/codex/) (Codex's Cast bars).

## Features

- **Looks per spell school**: a flame riding a fire bar, a frost shard turning on ice facets, runes sliding through
  arcane, smoke in shadow, a star of light on holy, a leaf on nature, brushed steel for physical spells.
- **What you are doing**: a road to a little house for your hearthstone, hoofprints for a mount, water and a
  bobbing float for fishing, anvil sparks for crafting, cracked stone for mining, leaves for herbs, a key for opening
  locks, a stitched bandage with its heal ticks.
- **Ornate looks**: a coloured frame, end caps and particles that leave the bar: Inferno, Glacier, Void Maw,
  Radiance, Stormcaller, Magma, Tidecaller, Starfall, Felblaze, Orrery, Wildgrowth and Blossom. Warlock fire burns
  green, shaman lightning crackles, shaman heals are water, druid moon spells are starlit.
- **Realistic looks**: a moving fill baked from a simulation, a frame of its own and effects that leave the bar:
  Wildfire (flames, embers, smoke), Fel Pyre, Frostbite (ice crystals grow on the frame and shatter), Arcane Torrent,
  Umbral, Dawnlight, Overgrowth (a vine with leaves and flowers), Thunderhead (lightning), Lava Flow, Breaking Wave,
  Plague, Comet, Homecoming, Forge, Sands of Time and Spirit Wisps. "Match the spell, realistic" picks them per spell.
- **One look for everything** if you prefer: pick any of the 45.
- **Cast states**: a mark per tick on channels (Drain Life, Arcane Missiles, bandages...), a latency zone at the end
  of a cast, the time lost to pushback marked in red stripes, a red shake when you are interrupted, a flash when a
  cast finishes, and a count when you craft a queue ("3 / 20").
- **Enemy casts** on nameplates, the target and focus: a gold glow while you can interrupt them, grey stripes and a
  shield when you can't.
- Spells are known **by their ID**, every rank and every client language. A spell no list knows takes your theme's
  colour.

## Usage

`/spellweave` (or `/sweave`) opens the options with a sample bar that keeps casting in the chosen look.
Show all looks (or `/spellweave looks`) opens a window with every look casting side by side.
`/spellweave status` says what it is doing. The cast bar keeps the game's place and size: move it in Edit Mode
(Cast Bar).

## Look

Spellweave's options page uses the shared Tylesser look; the **Theme** button in the settings window's title bar
changes it for every Tylesser addon. The "theme" cast look follows its colour.

## Feedback

Found a bug or have an idea? Type `/spellweave feedback` in game to get the link, or go straight to
[tylesser.com/feedback](https://tylesser.com/feedback/#spellweave).

No GitHub account? Join the [Tylesser Discord](https://discord.gg/n2rEB6mRxF) and post in #bug-reports or #ideas with the addon's tag; each post is copied to GitHub and the bot answers with the link.

Like the addons? You can support them on [GitHub Sponsors](https://github.com/sponsors/Tylesser) or [Buy Me a Coffee](https://buymeacoffee.com/tylesser). They stay free either way: supporting doesn't unlock anything in the game.

## Installation

Install from CurseForge or Wago, or download the latest zip from [Releases](https://github.com/Tylesser/Spellweave/releases) and extract it to `Interface/AddOns`. The folder must be named `Spellweave`.

## Releasing (maintainers)

Releases are built by [BigWigsMods/packager](https://github.com/BigWigsMods/packager). Push a version tag to publish to GitHub Releases, CurseForge and Wago Addons:

```
git tag v1.0.0
git push origin v1.0.0
```

## License

[MIT](LICENSE)
