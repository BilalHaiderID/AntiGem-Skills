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
├── smedia-compare/                    # Social Media Dual-Account Comparison suite
│   ├── README.md                      # Scoring rubric, matrix & hierarchy for smedia-compare
│   ├── facebook-compare-id/
│   │   └── SKILL.md                   # Compare two Facebook profiles/Pages (0–100 score)
│   ├── instagram-compare-id/
│   │   └── SKILL.md                   # Compare two Instagram accounts (0–100 score)
│   ├── snapchat-compare-id/
│   │   └── SKILL.md                   # Compare two public Snapchat accounts (0–100 score)
│   └── tiktok-compare-id/
│       └── SKILL.md                   # Compare two TikTok accounts (0–100 score)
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

### [`smedia-compare/`](./smedia-compare/README.md) — Social Media Dual-Account Comparison

A suite of structured, evidence-only skills powered by **`browser_mcp`** to compare **two accounts on the same platform** (main vs backup/alt) and compute a transparent **`0–100` similarity score** with reasons **for and against** a match.

| Skill | Platform | Key Comparison Signals |
| --- | --- | --- |
| [`facebook-compare-id`](./smedia-compare/facebook-compare-id/SKILL.md) | Facebook | Numeric FB ID era, naming/alias patterns, About & privacy signature, Friends/public `Following`, `"X others"` tag modals + 1-hop area check, posts/Reels, comments & reactors |
| [`instagram-compare-id`](./smedia-compare/instagram-compare-id/SKILL.md) | Instagram | Handle/bio/Threads patterns, **`liked_by` post liker overlap**, commenters & `Liked by author`, Tagged tab, Followers/Following samples, audio/location tags & circular upload schedule |
| [`snapchat-compare-id`](./smedia-compare/snapchat-compare-id/SKILL.md) | Snapchat | `dateCreated`/`dateModified` era, Bitmoji/avatar, active Story, Spotlight stats, raw captions vs AI descriptions, **`replyPosterId` comment/reply overlap** & circular upload schedule |
| [`tiktok-compare-id`](./smedia-compare/tiktok-compare-id/SKILL.md) | TikTok | Handle/bio patterns, **Reposts overlap**, Followers/Following, commenters & replies, hashtags/sounds/POI, editing specs & 64-bit video ID upload schedule |

👉 See **[`smedia-compare/README.md`](./smedia-compare/README.md)** for the full hierarchy, 100-point scoring rubric, verdict bands, signal matrix, and examples.

---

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

### Install a Folder
- **`smedia-compare` (all 4 compare skills):**
  ```text
  Install all skills from this folder:
  https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-compare
  ```
- **`smedia-diagnos` (all 4 diagnostic skills):**
  ```text
  Install all skills from this folder:
  https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos
  ```

### Install a Single Skill

**Compare Skills (`smedia-compare`):**
```text
Install this skill:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-compare/facebook-compare-id
```
```text
Install this skill:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-compare/instagram-compare-id
```
```text
Install this skill:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-compare/snapchat-compare-id
```
```text
Install this skill:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-compare/tiktok-compare-id
```

**Diagnostic Skills (`smedia-diagnos`):**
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

> Enable **Browser Automation MCP** (`browser_mcp`) inside AntiGem before running any `smedia-compare` or `smedia-diagnos` skill. Once installed, start a new chat (or reload skills) if the agent doesn't detect them immediately.

---

## Usage

Once installed, just ask your AntiGem agent directly in chat:

- *"Compare these two Facebook profiles: `<url1>` vs `<url2>`"*
- *"Are `@user1` and `@user2` the same person on Instagram?"*
- *"Compare `https://www.snapchat.com/@user1` and `https://www.snapchat.com/@user2`"*
- *"Compare `@user1` vs `@user2` on TikTok"*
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
