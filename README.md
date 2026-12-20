# AntiGem-Skills

A collection of plug-and-play AI agent skills ready for direct use in the **AntiGem Android IDE** and terminal.

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](./LICENSE)
[![Platform](https://img.shields.io/badge/Platform-AntiGem%20%7C%20Android%20%7C%20Termux-green.svg)](#how-to-install-just-paste-the-link)

---

## Repository Hierarchy

```text
AntiGem-Skills/
├── README.md                          # Main repository guide (you are here)
├── LICENSE                            # GNU General Public License v3.0
└── smedia-diagnos/                    # Social Media Account Diagnostics suite
    ├── README.md                      # Detailed guide & hierarchy for smedia-diagnos
    ├── facebook-dignos-id/
    │   └── SKILL.md                   # Facebook profile, About, Reels, comments & reactors diagnosis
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

A suite of structured, evidence-only diagnostic skills powered by **`browser_mcp`** for analyzing Facebook, Instagram, Snapchat, and TikTok accounts directly inside AntiGem.

- **Clarifies first:** Every skill asks only missing preferences in one short prompt before scanning.
- **Evidence-only reporting:** Covers profile metadata, content themes, filming location clues, captions/hashtags/audio, editing & production skill, comments & creator replies, network clues, and upload schedules (PKT & UK time).
- **Safe by design:** Stops immediately on CAPTCHAs, checkpoints, privacy walls, or rate limits and always unlocks the browser when finished.

| Skill | Platform | Key Capabilities |
| --- | --- | --- |
| [`facebook-dignos-id`](./smedia-diagnos/facebook-dignos-id/SKILL.md) | Facebook | Intro/About sub-tabs, Check-ins (`/map`), Friends/public `Following`, posts & Reels views, comments & creator replies, reactors (`See who reacted to this`), themes, locations, editing skill, timestamps (PKT & UK) |
| [`instagram-dignos-id`](./smedia-diagnos/instagram-dignos-id/SKILL.md) | Instagram | Posts & reels views, comments, `Liked by author` hearts, creator replies, post likers (`liked_by`), followers/following mutuals, themes, locations, editing skill, upload schedule |
| [`snapchat-dignos-id`](./smedia-diagnos/snapchat-dignos-id/SKILL.md) | Snapchat | Public profile metadata, active Public Story, Spotlight stats (`VideoObject` / `SocialMediaPosting`), Spotlight comments & creator replies, themes, locations, editing skill, upload schedule |
| [`tiktok-dignos-id`](./smedia-diagnos/tiktok-dignos-id/SKILL.md) | TikTok | Posts, reposts, comments, creator replies, followers/following, themes, locations, sounds/hashtags, editing skill, upload schedule |

👉 See **[`smedia-diagnos/README.md`](./smedia-diagnos/README.md)** for the full hierarchy, platform comparison matrix, workflow, and usage examples.

---

## How to Install (Just Paste the Link)

No manual commands needed — just paste the repository link, a folder sublink, or a single skill link directly into your **AntiGem AI agent chat** and ask it to install.

### Install the Full Collection
```text
Install the skills from this GitHub repo:
https://github.com/BilalHaiderID/AntiGem-Skills
```

### Install a Folder (`smedia-diagnos`)
```text
Install all skills from this folder:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos
```

### Install a Single Skill
```text
Install this skill:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos/facebook-dignos-id
```
```text
Install this skill:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos/instagram-dignos-id
```
```text
Install this skill:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos/snapchat-dignos-id
```
```text
Install this skill:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos/tiktok-dignos-id
```

> Enable **Browser Automation MCP** (`browser_mcp`) inside AntiGem before running any `smedia-diagnos` skill. Once installed, start a new chat (or reload skills) if the agent doesn't detect them immediately.

---

## Usage

Once installed, just ask your AntiGem agent directly in chat:

- *"Diagnose this Facebook profile: `https://www.facebook.com/<username>`"*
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
