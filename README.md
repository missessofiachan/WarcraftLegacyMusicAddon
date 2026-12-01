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

### How to Extract Music from Each Game

You only need the games you own — missing folders or tracks are safely skipped.

#### 1. Warcraft I: Orcs & Humans (Classic → `Music/wc1_classic/`)
Classic Warcraft I stores music as MIDI (`.mid`) inside `DATA.WAR`, which WoW cannot play directly.
1. Extract the MIDI tracks (`01.mid`–`05.mid` for Human, `09.mid`–`13.mid` for Orc) using **War1gus** (`wartool`) or a `.WAR` extractor.
2. Render the `.mid` files to `.ogg` using **FluidSynth** + **FFmpeg** and a General MIDI SoundFont (e.g., `TimGM6mb.sf2`):
   ```bash
   # Human Battle 1-5 (01.mid - 05.mid)
   for i in 1 2 3 4 5; do
     n=$(printf "%02d" "$i")
     fluidsynth -ni -F "/tmp/h${i}.wav" -r 44100 TimGM6mb.sf2 "${n}.mid"
     ffmpeg -y -i "/tmp/h${i}.wav" -c:a libvorbis -q:a 5 "Music/wc1_classic/human_${i}.ogg"
   done

   # Orc Battle 1-5 (09.mid - 13.mid)
   for i in 1 2 3 4 5; do
     n=$(printf "%02d" $((i + 8)))
     fluidsynth -ni -F "/tmp/o${i}.wav" -r 44100 TimGM6mb.sf2 "${n}.mid"
     ffmpeg -y -i "/tmp/o${i}.wav" -c:a libvorbis -q:a 5 "Music/wc1_classic/orc_${i}.ogg"
   done
   ```

#### 2. Warcraft I: Remastered (`Music/wc1_remastered/`)
1. Open your `Warcraft I Remastered` install folder with **[CascView](http://www.zezula.net/en/casc/main.html)** (Windows) or **[CascLib](https://github.com/ladislav-zezula/CascLib)** (Linux/macOS).
2. Extract the remastered `.ogg` tracks and rename them:
   - `human1_r.ogg`–`human3_r.ogg` → `human_1.ogg`–`human_3.ogg`
   - `orc1_r.ogg`–`orc3_r.ogg` → `orc_1.ogg`–`orc_3.ogg`
   - `humanv_r.ogg`, `humandth_r.ogg` → `human_victory.ogg`, `human_defeat.ogg`
   - `orcv_r.ogg`, `orcdeath_r.ogg` → `orc_victory.ogg`, `orc_defeat.ogg`

#### 3. Warcraft II: Tides of Darkness & Beyond the Dark Portal (Classic → `Music/wc2_classic/`)
1. Extract the CD/GOG audio tracks using **Wargus** (`wartool`) or rip the GOG `Warcraft II BNE` audio tracks to `.ogg`.
2. Copy and rename them into `Music/wc2_classic/`:
   - `Human Battle 1.ogg`–`Human Battle 6.ogg` → `human_1.ogg`–`human_6.ogg` *(Track 6 is Beyond the Dark Portal)*
   - `Orc Battle 1.ogg`–`Orc Battle 6.ogg` → `orc_1.ogg`–`orc_6.ogg` *(Track 6 is Beyond the Dark Portal)*
   - `Human Victory.ogg`, `Human Defeat.ogg` → `human_victory.ogg`, `human_defeat.ogg`
   - `Orc Victory.ogg`, `Orc Defeat.ogg` → `orc_victory.ogg`, `orc_defeat.ogg`

#### 4. Warcraft II: Remastered (`Music/wc2_remastered/`)
1. Open your `Warcraft II Remastered` install folder with **CascView** or **CascLib**.
2. Extract the remastered `.ogg` tracks (`Human Battle 1–6`, `Orc Battle 1–6`, `Human/Orc Victory & Defeat`) and rename them to `human_1.ogg`–`human_6.ogg`, `orc_1.ogg`–`orc_6.ogg`, `human_victory.ogg`, `human_defeat.ogg`, `orc_victory.ogg`, `orc_defeat.ogg`.

#### 5. Warcraft III: Reign of Chaos & The Frozen Throne (Classic → `Music/wc3/`)
1. Open your `Warcraft III` Reforged install with **CascView** / **CascLib** (recommended, clean `.mp3`s) or open `War3.mpq` / `War3x.mpq` with **MPQ Editor** (avoid Python's `mpyq`, which pads sector tails).
2. Extract from `war3.w3mod:sound\music\mp3music\` and rename into `Music/wc3/`:
   - `human1.mp3`–`human3.mp3`, `humanx1.mp3` → `human_1.mp3`–`human_4.mp3`
   - `nightelf1.mp3`–`nightelf3.mp3`, `nightelfx1.mp3` → `nightelf_1.mp3`–`nightelf_4.mp3`
   - `orc1.mp3`–`orc3.mp3`, `orcx1.mp3` → `orc_1.mp3`–`orc_4.mp3`
   - `undead1.mp3`–`undead3.mp3`, `undeadx1.mp3` → `undead_1.mp3`–`undead_4.mp3`
   - `<race>victory.mp3`, `<race>defeat.mp3` → `<race>_victory.mp3`, `<race>_defeat.mp3`

#### 6. Warcraft III: Reforged HD & Forsaken Kingdom DLC (`Music/wc3_remastered/`)
1. Open your `Warcraft III` Reforged install with **CascView** or **CascLib**.
2. Extract the HD `.ogg` tracks from `war3.w3mod:_hd.w3mod:sound\music\mp3music\`:
   - `human1.ogg`–`human3.ogg`, `humanx1.ogg` → `human_1.ogg`–`human_4.ogg`
   - `nightelf1.ogg`–`nightelf3.ogg`, `nightelfx1.ogg` → `nightelf_1.ogg`–`nightelf_4.ogg`
   - `orc1.ogg`–`orc3.ogg`, `orcx1.ogg` → `orc_1.ogg`–`orc_4.ogg`
   - `undead1.ogg`–`undead3.ogg`, `undeadx1.ogg` → `undead_1.ogg`–`undead_4.ogg`
3. Extract the **Forsaken Kingdom DLC** `.ogg` tracks from `war3.w3mod:sound\music\mp3music\`:
   - `forsaken1.ogg`–`forsaken3.ogg` → `forsaken_1.ogg`–`forsaken_3.ogg`
   - `naxxramaswalking1.ogg`–`naxxramaswalking3.ogg` → `naxx_1.ogg`–`naxx_3.ogg`

---

## Slash Commands
- `/wlm` or `/wccombat` — Open / close the Settings GUI
- `/wlm on` / `/wlm off` — Enable or disable combat music
- `/wlm test` / `/wlm skip` — Play or skip to the next track
- `/wlm stop` — Stop current addon music and restore WoW music
- `/wlm minimap` — Show or hide the minimap button
