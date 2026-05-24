# SongSwapper for osu! lazer

A GUI tool for creating osu! lazer-compatible swapped-song beatmap exports.

This fork targets the current osu! lazer storage layout. Lazer no longer stores
beatmaps as normal `Songs/<set>/*.osu` folders. It stores every file as a
SHA-256-addressed blob under:

```text
<lazer data root>/files/<first hex>/<first two hex>/<sha256>
```

The metadata that links original filenames to those blobs is stored in
`client.realm`. Because the blob filename must equal the file content SHA-256,
the safe workflow is to export a new `.osz` and import it back into lazer rather
than overwriting files in-place.

## Ranked score warning

This swapper is only for replacing songs in local beatmap exports. The generated
`.osz` is imported as a local copy, not as the original ranked beatmap.

After a song swap, the beatmap files and audio no longer match the official
ranked beatmap content or hashes. Scores played on generated swapped maps are
therefore local/unranked and will not submit as ranked scores.

## What changed

- Scans an osu! lazer data folder containing `client.realm` and `files`.
- Uses parallel blob header scanning and beatmap parsing, with progress updates
  during large lazer file-store reads.
- Reads `.osu` beatmap blobs directly from the lazer SHA-256 file store.
- Resolves main audio blobs by beatmap set import timing and audio extension.
- Finds same / half / double BPM candidates and optional speed-matched songs.
- Lets you choose the output folder for generated `.osz` and `.mp3` exports.
- Creates a new `.osz` containing:
  - the selected beatmap set's `.osu` difficulties,
  - Beatmap B's aligned audio using Beatmap A's original `AudioFilename`,
  - referenced background assets when they can be resolved from the file store.
- Resets `BeatmapID` to `0` and `BeatmapSetID` to `-1`, and appends
  `(SongSwapper)` to difficulty names so the export imports as a local copy.
- Can export only the aligned replacement audio as an `.mp3` file without
  creating an `.osz`.

## Requirements

- Python 3.10+
- PySide6
- ffmpeg and ffprobe in `PATH`, or bundled beside the executable

Install Python dependencies:

```powershell
pip install -r requirements.txt
```

## Windows executable

The Windows release build is a single-file PyInstaller executable:

```text
dist/SongSwapper-lazer.exe
```

To rebuild it locally:

```powershell
.\build_exe.ps1
```

The release executable bundles ffmpeg and ffprobe. If you build manually without
an `ffmpeg_bin` folder, install ffmpeg system-wide or place `ffmpeg.exe` and
`ffprobe.exe` next to the exe before using audio conversion.

## Usage

1. Close osu! lazer before scanning or importing exports.
2. Run the app:

   ```powershell
   python osu_song_swapper.py
   ```

3. Select your osu! lazer data folder. It must contain `client.realm` and
   `files`.
4. Select the `Output folder` where generated `.osz` or `.mp3` exports should
   be written.
5. Click `Fast Scan / Rescan`.
6. Pick Beatmap A, the map/set whose song you want to replace in the export.
7. Pick Beatmap B, the song source.
8. Click `Create Changed Map Audio` to create an importable `.osz`, or click
   `Export MP3 Only` to write only the aligned replacement audio.
9. Import the generated `.osz` from your chosen output folder into osu! lazer,
   or use the exported `.mp3` manually.

The app does not modify `client.realm` or the `files` store.
Generated swapped maps are local copies, so their scores are not ranked.

## Known limitation

This version does not write into `client.realm`. That is intentional: direct
Realm edits are fragile across lazer releases and can corrupt the local database
if the object schema changes. The export-and-import workflow is slower but
matches lazer's current content-addressed storage model.
