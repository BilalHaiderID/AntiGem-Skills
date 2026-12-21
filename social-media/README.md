# `social-media` — Social Media Agent Skills

> [← Back to `AntiGem-Skills`](../README.md)

[![Skills](https://img.shields.io/badge/Skills-9-brightgreen.svg)](#platform-overview)
[![Requires](https://img.shields.io/badge/Requires-browser__mcp%20%7C%20yt--dlp-orange.svg)](#requirements)

Plug-and-play AntiGem skills for structured, evidence-only analysis of **Facebook**, **Instagram**, **Snapchat**, and **TikTok** profiles.

---

## Category Hierarchy

```text
AntiGem-Skills/
└── social-media/                      # You are here
    ├── README.md                      # Category overview (diagnos, compare & clone)
    ├── diagnos/                       # Single-account diagnostics (4 skills)
    │   ├── README.md
    │   ├── facebook-dignos-id/SKILL.md
    │   ├── instagram-dignos-id/SKILL.md
    │   ├── snapchat-dignos-id/SKILL.md
    │   └── tiktok-dignos-id/SKILL.md
    ├── compare/                       # Dual-account 0–100 comparison (4 skills)
    │   ├── README.md
    │   ├── facebook-compare-id/SKILL.md
    │   ├── instagram-compare-id/SKILL.md
    │   ├── snapchat-compare-id/SKILL.md
    │   └── tiktok-compare-id/SKILL.md
    └── clone/                         # Archiving & backup scripts (1 skill)
        ├── README.md
        └── tiktok-dump-id/
            ├── SKILL.md
            └── tiktok_dump.sh
```

---

## Choose Your Suite

| Suite | Use When You Want To… | Output |
| --- | --- | --- |
| **[`diagnos/`](./diagnos/README.md)** | Inspect **1 account** in depth | Full profile report: stats, themes, location clues, captions/audio, editing skill, commenters/likers/reactors, network & PKT/UK schedule |
| **[`compare/`](./compare/README.md)** | Check if **2 accounts** on the same platform may be the same person | Transparent **`0–100` similarity score**, 6-category weighted breakdown, side-by-side table, exact overlaps & reasons **for / against** |
| **[`clone/`](./clone/README.md)** | Download/archive account videos, comments & metadata into folders | Organized per-account backup (`videos/`, `metadata/`, `thumbnails/`, `descriptions/`, `comments/`) powered by `yt-dlp` |

---

## Platform Overview

| Platform | Diagnose (1 Account) | Compare (2 Accounts) | Standout Signal |
| --- | --- | --- | --- |
| **Facebook** | [`facebook-dignos-id`](./diagnos/facebook-dignos-id/SKILL.md) | [`facebook-compare-id`](./compare/facebook-compare-id/SKILL.md) | Numeric FB ID era, About sub-tabs, `/map` Check-ins, reactors & 1-hop tags |
| **Instagram** | [`instagram-dignos-id`](./diagnos/instagram-dignos-id/SKILL.md) | [`instagram-compare-id`](./compare/instagram-compare-id/SKILL.md) | `liked_by` post likers, `Liked by author` hearts, Tagged tab & Threads links |
| **Snapchat** | [`snapchat-dignos-id`](./diagnos/snapchat-dignos-id/SKILL.md) | [`snapchat-compare-id`](./compare/snapchat-compare-id/SKILL.md) | `dateCreated`/`dateModified`, Spotlights & unique `replyPosterId` comments |
| **TikTok** | [`tiktok-dignos-id`](./diagnos/tiktok-dignos-id/SKILL.md) | [`tiktok-compare-id`](./compare/tiktok-compare-id/SKILL.md) | Reposts, sounds, 64-bit timestamps & [`tiktok-dump-id`](./clone/tiktok-dump-id/SKILL.md) backup |

---

## How to Install (Just Paste the Link)

Send this link to your **AntiGem AI agent** to install all 9 social media skills:

```text
Install all skills from this folder:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/social-media
```

Or install just one suite:
- **Diagnose only:** `https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/social-media/diagnos`
- **Compare only:** `https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/social-media/compare`
- **Clone / Archive only:** `https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/social-media/clone`

---

## Requirements

- **AntiGem Android IDE** (or any compatible agent supporting `SKILL.md`)
- **Browser Automation MCP (`browser_mcp`)** for `diagnos/` and `compare/`
- **`yt-dlp`**, **`python3`**, and **`ffmpeg`** for `clone/` *(checked on first use; installed only with permission)*
- For Facebook, Instagram & TikTok, an active browser session opened by the user

---

## Shared Safety Rules

1. **Ask First:** Clarifies only missing preferences via `ask_question` before scanning.
2. **Evidence Only:** Never fabricates data or overclaims circumstantial clues as proof.
3. **Strict Block Boundary:** Immediately stops and unlocks the browser on any CAPTCHA, checkpoint, login wall, privacy wall, or rate limit.
4. **Always Unlocks:** Releases the browser tab lock when finished or stopped.

---

## License

Part of [AntiGem-Skills](../README.md) — licensed under **GPL-3.0** (see [../LICENSE](../LICENSE)).
