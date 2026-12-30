# LuaAMP (Lua Advanced Music Player)

**LuaAMP** is a local music player for **ComputerCraft / CC:Tweaked** in Minecraft, designed for **Create Electro Energetics (CEE) / CC:CE** speakers. It runs simultaneously on the computer terminal and on attached monitors (from `1×1` to `3×4` blocks), with full keyboard, mouse, and touchscreen support.

## Features

- **Local playback** — plays `.wav` and `.ogg` files directly from disk with no external server required.
- **Queue & playlists** — create, edit, reorder, and delete custom playlists, plus shuffle and repeat (`off` / `all` / `one`).
- **Search** — real-time filtering by title, artist, album, and filename across both the queue and the playlist editor.
- **Seek & volume** — click/tap the progress bar or use keyboard shortcuts. Long WAV files are streamed in chunks up to `8 MiB` without splitting the original file on disk.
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
- Storage for music and playlists (two memory modules mounted as `mem` and `mem2` by default, or any writable paths set in `lib/config.lua`).
- **Python *(optional)*** — not required to run LuaAMP. Needed only if you want to generate `.vis` (`NumPy`, optional `SoundFile`) or `.cov` (`Pillow`) files using the PC-side tools in `utilities/`.

## Installation

1. Download the latest `LuaAMP` release archive and unpack it onto your CC computer.
2. Create the music and playlist folders (defaults: `mem/music` and `mem2/playlists`). LuaAMP also creates missing directories automatically on launch.
3. Put your `.wav` or `.ogg` tracks into `mem/music`.
   *(Tip: convert audio files with any DAW or audio editor you prefer, and tag them with a metadata tool such as Mp3Tag.)*
4. *(Optional)* Generate covers (`.cov`) and precomputed visualizer data (`.vis`) next to your tracks:
   ```bash
   python makecov.py "<path/to/music>"
   python makevis.py "<path/to/music>"

***Contains AI generated code.***