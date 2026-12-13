# Tylesser - Spellweave

Cast bars in the look of what you cast, for WoW Forever (started 2026-12-13, the user's request to make Codex's
Cast bars module an addon of its own; the name was Claude's pick, the user's "go with your picks"). **WoW Forever
only** (Interface 16001), like Codex. Workspace conventions in `E:/Games/Wow/CLAUDE.md`.

- **Styles.lua, FX.lua, CastBars.lua, Gallery.lua are Codex's `Modules/Bars` files byte for byte, CastLocales.lua is Codex's
  `Locales/CastLocales.lua`** (`sw_test.lua` checks). Change one and copy it to the other. They read their host from
  `ns.castbars` (CB): `MEDIA`, `HostDB(defaults)`, `Accent()`, `Font(fontString, size)`, optional `Changed()` and
  `OnEnabled()`; the gallery (`CB.Gallery()`, every look casting) also `GALLERY_NAME`, `NewWindow(name, title)`, `Text(parent, size, kind)`. Here `Host.lua` (SpellweaveDB.settings; start at PLAYER_LOGIN); in Codex `Modules/Bars/CastHost.lua`.
  Design notes (looks, spell matching, the drawing, enemy marks) are in the files' headers and in Codex's CLAUDE.md
  (Cast bars).
- Realistic looks (2026-12-13): Real.lua, RealCast.lua are Codex's `Modules/Bars` files byte for byte too; their textures are in `Media/Real` (written by `tools/bars-gallery/export/write_bars.py`). See Codex's CLAUDE.md (Realistic looks).
- **One copy runs.** Codex's module has `standalone = "Spellweave"`: while this addon is loaded Codex leaves the job to
  it. If the player forces Codex's copy on, `TylesserCodex.CastBarsModuleOn()` is true at PLAYER_LOGIN and Spellweave
  stays idle. While Spellweave runs it lends `TylesserCodex.CastEnemy` (only if Codex hasn't set it) so Codex's own
  unit frames still get the enemy interrupt marks.
- Media: the cast look art (`pat_*`, `spr_*`, `cap_*`) is Codex's `Modules/Bars/Media`, made by Codex's
  `branding/source/bar-art.py`; copy the files over after a change. Plus the shared Tylesser media and `Icon.tga`.
- Options.lua: the settings page (look menu with the game's MenuUtil, sample bar, effect switches), compartment,
  `/spellweave` (`/sweave`): options, `status`, `feedback`. Texts in Locales.lua (5 languages, Codex's wording).
- Icon: `branding/source/icons.js` (the Raid Ready script with a tile of its own: a fire cast bar with a flame at
  its edge on a violet tile). resvg-js was missing on 2026-12-13: the SVG came from icons.js with a stand-in renderer
  and the PNGs / Icon.tga from a headless Edge screenshot and Pillow.
- Tests: `node run.js sw_test.lua E:/Games/Wow/Addons/Spellweave` (this addon) and `codex_bars_test.lua` (the feature).
- Published 2026-12-13 (the user's "lets deploy all. you can create projects"): GitHub Tylesser/Spellweave (public), CurseForge 1871295
  (awaits moderator approval at first), Wago mKOakENx (slug tylesser-spellweave). 1.0.0 the same day.
