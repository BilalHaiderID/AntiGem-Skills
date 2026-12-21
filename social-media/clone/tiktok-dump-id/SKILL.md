---
name: tiktok-dump-id
description: Archive/clone one or multiple TikTok accounts into organized per-account folders using yt-dlp (videos, metadata .info.json, comments, thumbnails, descriptions, and readable comments export). Always asks clarifying questions via ask_question first, checks first-run setup (`yt-dlp`, `python3`, `ffmpeg`), asks permission before installing any missing packages on Termux/Linux/macOS, and runs the bundled `tiktok_dump.sh` script with the user's chosen options. Use when the user asks to download/clone/dump/backup TikTok profile videos, comments, or metadata into folders with yt-dlp.
---

# `tiktok-dump-id` — Organized TikTok Account Archiver (`yt-dlp`)

Use this skill whenever the user wants to **download, clone, dump, or back up** videos, metadata, thumbnails, descriptions, and comments from **one or multiple TikTok accounts** into clean per-account folders.

## Core Rules (Non-Negotiable)
1. **Ask Questions First:** Before downloading or installing anything, skip options the user already gave and ask ONLY missing preferences in ONE `ask_question` call (plus plain-text prompt if the target `@username`(s) or list file is still missing).
2. **Permission Before Installing (First-Use Setup):** Check whether `yt-dlp`, `python3`, and `ffmpeg` are installed. **NEVER install system packages (`pkg`, `apt`, `brew`) or `pip` packages silently** — show what is missing and the exact install command, wait for user approval, and only then run `tiktok_dump.sh --setup --yes`.
3. **Honest TikTok Limits:** TikTok frequently blocks anonymous comment/profile extraction or rate-limits requests. If comments or videos are missing, report the exact count obtained and suggest supplying a user-exported `cookies.txt` file (never ask for passwords or bypass CAPTCHAs/anti-bot checks).
4. **Safe Defaults:** Always keep `--download-archive` enabled (so re-runs skip already downloaded items) and `--sleep-interval` / `--max-sleep-interval` enabled (`2`–`5s`).

---

## Step 1: Clarifying Intake (`ask_question`)

Check what the user already specified (target handle/URL, output folder, comments, limit). Ask ONLY what is missing in ONE `ask_question` call:

1. **What to Download (`--mode`):**
   - `Full archive — videos + metadata + comments + thumbnails + descriptions (Recommended)`
   - `Videos only (fastest)`
   - `Metadata, comments & thumbnails only (no video files)`
2. **Comments Export:**
   - `Save in .info.json AND export readable comments (.txt + .json) (Recommended)`
   - `Save inside .info.json only`
   - `Skip comments`
3. **Save Folder (`--out`):**
   - `~/tiktok_archives (Recommended)`
   - `/sdcard/Download/tiktok_archives` *(phone storage)*
   - `Custom folder path`
4. **How Many Videos Per Account (`--limit`):**
   - `All available videos (Recommended)`
   - `Latest 10 videos (quick test)`
   - `Latest 5 videos`
5. **Authentication (`--cookies`):**
   - `Public / no cookies (Recommended)`
   - `I have a cookies.txt file`

*(If no `@username`, TikTok profile URL, or list file was given yet, ask for it in plain text alongside or right after.)*

---

## Step 2: First-Use Setup Check

Check installed tools and locate `tiktok_dump.sh` (typically inside the same folder as this `SKILL.md`):

```bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)" # or the installed skill directory
command -v yt-dlp python3 ffmpeg || true
yt-dlp --version 2>/dev/null || true
```

- If **all tools are installed**, continue straight to Step 3.
- If **any tool is missing**:
  1. Tell the user clearly which tool(s) are missing and why they are needed (`yt-dlp` downloads videos/metadata, `python3` exports readable comments, `ffmpeg` merges video/audio streams).
  2. Run `bash <skill-dir>/tiktok_dump.sh --setup` (without `--yes`) OR show the exact install command and **ask permission first**.
  3. Only after the user approves, run:
     ```bash
     bash <skill-dir>/tiktok_dump.sh --setup --yes
     ```

---

## Step 3: Run `tiktok_dump.sh` With User's Options

Ensure the script is executable (`chmod +x <skill-dir>/tiktok_dump.sh`), then run it with the chosen flags:

```bash
# Single account — full archive + readable comments export
bash <skill-dir>/tiktok_dump.sh \
  -u "@USERNAME" \
  -o "~/tiktok_archives" \
  -m full \
  --extract-comments

# Multiple accounts from a file
bash <skill-dir>/tiktok_dump.sh \
  -f "~/tiktok_ids.txt" \
  -o "/sdcard/Download/tiktok_archives" \
  -m full \
  --extract-comments \
  -l 10
```

Available flags:
- `-u, --url <target>` — `@username` or TikTok profile URL (repeatable)
- `-f, --file <path>` — text file with one `@username` or URL per line
- `-o, --out <dir>` — base output folder (default: `~/tiktok_archives`)
- `-m, --mode <full|videos|meta>` — what to download
- `--comments` / `--no-comments` — toggle comments inside `.info.json`
- `--thumbnails` / `--no-thumbnails` — toggle cover thumbnails
- `--extract-comments` — parse `metadata/*.info.json` into readable `comments/*.txt`, `comments/*.json`, and `comments_summary.txt`
- `-l, --limit <N>` — cap videos per account (`--playlist-end N`)
- `--cookies <path>` — Netscape `cookies.txt` for rate-limited/blocked profiles or comments
- `--min-sleep <sec>` / `--max-sleep <sec>` — request pacing (default: `2`–`5s`)
- `--dry-run` — preview the exact `yt-dlp` command without downloading
- `--setup` / `--yes` — check and (with approval) install missing dependencies

### Output Folder Structure
```text
<out>/<username>/
├── archive.txt              # Tracks downloaded IDs so re-runs only fetch new videos
├── videos/                  # YYYYMMDD_<id>.mp4
├── metadata/                # YYYYMMDD_<id>.info.json (stats, captions & raw comments)
├── thumbnails/              # Cover images
├── descriptions/            # Raw caption text files
└── comments/                # (with --extract-comments)
    ├── comments_summary.txt
    ├── YYYYMMDD_<id>_comments.txt
    └── YYYYMMDD_<id>_comments.json
```

---

## Step 4: Verify & Report Summary

After the run finishes, report clearly:
1. **Saved Location** (clickable path to `<out>/<username>/`).
2. **Exact Counts:** number of videos, metadata files, thumbnails, descriptions, and exported comments (or note if `0` comments were returned due to TikTok restrictions).
3. **Any Skipped/Failed Items** and the exact next step (e.g., re-run later to grab only new uploads, or pass `--cookies cookies.txt` if TikTok blocked anonymous access).
