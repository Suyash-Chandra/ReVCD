![ReVCD – Video CD to MP4](assets/revcd.svg)

# ReVCD

Turn old Video CD recordings into MP4 files for phones, laptops, and Google Drive. Pick a batch of tracks, choose a destination, and keep the originals. ReVCD processes your videos locally on Windows.

**[Download ReVCD for Windows (.zip)](https://github.com/Suyash-Chandra/ReVCD/archive/refs/heads/main.zip)** · [Quick start](#quick-start) · [Encoding details](#how-it-works) · [Troubleshooting](#troubleshooting)

Windows 10/11  ·  Windows PowerShell  ·  FFmpeg (installed separately)

## Why ReVCD?

An hour of footage on an old Video CD can look like a single 650 MB file called `AVSEQ01.DAT`. The next disc may use exactly the same name. ReVCD handles the encoding settings and numbers duplicate filenames so you can collect multiple discs in one folder.

## Quick start

1. Download the ZIP above, then **Extract All** in Windows.
2. Copy each disc’s `MPEGAV` folder to a separate folder on your PC. Different discs often reuse the same filenames.
3. Double-click **Start.cmd**. Keep `Converter.ps1` beside it.
4. If prompted, enter **Y** to install FFmpeg through WinGet. Once installation finishes, close the window and reopen **Start.cmd**.
5. Select one or more `.DAT`, `.MPG`, or `.MPEG` files from the same folder. Hold **Ctrl** to select individual tracks.
6. Choose a writable output folder. ReVCD processes tracks one at a time and prints the saved path for each successful conversion.

> **Before sharing**, compare the duration with the original and play the beginning, middle, and end. Check that voices match the picture. Keep the source files as your archive.

### Manual FFmpeg setup

If WinGet is unavailable, follow the Windows build links on the [FFmpeg download page](https://ffmpeg.org/download.html). Extract the build and place `bin\ffmpeg.exe` beside `Start.cmd`. The launcher checks there first, then searches your system’s `PATH`.

FFmpeg is a separate dependency. Once installed, conversion works offline.

## What happens to my files?

| Situation | Result |
| --- | --- |
| Select `AVSEQ01.DAT` | The converter writes `AVSEQ01.mp4` and leaves the DAT untouched. |
| Another disc uses the same name | The next copy becomes `AVSEQ01 (2).mp4`, then `AVSEQ01 (3).mp4`. |
| A conversion fails or is interrupted | An unfinished file may remain with a `.partial.mp4` suffix. |
| Select several tracks | Each track gets its own MP4. Disc menus and chapter navigation are omitted. |

## How it works

[Start.cmd](Start.cmd) starts Windows PowerShell and captures diagnostic output. [Converter.ps1](Converter.ps1) opens the Windows Forms dialogs, queues the selected files, and runs FFmpeg for each one. It gives the temporary file its final name only after FFmpeg returns a successful exit code.

| Encoding choice | Purpose |
| --- | --- |
| H.264 via `libx264`, CRF 17 | Favors picture quality. Output size varies with the footage. |
| `yuv420p` | Supports playback on a wide range of devices. |
| Square pixels, original height | Adjusts width to preserve the display proportions reported by the source. |
| AAC at 160 kbps | Encodes the first audio track when present. Silent sources stay silent. |
| MP4 with `+faststart` | Moves playback metadata to the beginning so compatible players can start before the entire file downloads. |

For example, a 352 × 288 recording flagged for 4:3 display becomes 384 × 288 with square pixels. This keeps faces and objects in proportion. Re-encoding is lossy and cannot restore detail missing from the CD.

## Scope

ReVCD converts video tracks you can already copy to your PC. It does not read disc images, repair damaged sectors, or recreate interactive menus. For a standard Video CD, check `MPEGAV` for every `AVSEQ*.DAT` track. If the disc includes a `SEGMENT` folder, check it separately for photos or short clips.

## Troubleshooting

| Problem | What to try |
| --- | --- |
| The window closes immediately | Extract the whole ZIP. Open Command Prompt in the extracted folder and run `Start.cmd` to keep errors visible. |
| FFmpeg is still missing | Place `ffmpeg.exe` beside `Start.cmd` and reopen the launcher. |
| The terminal seems stuck | Check the output folder for a growing `.partial.mp4` file. The launcher redirects FFmpeg statistics to the log. |
| A DAT file fails to open | Check that it came from `MPEGAV`. Many unrelated applications also use the DAT extension. Try copying the track from the disc again. |
| The MP4 ends early or skips | Check the original at the same timestamp. Disc read errors can survive conversion even when FFmpeg reports success. |

The launcher prints the log path at startup. Look for `ReVCD-*.log` in `%TEMP%`. Remove personal folder names before posting logs in a public issue.

---

Built by [Suyash Chandra](https://github.com/Suyash-Chandra) using [FFmpeg](https://ffmpeg.org/).
