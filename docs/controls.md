# LuaAMP Controls

This document describes the controls in the current LuaAMP player build. The interface is available on the computer terminal and on attached monitors. You can use the keyboard on the computer, or click/tap the on-screen controls.

## 1. Player screen

### Playback

| Control | Action |
|---|---|
| `Space` | Play / pause the selected track |
| `X` | Stop playback |
| `N` or `Right Arrow` | Go to the next track |
| `P` or `Left Arrow` | Go to the previous track |
| `Enter` | Play the track under the queue cursor |
| `Prev` / `Next` buttons | Previous / next track |
| `Play` / `Pause` button | Play or pause |
| `Stop` button | Stop playback |

Selecting a track in the queue and pressing `Enter` starts it immediately. The previous/next commands follow the current play order, including shuffle.

### Playback position (seek)

| Control | Action |
|---|---|
| `[` | Seek backward by the configured seek step |
| `]` | Seek forward by the configured seek step |
| `<<` / `>>` buttons | Seek backward / forward by the configured seek step |
| Click/tap the progress bar | Jump to the corresponding position in the track |

The default seek step is 10 seconds. It can be changed with `SEEK_STEP` in `lib/config.lua`.

After several rapid seek actions, LuaAMP applies the final position shortly after the last input. The progress display updates immediately.

**Format note:** WAV seeking is supported. OGG seeking/resume is experimental and depends on finding a suitable Ogg page boundary; if it cannot resume from the requested position, the player may restart the track and display a message.

### Volume

| Control | Action |
|---|---|
| `=` or Numpad `+` | Increase volume |
| `-` or Numpad `-` | Decrease volume |
| `+` / `-` buttons | Increase / decrease volume |

Volume changes in steps of `0.1`. The normal range is `0.0` to `1.0`. The current value is displayed next to `Vol`.

For WAV playback, a volume change restarts the audio from the current position after a short debounce delay. OGG playback uses the speaker's volume argument and may not update in exactly the same way while audio is already playing.

### Queue navigation

| Key | Action |
|---|---|
| `Up Arrow` | Move the queue cursor up |
| `Down Arrow` | Move the queue cursor down |
| `Page Up` | Move the cursor up by five entries |
| `Page Down` | Move the cursor down by five entries |
| `Home` | Move to the first queue entry |
| `End` | Move to the last queue entry |

The queue cursor selects a track; it does not change the currently playing track until you press `Enter` or choose that track.

### Shuffle and repeat

| Key / button | Action |
|---|---|
| `S` / `Shuffle` | Toggle shuffle on or off |
| `R` / `Repeat` | Cycle through repeat modes |

Repeat modes cycle in this order:

1. **Off** — normal playback order; playback stops after the final track.
2. **All** — restart the queue after its final track.
3. **One** — automatically repeat the current track.

When shuffle is enabled, LuaAMP randomizes the play order. The currently playing track is kept at the beginning of the shuffled order when shuffle is switched on.

### Search

| Key / control | Action |
|---|---|
| `/` | Open search |
| Type text | Filter the queue |
| `Backspace` | Delete the previous character; if the search field is already empty, close search |
| `Up` / `Down` | Move through filtered results |
| `Page Up` / `Page Down` | Move through filtered results by five entries |
| `Enter` | Play the selected search result |
| `Tab` | Stop typing but keep the current filter |

Search matches words against the track title, artist, album, and filename. All entered words must match. Search can also be used in the playlist editor to find tracks.

Press `Backspace` until the query is empty, or click/tap **Clear** in the search bar to restore the full list. Click/tap the search bar itself to resume typing.

### Display modes

Press `V` or click the view button to cycle through these modes:

1. **List** — the track queue.
2. **Visualizer** — spectrum bars, using a precomputed `.vis` file when available or live WAV analysis where supported.
3. **Cover** — displays the track's `.cov` cover.
4. **Metadata** — displays technical file information and embedded tags.

The view button shows the name of the next mode. Press `V` again to continue cycling.

On very small screens, LuaAMP uses a compact layout. Playback controls remain available, while the list and visual display are adapted to the available space.

### Metadata view

The Metadata view can show:

- File name
- Audio format
- Sample rate
- Number of channels (Mono / Stereo where applicable)
- Bit depth, when available
- Duration
- File size
- Embedded metadata tags, including available Vorbis comments or WAV INFO fields

Use `Up` and `Down` to scroll one line at a time, or `Page Up` and `Page Down` to scroll five lines at a time. Metadata is loaded when this view is displayed and cached for the selected track.

If a file does not contain embedded tags, the view reports that no embedded tags are available. Some technical fields may be shown as `Unknown` when the file parser cannot provide them.

## 2. Playlists screen

Open the playlist screen with `M` or `L`, or with the **Playlists** button.

| Key / control | Action |
|---|---|
| `Up` / `Down` | Select a playlist |
| `Enter` | Load and play the selected playlist |
| `N` / `New` | Create a playlist |
| `E` / `Edit` | Edit the selected playlist |
| `D` / `Delete` | Delete the selected playlist; press again to confirm |
| `T` / `Theme` | Open the theme screen |
| `Q`, `Backspace`, or `M` / `Back` | Return to the player |

The first entry, **Whole library**, represents the complete music library. It cannot be edited or deleted.

The playlist screen also provides **EQ** and **Theme** buttons in its header.

### Creating a playlist

1. Choose **New** or press `N`.
2. Enter a playlist name.
3. Choose **Next** or press `Enter`.
4. The playlist editor opens. Select the tracks you want to include.
5. Press `Enter` or choose **Save** to save the playlist.

An empty name returns to the playlist screen. The reserved name `Whole library` cannot be used for a custom playlist.

### Editing a playlist

1. Select a custom playlist.
2. Choose **Edit** or press `E`.
3. Use `Up` and `Down` to move through the library.
4. Press `Space` to add or remove the highlighted track.
5. Use **Find** or `/` to search within the library.
6. Press `Enter` or choose **Save** to save the changes.

The order in which tracks are selected becomes their order in the playlist. Press `Q` or choose **Cancel** to leave the editor without saving.

### Deleting a playlist

Select a custom playlist and press `D` or choose **Delete**. LuaAMP asks for confirmation: perform the delete action a second time to confirm. The **Whole library** entry cannot be deleted.

## 3. Playlist editor

| Key / control | Action |
|---|---|
| `Up` / `Down` | Move through the music library |
| `Page Up` / `Page Down` | Move by five entries |
| `Space` | Toggle the selected track's inclusion |
| `/` | Open search |
| `Enter` / `Save` | Save the playlist |
| `Q` / `Cancel` | Cancel editing and return to playlists |

A selected track is marked in the editor. The saved playlist follows the order in which tracks were selected, not necessarily their original library order.

When search is active, type to filter the library. Press `Tab` to keep the filter while leaving text-entry mode. Press `Enter` to toggle the currently highlighted result while editing.

## 4. Theme screen

Open the theme screen with `T` from the player or playlist screen.

| Key / control | Action |
|---|---|
| `Left` / `Right` | Select the previous / next accent color |
| `Page Up` / `Page Down` | Change the accent-color page |
| `Up` / `Down` | Switch between Dark and Light mode |
| `A` / `Adaptive` | Toggle adaptive accent color |
| `H` / `+ HEX` | Open the custom HEX color screen |
| `D` or `Delete` / `Delete` | Delete the selected custom color |
| `Enter`, `Q`, or `Backspace` / `Back` | Return to the previous screen |

The accent palette is paginated, with up to nine swatches on each page. Use the **Prev** and **Next** buttons or `Page Up` / `Page Down` to browse pages. The selected accent is marked with an asterisk.

### Adaptive accent

When Adaptive is enabled, LuaAMP can derive the accent color from the current track's cover. This can make a manually selected accent less apparent while a cover with a detected color is active. Turn Adaptive off to use the selected accent directly.

### Adding a custom HEX color

1. Open the theme screen.
2. Choose **+ HEX** or press `H`.
3. Enter a color as `RRGGBB` (six hexadecimal digits). The short `RGB` form is also accepted.
4. On a computer, type the hexadecimal characters. On a touch monitor, use the on-screen hexadecimal keypad.
5. Choose **Add** or press `Enter`.

The preview updates as the color is entered. Existing colors are not duplicated; if the color already exists, LuaAMP selects the existing entry. Custom colors are stored in `themes.cfg` inside the configured playlist/settings directory and are kept separately from the program files.

### Removing a custom color

Select a custom accent and choose **Delete**, or press `D` / `Delete`. Built-in accents cannot be removed.

## 5. Equalizer screen

Open the equalizer with `E` from the player screen, or use the **EQ** button on the playlist screen.

**Format limitation:** The equalizer processes supported WAV audio only. It does not process OGG files.

The equalizer has five bands:

| Band label | Approximate center frequency |
|---|---:|
| `60` | 60 Hz |
| `250` | 250 Hz |
| `1k` | 1 kHz |
| `4k` | 4 kHz |
| `12k` | 12 kHz |

Each band's gain can be adjusted from `-12 dB` to `+12 dB`.

| Key / control | Action |
|---|---|
| `Left` / `Right` | Select the previous / next frequency band |
| `Up` / `Down` | Increase / decrease the selected band's gain by `1 dB` |
| `0` or Numpad `0` | Set the selected band to `0 dB` |
| `P` or `Tab` / `Preset` | Cycle through equalizer presets |
| `R` / `Reset` | Reset all bands to the Flat preset |
| `Space` or `E` | Turn the equalizer on or off |
| `Enter`, `Q`, or `Backspace` / `Back` | Return to the previous screen |

You can also click/tap a band to select it. The gain controls on the band display adjust its level in `1 dB` steps.

Available presets:

- **Flat** — all bands at `0 dB`.
- **Bass** — boosts the low frequencies.
- **Treble** — boosts the high frequencies.
- **Vocal** — emphasizes the midrange.
- **Rock** — boosts bass and treble with a reduced middle band.

Changing an equalizer setting while a supported WAV track is playing causes playback to be rebuilt from the current position. The equalizer settings and enabled state are saved in `eq.cfg`.

## 6. HEX entry screen

The HEX entry screen is opened from the theme screen.

| Key / control | Action |
|---|---|
| `0`–`9`, `A`–`F` | Enter hexadecimal digits |
| `Backspace` | Remove the last digit |
| `Clear` | Clear the entire input |
| `Enter` / `Add` | Add or select the entered color |
| `Q` or `Escape` / `Cancel` | Return to the theme screen |

The input accepts up to six digits. A valid color must contain either three or six hexadecimal digits when added.

## 7. Mouse and touch controls

The interface is designed for both mouse and touch input. Click or tap the corresponding on-screen element to use it.

- Playback buttons control previous, play/pause, seek, next, and stop.
- The progress bar seeks to the selected position.
- Queue and playlist rows select entries.
- Theme swatches select accent colors.
- Theme page buttons browse the accent palette.
- Equalizer band columns select and adjust frequency bands.
- On-screen buttons provide the same actions as their keyboard shortcuts.

The mouse wheel moves the list cursor on the computer terminal. Wheel scrolling is not available on monitor touchscreens; use the on-screen controls or keyboard instead.

## 8. Quick reference

| Key | Player | Playlists / editor / other screens |
|---|---|---|
| `Space` | Play / pause | Editor: toggle track; EQ: toggle equalizer |
| `Enter` | Play selected track | Confirm, open, save, or add depending on the screen |
| `X` | Stop | — |
| `N` | Next track | Playlists: new playlist |
| `P` | Previous track | EQ: — |
| `Left` / `Right` | Previous / next track | Theme: previous / next accent; EQ: previous / next band |
| `Up` / `Down` | Move queue cursor | Navigate or adjust the current screen |
| `Page Up` / `Page Down` | Move cursor by five | Theme: change palette page; metadata: scroll |
| `Home` / `End` | First / last queue entry | — |
| `=` / `-` | Volume up / down | — |
| `[` / `]` | Seek backward / forward | — |
| `S` | Toggle shuffle | — |
| `R` | Cycle repeat mode | EQ: reset |
| `M` / `L` | Open playlists | Playlists: return to player |
| `V` | Cycle display mode | — |
| `/` | Search | Editor: search |
| `T` | Open theme | Theme: — |
| `E` | Open equalizer | EQ: toggle equalizer |
| `Q` | Quit player | Return / cancel depending on screen |
| `Tab` | Search: stop typing, keep filter | EQ: next preset |
| `H` | — | Theme: add HEX color |
| `D` / `Delete` | — | Playlists: delete; Theme: delete custom color |

## 9. Format and feature limitations

- The player supports local `.wav` and `.ogg` music files.
- The equalizer works with supported PCM WAV files (16-bit, mono or stereo). OGG playback is not equalized.
- OGG data is not decoded by the player. OGG seeking and resume are experimental.
- The spectrum can use precomputed `.vis` data; live analysis is available for PCM WAV audio.
- Cover images use the player's `.cov` format.
- Some metadata fields depend on the information present in the audio file and on the format parser.
