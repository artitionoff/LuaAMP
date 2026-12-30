# LuaAMP (Lua Advanced Music Player)

**LuaAMP** is a music player for **ComputerCraft / CC:Tweaked** in Minecraft, designed for **Create Electro Energetics (CEE) / CC:CE** speakers. It runs simultaneously on the computer terminal and on attached monitors (from `1×1` to `3×4` blocks), with full keyboard, mouse, and touchscreen support.

## Features

- **Local/mounted playback** — plays `.wav` and `.ogg` files directly from mounted storage with no external streaming service required.
- **Queue & playlists** — create, edit, reorder, and delete custom playlists, plus shuffle and repeat (`off` / `all` / `one`).
- **Search** — real-time filtering by title, artist, album, and filename across both the queue and the playlist editor.
- **Seek & volume** — click/tap the progress bar or use keyboard shortcuts. Long WAV files are streamed in chunks up to `8 MiB` without splitting the original file.
- **Extended metadata view** — cycle between `List`, `Visualizer`, `Cover`, and `Metadata` (`V` or view button). Reads Vorbis comments (OGG) and RIFF `LIST/INFO` chunks (WAV, including chunks located later in the file), with caching in `meta.cache`.
- **Audio visualizer** — live PCM analysis for WAV files out of the box, or precomputed `.vis` files for both WAV and OGG.
- **Album covers** — renders `.cov` block-art covers in the queue and full cover view.
- **Themes & custom HEX accents** — dark and light modes, adaptive accent colors extracted from covers (`ACC1`), 18 built-in presets (2 pages of 9), and up to 90 user-defined HEX colors with an on-screen touch keypad, saved in `themes.cfg`.
- **5-band equalizer (WAV PCM16)** — `60 / 250 / 1k / 4k / 12k Hz`, `-12` to `+12 dB`, presets (`Flat`, `Bass`, `Treble`, `Vocal`, `Rock`), processed in the background between events.
- **Speed & Pitch *(v1.3)*** — adjustable playback speed (`0.50x–2.00x`) and pitch (`50%–200%`) for 16-bit PCM WAV, with 8 presets (`Normal`, `Slowed`, `S.Slow`, `SpedUp`, `Nightcr`, `HalfTm`, `Deep`, `Chipmk`). Supports both:
  - **Link mode** (linked speed & pitch via WAV header sample rate, using full `~8 MiB` chunks with automatic fallback to resampling if the speaker rejects custom rates).
  - **Free mode** (independent speed & pitch via background Hann overlap-add DSP).

## Requirements

- A **CC:Tweaked / CC:CE** computer module.
- **Create Electro Energetics (CEE)** speaker connected to your setup (default pin/ID: `10`, configurable via `SPEAKER_ID` in `lib/config.lua`).
- Storage for music and playlists — by default, LuaAMP uses two **server memory modules** mounted as `mem` and `mem2` to avoid filling up the computer's own storage limits (paths can be changed in `lib/config.lua`).
- **Python *(optional)*** — not required to run LuaAMP. Needed only if you want to generate `.vis` (`NumPy`, optional `SoundFile`) or `.cov` (`Pillow`) files using the PC-side tools in `utilities/`.

## Installation

1. Download the latest `LuaAMP` release archive and unpack it onto your CC computer.
2. Prepare the **server memory modules** mounted as `mem` and `mem2`, and create `mem/music` and `mem2/playlists` (LuaAMP also creates missing directories automatically if the mounted paths are writable).
3. Put your `.wav` or `.ogg` tracks into `mem/music`.
   *(Tip: convert audio files with any DAW or audio editor you prefer, and tag them with a metadata tool such as Mp3Tag.)*
4. *(Optional)* Generate covers (`.cov`) and precomputed visualizer data (`.vis`) next to your tracks:

```bash
python makecov.py "<path/to/music>"
python makevis.py "<path/to/music>"
```

Add `--force` to regenerate existing `.cov` / `.vis` files.

5. Run the player:

```text
player.lua
```

> **Updating:** update packages only replace changed player files and never overwrite `lib/config.lua`. Your playlists, metadata cache, themes, EQ, and speed settings are stored separately in `LIST_DIR` (on `mem2` by default).

## File Structure

```text
├── player.lua              # Entry point and main event loop
├── lib/
│   ├── config.lua          # User settings
│   ├── state.lua           # Shared runtime state
│   ├── speaker.lua         # CEE speaker lookup
│   ├── util.lua            # Common helpers
│   ├── audio.lua           # WAV/OGG parsing, WAV chunking, OGG page slicing
│   ├── meta.lua            # Tag parsing (WAV LIST/INFO + OGG Vorbis) and cache
│   ├── library.lua         # Music scan and playlist storage
│   ├── queue.lua           # Play order, shuffle, repeat
│   ├── playback.lua        # Playback, timers, chunking, EQ/speed pipeline
│   ├── lists.lua           # Playlists and editor logic
│   ├── search.lua          # Queue/editor search and filtering
│   ├── actions.lua         # Keyboard, mouse, and touch actions
│   ├── theme.lua           # Dark/light modes, built-in & custom HEX accents
│   ├── cover.lua           # .cov loader and renderer (with ACC1 support)
│   ├── visual.lua          # .vis playback and live WAV analysis
│   ├── eq.lua              # 5-band PCM16 WAV equalizer
│   ├── speed.lua           # Speed & pitch control (v1.3)
│   ├── ui.lua              # All screens and responsive widgets
│   └── targets.lua         # Terminal/monitor buffers, palettes, hit testing
├── mem/                    # Server memory module 1 (keeps music off the computer)
│   └── music/
│       ├── Artist - Title.ogg / .wav
│       ├── Artist - Title.vis      # Optional
│       └── Artist - Title.cov      # Optional
└── mem2/                   # Server memory module 2 (playlists, cache, settings)
    └── playlists/
        ├── <name>.pl
        ├── meta.cache
        ├── theme.cfg
        ├── themes.cfg
        ├── eq.cfg
        └── speed.cfg               # Added in v1.3
```

## Notes & Limitations

- The speaker API enforces an **8 MiB** limit per `speakWav` / `speakOgg` call. `.ogg` files larger than 8 MiB cannot be sent whole; `.wav` files are split in memory automatically.
- **EQ**, **Speed & Pitch**, and **live visualizer analysis** work only with **16-bit PCM WAV (mono or stereo)**. OGG cannot be decoded inside CC Lua.
- In-game text is English and metadata is transliterated to characters supported by the ComputerCraft font.
- For the equalizer and independent speed/pitch mode, you can test your computer's processing speed with `utilities/eqbench.lua`.

## Documentation

- [`docs/controls.md`](docs/controls.md) — full keyboard, mouse, and touch controls.
- [`docs/config.md`](docs/config.md) — customizing `lib/config.lua`.

For questions, bug reports, or feedback, open an Issue in this repository or reach out on Discord (`@artition_off` or `@msi_gtx1050ti`).

*Contains AI-generated code.*
