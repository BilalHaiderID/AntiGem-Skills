# AntiGem-Skills

A collection of plug-and-play AI agent skills ready for direct use in the **AntiGem Android IDE** and terminal.

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](./LICENSE)
[![Platform](https://img.shields.io/badge/Platform-AntiGem%20%7C%20Android%20%7C%20Termux-green.svg)](#quick-install)

---

## Repository Hierarchy

```text
AntiGem-Skills/
├── README.md                          # Main repository guide (you are here)
├── LICENSE                            # GNU General Public License v3.0
└── smedia-diagnos/                    # Social Media Account Diagnostics suite
    ├── README.md                      # Detailed guide & hierarchy for smedia-diagnos
    ├── instagram-dignos-id/
    │   └── SKILL.md                   # Instagram account, network & likers diagnosis
    ├── snapchat-dignos-id/
    │   └── SKILL.md                   # Snapchat public profile, Story & Spotlight diagnosis
    └── tiktok-dignos-id/
        └── SKILL.md                   # TikTok account, reposts & comments diagnosis
```

---

## Skill Collections

### [`smedia-diagnos/`](./smedia-diagnos/README.md) — Social Media Account Diagnostics

A suite of structured, evidence-only diagnostic skills powered by **`browser_mcp`** for analyzing Instagram, Snapchat, and TikTok accounts directly inside AntiGem.

- **Clarifies first:** Every skill asks only missing preferences in one short prompt before scanning.
- **Evidence-only reporting:** Covers profile metadata, content themes, filming location clues, captions/hashtags/audio, editing & production skill, comments & creator replies, network clues, and upload schedules (PKT & UK time).
- **Safe by design:** Stops immediately on CAPTCHAs, checkpoints, privacy walls, or rate limits and always unlocks the browser when finished.

| Skill | Platform | Key Capabilities |
| --- | --- | --- |
| [`instagram-dignos-id`](./smedia-diagnos/instagram-dignos-id/SKILL.md) | Instagram | Posts & reels views, comments, `Liked by author` hearts, creator replies, post likers (`liked_by`), followers/following mutuals, themes, locations, editing skill, upload schedule |
| [`snapchat-dignos-id`](./smedia-diagnos/snapchat-dignos-id/SKILL.md) | Snapchat | Public profile metadata, active Public Story, Spotlight stats (`VideoObject` / `SocialMediaPosting`), Spotlight comments & creator replies, themes, locations, editing skill, upload schedule |
| [`tiktok-dignos-id`](./smedia-diagnos/tiktok-dignos-id/SKILL.md) | TikTok | Posts, reposts, comments, creator replies, followers/following, themes, locations, sounds/hashtags, editing skill, upload schedule |

👉 See **[`smedia-diagnos/README.md`](./smedia-diagnos/README.md)** for the full hierarchy, platform comparison matrix, workflow, and usage examples.

---

## Quick Install

Clone the repository inside AntiGem's terminal (Termux):

```bash
git clone https://github.com/BilalHaiderID/AntiGem-Skills.git
cd AntiGem-Skills
```

Install all skills from `smedia-diagnos/`:

```bash
mkdir -p ~/.gemini/config/skills
cp -r smedia-diagnos/*-dignos-id ~/.gemini/config/skills/
```

Or install a single skill:

```bash
cp -r smedia-diagnos/instagram-dignos-id ~/.gemini/config/skills/
```

> After copying, start a new chat (or reload skills) in AntiGem so the agent detects the new `SKILL.md` files. Enable **Browser Automation MCP** (`browser_mcp`) before running any `smedia-diagnos` skill.

---

## Usage

Ask your AntiGem agent directly in chat:

- *"Diagnose this Instagram account: `@username`"*
- *"Inspect this Snapchat link: `https://www.snapchat.com/@username`"*
- *"Analyze this TikTok profile: `@username`"*

The agent loads the matching `SKILL.md`, asks any missing options, and outputs a structured, evidence-only report.

---

## Safety & Responsible Use

- Designed strictly for **publicly accessible or user-authorized browser sessions**.
- Skills **never** solve, bypass, wait out, or circumvent CAPTCHAs, checkpoints, login requirements, privacy walls, or rate limits.

---

## License

Licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see [LICENSE](./LICENSE).
