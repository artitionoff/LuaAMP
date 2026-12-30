# LuaAMP Controls

This document covers the controls for LuaAMP on the computer terminal and on attached monitors (keyboard, mouse, and touchscreen).

## 1. Player screen

### Playback

| Control | Action |
|---|---|
| `Space` | Play / pause |
| `X` | Stop playback |
| `N` or `Right Arrow` | Next track |
| `P` or `Left Arrow` | Previous track |
| `Enter` | Play the track under the cursor |
| `Prev` / `Next` / `Play` / `Pause` / `Stop` buttons | Same actions via mouse/touch |

### Seeking

| Control | Action |
|---|---|
| `[` | Seek backward (default `10s`, configurable via `SEEK_STEP`) |
| `]` | Seek forward (default `10s`, configurable via `SEEK_STEP`) |
| `<<` / `>>` buttons | Seek backward / forward |
| Click/tap progress bar | Jump to that position |

Rapid seeks update the display immediately and apply the final position shortly after the last input. WAV seeking is exact to the block alignment. OGG seeking/resume is experimental and cuts at an Ogg page boundary; if rejected by the speaker, the track restarts from the beginning.

### Volume

| Control | Action |
|---|---|
| `=` or Numpad `+` | Increase volume |
| `-` or Numpad `-` | Decrease volume |
| `+` / `-` buttons | Increase / decrease volume |

Default step is `0.1` within `0.0–1.0`. On WAV, volume changes restart playback from the current position after a short debounce.

### Queue & metadata navigation

| Control | Action |
|---|---|
| `Up` / `Down` | Move queue cursor (or scroll in Metadata view) |
| `Page Up` / `Page Down` | Move by 5 entries (or scroll Metadata by 5 lines) |
| `Home` / `End` | Jump to first / last track in queue |
| Mouse wheel | Scroll queue (or scroll Metadata view) |

### Shuffle & repeat

| Control | Action |
|---|---|
| `S` / `Shuffle` | Toggle shuffle |
| `R` / `Repeat` | Cycle repeat: `Off` → `All` → `One` |

### Search

| Control | Action |
|---|---|
| `/` or Numpad `/` | Open search |
| Type text | Filter by title, artist, album, and filename |
| `Backspace` | Delete character (closes search when empty) |
| `Up` / `Down` / `Page Up` / `Page Down` | Navigate filtered results |
| `Enter` | Play highlighted result and close search |
| `Tab` | Stop typing while keeping the filter active |
| **Clear** button (or `Backspace` in player with filter) | Clear the filter |

### Display modes

Press `V` (or click the view button) to cycle:
1. **List** — queue (plus small cover when space allows).
2. **Visualizer** — `.vis` spectrum bars, or live PCM analysis for WAV.
3. **Cover** — full `.cov` cover display.
4. **Metadata** — technical file properties and embedded tags (scrollable).

### Screen shortcuts from Player

| Key | Screen |
|---|---|
| `M` or `L` | Playlists |
| `T` | Theme |
| `E` | Equalizer |
| `K` | Speed & Pitch *(v1.3)* |
| `Q` | Quit player |

---

## 2. Playlists screen

Open with `M`, `L`, or the **Lists** button. The header also provides **Spd** *(v1.3)*, **EQ**, and **Theme** buttons (shortened to `S` / `E` / `T` on very narrow screens).

| Control | Action |
|---|---|
| `Up` / `Down` | Move cursor |
| `Enter` | Play selected playlist |
| `N` / `New` | Create a new playlist |
| `E` / `Edit` | Edit selected playlist |
| `D` / `Delete` | Delete selected playlist (press twice to confirm) |
| `K` / `Spd` | Open Speed & Pitch *(v1.3)* |
| `T` / `Theme` | Open Theme |
| `Q`, `Backspace`, or `M` / `Back` | Return to player |

`Whole library` cannot be edited or deleted.

---

## 3. Playlist editor & name screen

### Name screen
Type a name (`Enter` / **Next** to continue, empty name to cancel, `Backspace` to erase). `Whole library` is reserved.

### Editor screen

| Control | Action |
|---|---|
| `Up` / `Down` | Move through library |
| `Page Up` / `Page Down` | Move by 5 entries |
| `Space` | Add / remove track (selection order becomes playlist order) |
| `/` or Numpad `/` | Search within library |
| `Enter` / `Save` | Save playlist (or toggle highlighted result while searching) |
| `Q` or `Backspace` / `Cancel` | Cancel without saving |

---

## 4. Theme screen

Open with `T` or the **Theme** button.

| Control | Action |
|---|---|
| `Left` / `Right` | Previous / next accent color (crosses pages) |
| `Page Up` / `Page Down` | Change accent page (9 swatches per page) |
| `Up` / `Down` | Toggle Dark / Light mode |
| `A` / `Adaptive` | Toggle adaptive accent from current cover |
| `H` / `+ HEX` | Open custom HEX entry screen |
| `D` or `Delete` / `Delete` | Delete selected custom color |
| `Enter`, `Q`, or `Backspace` / `Back` | Return |

- Includes **18 built-in accents** (2 pages) and up to **90 custom colors** stored in `themes.cfg`.
- When **Adaptive** is on and the current `.cov` provides an accent color, the cover color overrides your manually selected accent.

### HEX entry screen

| Control | Action |
|---|---|
| `0–9`, `A–F` (keyboard or touch keypad) | Enter HEX digits (`RRGGBB` or `RGB`) |
| `Backspace` | Delete last digit |
| `Clear` | Clear input |
| `Enter` / `Add` | Save and select color (duplicates select the existing swatch) |
| `Q` or `Escape` / `Cancel` | Return to Theme screen |

---

## 5. Equalizer screen

Open with `E` or the **EQ** button on Playlists. Applies to **16-bit PCM WAV (mono/stereo)** only.

Bands: `60`, `250`, `1k`, `4k`, `12k` Hz (`-12 dB` to `+12 dB`).
Presets: `Flat`, `Bass`, `Treble`, `Vocal`, `Rock` (plus `Custom`).

| Control | Action |
|---|---|
| `Left` / `Right` | Select band |
| `Up` / `Down` | Adjust selected band by `±1 dB` |
| `0` or Numpad `0` | Reset selected band to `0 dB` |
| `P` or `Tab` / `Preset` | Cycle presets |
| `R` / `Reset` | Reset to `Flat` |
| `Space` or `E` / `On`/`Off` button | Toggle equalizer |
| `Enter`, `Q`, or `Backspace` / `Back` | Return |

Settings are saved in `eq.cfg`.

---

## 6. Speed & Pitch screen *(v1.3)*

Open with `K` (from Player or Playlists) or the **Spd** button on Playlists. Applies to **16-bit PCM WAV (mono/stereo)** only; OGG tracks show `Speed - WAV only`.

- **Speed range:** `0.50x` – `2.00x` (step `0.05x`).
- **Pitch range:** `50%` – `200%` (step `5%`).
- **Modes:**
  - **Link** — locks speed and pitch together (uses fast WAV header sample-rate override with full `~8 MiB` chunks; automatically falls back to PCM resampling if the speaker rejects custom rates).
  - **Free** — adjusts speed and pitch independently via background Hann overlap-add DSP.
- **Presets:** `Normal`, `Slowed`, `S.Slow`, `SpedUp`, `Nightcr`, `HalfTm`, `Deep`, `Chipmk` (plus `Custom`).

| Control | Action |
|---|---|
| `Up` / `Down` | Switch between Speed and Pitch bar |
| `Left` / `Right` | Decrease / increase active value by 1 step |
| Click/tap bar or `-` / `+` | Set directly or nudge active value |
| `L` or `Space` / `Link`/`Free` button | Toggle linked / independent mode |
| `P` or `Tab` / `Preset` | Cycle presets |
| `R`, `0`, or Numpad `0` / `Reset` | Reset to `Normal` (`1.00x` / `100%`) |
| `Enter`, `Q`, `Backspace`, or `K` / `Back` | Return |

Settings are saved in `speed.cfg`. Playback restarts smoothly from the current track position after a short debounce.

---

## 7. Quick reference

| Key | Player | Other screens |
|---|---|---|
| `Space` | Play / pause | Editor: toggle track; EQ: on/off; Speed: Link/Free |
| `Enter` | Play track | Confirm / open / save / add |
| `X` | Stop | — |
| `N` / `P` | Next / prev track | Playlists: `N` new; EQ & Speed: `P` preset |
| `Left` / `Right` | Prev / next track | Theme: accent; EQ: band; Speed: `-`/`+` |
| `Up` / `Down` | Cursor / meta scroll | Theme: mode; EQ: `±1 dB`; Speed: select bar |
| `PgUp` / `PgDn` | Cursor `±5` / meta `±5` | Theme: page; Editor: `±5` |
| `Home` / `End` | First / last track | — |
| `=` / `-` | Volume up / down | — |
| `[` / `]` | Seek back / forward | — |
| `S` / `R` | Shuffle / Repeat | EQ & Speed: `R` reset |
| `M` / `L` | Playlists | Playlists: `M` back; Speed: `L` Link/Free |
| `V` | Cycle view | — |
| `/` | Search | Editor: search |
| `T` / `E` / `K` | Theme / EQ / Speed | Playlists: open Theme / Speed |
| `Tab` | Keep search filter | EQ & Speed: next preset |
| `H` | — | Theme: add HEX color |
| `D` / `Delete` | — | Playlists: delete; Theme: delete custom color |
| `Q` | Quit | Back / cancel |
