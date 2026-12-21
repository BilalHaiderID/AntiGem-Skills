# `social-media/clone` — Social Media Archiving & Backup

> [← Back to `social-media`](../README.md) · [↑ `AntiGem-Skills` root](../../README.md)

Plug-and-play AntiGem skills and helper scripts for backing up and organizing **public or user-authorized social media accounts** into clean per-account folders using **`yt-dlp`**.

---

## Folder Hierarchy

```text
AntiGem-Skills/
└── social-media/
    └── clone/                         # You are here
        ├── README.md                  # Suite overview & install guide
        └── tiktok-dump-id/
            ├── SKILL.md               # Interactive TikTok archiver skill (asks options first)
            └── tiktok_dump.sh         # Multi-option Termux/Linux/macOS yt-dlp script
```

---

## Included Skills

### 1. [`tiktok-dump-id`](./tiktok-dump-id/SKILL.md)
Interactive TikTok profile archiver powered by **`yt-dlp`** + bundled [`tiktok_dump.sh`](./tiktok-dump-id/tiktok_dump.sh).
- **Asks options first** via `ask_question` (mode, comments export, output folder, video limit, optional `cookies.txt`).
- **First-use setup check** (`--setup`) verifies `yt-dlp`, `python3`, and `ffmpeg` and asks permission before installing anything.
- **Per-account folder layout:**
  ```text
  <out>/<username>/
  ├── archive.txt              # Prevents re-downloading existing videos
  ├── videos/                  # YYYYMMDD_<id>.mp4
  ├── metadata/                # YYYYMMDD_<id>.info.json
  ├── thumbnails/              # Cover images
  ├── descriptions/            # Caption text files
  └── comments/                # Readable .txt / .json export (--extract-comments)
  ```
- **Supports single or batch cloning:** `-u @user1 -u @user2` or `-f accounts.txt`.

---

## How to Install (Just Paste the Link)

### Install the `clone` Suite
```text
Install all skills from this folder:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/social-media/clone
```

### Install `tiktok-dump-id` Only
```text
Install this skill:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/social-media/clone/tiktok-dump-id
```

> Start a new chat (or reload skills) after installation so AntiGem picks up `SKILL.md` and `tiktok_dump.sh`.

---

## Example Prompts

- *"Dump all videos and comments from `@username` on TikTok into `~/tiktok_archives`."*
- *"Clone these TikTok accounts into `/sdcard/Download/tiktok_archives` (latest 10 videos each): `@user1`, `@user2`."*
- *"Save metadata and comments only (no videos) from `@username`."*
- *"Run first-time setup for `tiktok-dump-id`."*

---

## Requirements

- **AntiGem Android IDE** (Termux) or Linux/macOS shell
- **`yt-dlp`**, **`python3`**, and **`ffmpeg`** *(checked automatically on first run; installed only with your permission)*

---

## License

Part of [AntiGem-Skills](../../README.md) — licensed under **GPL-3.0** (see [../../LICENSE](../../LICENSE)).
