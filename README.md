# Warcraft Legacy Music (WoW Addon)

A World of Warcraft addon (compatible with **Classic / Forever** and **Retail 12.x**) that brings the iconic soundtracks of **Warcraft I: Orcs & Humans**, **Warcraft II: Tides of Darkness & Beyond the Dark Portal**, and **Warcraft III: Reign of Chaos, The Frozen Throne & Forsaken Kingdom** into WoW combat and matching zones.

> **Note:** No copyrighted Blizzard audio files are included in this repository. You must provide `.ogg` / `.mp3` tracks extracted from your own legally owned copies of Warcraft I, II, and III.

---

## Features
- **Combat Music Engine**: Automatically plays RTS battle tracks when entering combat (`PLAYER_REGEN_DISABLED`) and cleanly returns to WoW's zone music when combat ends.
- **Auto-Advancing Long Fights**: Uses `TrackDurations.lua` so long raid bosses and dungeon pulls advance to the next track instead of looping one song endlessly.
- **WC3 Race-Matched Zone Mix-In**: Optionally mixes Warcraft III tracks (Human, Night Elf, Orc, Undead & Forsaken Kingdom) into matching WoW zones with a configurable chance (`0%–100%`), playing once before returning to WoW's native soundtrack.
- **Victory & Defeat Fanfares**: Plays race/style-matched Victory fanfares on surviving combat and Defeat fanfares on death (with a **Short 5s jingle** toggle or full track length).
- **Flexible Filters**:
  - **Combat Game**: `WC1` | `WC2` | `WC1+2` | `WC3` | `All`
  - **Music Style**: `Classic` | `Remastered` | `Both`
  - **Race / Faction**: `Auto` (matches Alliance/Horde) | `Human` | `Orc` | `Both`
  - **Boss / Elite Only** mode & **Combat Start Delay (`0s–5s`)**
- **Safe Volume Control**: Adjusts combat/stinger volume (`0%–100%`) independently and restores your normal `Sound_MusicVolume` on combat end, logout, or reload.
- **Cross-Client 2-Column GUI + Minimap Button + Retail Addon Compartment**: Click the minimap drum icon or run `/wlm` (or `/wccombat`).

---

## Installation

1. Copy the `WarcraftLegacyMusic` folder into your WoW `Interface/AddOns/` directory:
   - **Retail**: `World of Warcraft/_retail_/Interface/AddOns/WarcraftLegacyMusic`
   - **Classic / Forever**: `World of Warcraft/_forever_/Interface/AddOns/WarcraftLegacyMusic` (or `_classic_era_`)
2. Place your extracted `.ogg` / `.mp3` music files into `WarcraftLegacyMusic/Music/` using the folder layout below.
3. Restart WoW (required whenever new audio files are added) and enable **Warcraft Legacy Music** in the AddOns list.

---

## Music Folder Structure

All music files live under `WarcraftLegacyMusic/Music/`:

```text
Music/
├── wc1_classic/
│   ├── human_1.ogg ... human_5.ogg      # WC1 MIDI battle tracks rendered to OGG
│   └── orc_1.ogg   ... orc_5.ogg
├── wc1_remastered/
│   ├── human_1.ogg ... human_3.ogg      # From Warcraft I Remastered
│   ├── orc_1.ogg   ... orc_3.ogg
│   ├── human_victory.ogg, human_defeat.ogg
│   └── orc_victory.ogg,   orc_defeat.ogg
├── wc2_classic/
│   ├── human_1.ogg ... human_6.ogg      # WC2 Tides of Darkness (1-5) + Dark Portal (6)
│   ├── orc_1.ogg   ... orc_6.ogg
│   ├── human_victory.ogg, human_defeat.ogg
│   └── orc_victory.ogg,   orc_defeat.ogg
├── wc2_remastered/
│   ├── human_1.ogg ... human_6.ogg      # From Warcraft II Remastered
│   ├── orc_1.ogg   ... orc_6.ogg
│   ├── human_victory.ogg, human_defeat.ogg
│   └── orc_victory.ogg,   orc_defeat.ogg
├── wc3/
│   ├── human_1.mp3    ... human_4.mp3   # WC3 Classic (1-3) + Frozen Throne (4)
│   ├── nightelf_1.mp3 ... nightelf_4.mp3
│   ├── orc_1.mp3      ... orc_4.mp3
│   ├── undead_1.mp3   ... undead_4.mp3
│   ├── human_victory.mp3,    human_defeat.mp3
│   ├── nightelf_victory.mp3, nightelf_defeat.mp3
│   ├── orc_victory.mp3,      orc_defeat.mp3
│   └── undead_victory.mp3,   undead_defeat.mp3
└── wc3_remastered/
    ├── human_1.ogg    ... human_4.ogg   # From Warcraft III: Reforged (_hd.w3mod)
    ├── nightelf_1.ogg ... nightelf_4.ogg
    ├── orc_1.ogg      ... orc_4.ogg
    ├── undead_1.ogg   ... undead_4.ogg
    ├── forsaken_1.ogg ... forsaken_3.ogg # From Forsaken Kingdom DLC
    └── naxx_1.ogg     ... naxx_3.ogg
```

### Tips for Extracting Your Own Files
- **Warcraft I Classic (`.mid` → `.ogg`)**: WoW only plays `.ogg` and `.mp3`, not `.mid`. Convert MIDI tracks with `fluidsynth` + `ffmpeg` using a General MIDI soundfont (e.g. `TimGM6mb.sf2`).
- **Warcraft I & II Remastered / Warcraft III Reforged**: Extract `.ogg` / `.mp3` music from your local game install's CASC storage (`Data/`) using [CascLib](https://github.com/ladislav-zezula/CascLib) or CascView.
- Missing subfolders or individual tracks are safe to omit — the addon only plays files present in your selected Game/Style/Race pool.

---

## Slash Commands
- `/wlm` or `/wccombat` — Open / close the Settings GUI
- `/wlm on` / `/wlm off` — Enable or disable combat music
- `/wlm test` / `/wlm skip` — Play or skip to the next track
- `/wlm stop` — Stop current addon music and restore WoW music
- `/wlm minimap` — Show or hide the minimap button
