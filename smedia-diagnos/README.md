# `smedia-diagnos` — Social Media Account Diagnostics

> [← Back to `AntiGem-Skills` root README](../README.md)

A plug-and-play collection of **AntiGem AI agent skills** for structured, evidence-only diagnosis of **Facebook**, **Instagram**, **Snapchat**, and **TikTok** profiles using **`browser_mcp`**.

---

## Folder Hierarchy

```text
AntiGem-Skills/
└── smedia-diagnos/                    # You are here
    ├── README.md                      # Suite overview, comparison & install guide
    ├── facebook-dignos-id/
    │   └── SKILL.md                   # 4-step Facebook profile, Reels & reactors skill
    ├── instagram-dignos-id/
    │   └── SKILL.md                   # 6-step Instagram account, network & likers skill
    ├── snapchat-dignos-id/
    │   └── SKILL.md                   # 4-step Snapchat public profile & Spotlight skill
    └── tiktok-dignos-id/
        └── SKILL.md                   # 4-step TikTok account, reposts & comments skill
```

---

## Included Skills

### 1. [`facebook-dignos-id`](./facebook-dignos-id/SKILL.md)
Structured Facebook profile or Page diagnosis (`facebook.com/<username>`, `profile.php?id=<id>`, or `mibextid=...` share link).
- **Workflow (4 steps):**
  1. Clarifying intake (`ask_question`)
  2. Lock tab & extract profile overview, About sub-tabs (including Sports/TV interests), Friends vs public `Following`, Reels views & Check-ins (`/map`)
  3. Timeline post scan plus direct Reel/post inspection (comments, creator replies, video specs & `See who reacted to this` modal)
  4. Structured analysis & report (themes, location clues, captions/links/audio, Reel skill, overlaps, reactors, female-linked activity & PKT/UK timestamps with `\u034f`/AM-PM integrity checks)

### 2. [`instagram-dignos-id`](./instagram-dignos-id/SKILL.md)
Structured Instagram account & network diagnosis (`@username` or `instagram.com/<username>`).
- **Workflow (6 steps):**
  1. Clarifying intake (`ask_question`)
  2. Lock tab & extract profile, grid, Reels views & Tagged tab
  3. Batched post/reel modal scan (comments, replies, `Liked by author` hearts, audio & location)
  4. Followers & following modal scan (mutuals & network sample)
  5. Post likers (`liked_by`) scan
  6. Structured analysis & report (themes, filming locations, captions/hashtags/audio/alt-text, editing skill, interactions & PKT/UK upload schedule)

### 3. [`snapchat-dignos-id`](./snapchat-dignos-id/SKILL.md)
Structured Snapchat public profile & Spotlight diagnosis (`@username`, `snapchat.com/@username`, or `snapchat.com/add/<username>`).
- **Workflow (4 steps):**
  1. Clarifying intake (`ask_question`)
  2. Lock tab & extract profile metadata, `ld+json` & Next.js payload (`dateCreated`, `dateModified`, Creator tier vs Regular/Private)
  3. Spotlight pagination, individual video stats (`VideoObject` & `SocialMediaPosting`), comments & creator replies (`View X reply` threads), and active Public Story check
  4. Structured analysis & report (reach + viral-outlier-adjusted baseline, themes, location clues, captions, editing skill & PKT/UK upload schedule)

### 4. [`tiktok-dignos-id`](./tiktok-dignos-id/SKILL.md)
Structured TikTok account & network diagnosis (`@username` or `tiktok.com/@username`).
- **Workflow (4 steps):**
  1. Clarifying intake (`ask_question`)
  2. Lock tab & extract profile, post grid, reposts & follower/following modals
  3. Batched deep comment & creator reply scan (timeout-safe)
  4. Structured analysis & report (themes, filming locations, captions/hashtags/sounds, editing skill, area clues, reposts, overlaps & PKT/UK upload schedule)

---

## Platform Capability Matrix

| Feature | `facebook-dignos-id` | `instagram-dignos-id` | `snapchat-dignos-id` | `tiktok-dignos-id` |
| --- | :---: | :---: | :---: | :---: |
| Profile metadata & bio | Yes (+ About sub-tabs & interests) | Yes | Yes (public & basic private fields) | Yes |
| Posts / videos & view counts | Yes (posts + Reels) | Yes (posts + reels) | Yes (Spotlight + active Public Story) | Yes |
| Comments & creator replies | Yes | Yes | Yes (public Spotlight only) | Yes |
| `Liked by author` hearts | — | Yes | — | — |
| Individual post likers / reactors | Yes (`See who reacted to this`) | Yes (`liked_by`) | — | No *(not exposed by TikTok)* |
| Reposts tab | — | — | — | Yes |
| Check-ins / tagged map | Yes (`/map`) | — | — | — |
| Friends / followers / following | Yes *(public `Following` if Friends hidden)* | Yes *(lazy-loaded)* | — | Yes *(if public)* |
| Content themes & filming locations | Yes | Yes | Yes | Yes |
| Captions, hashtags & audio/sound | Yes (+ Reel audio & AI labels) | Yes (+ `img.alt`) | Yes (captions vs AI descriptions) | Yes |
| Editing & production skill rating | Yes | Yes | Yes | Yes |
| Upload schedule (PKT & UK time) | Yes *(flags `\u034f` / AM-PM quirks)* | Yes | Yes | Yes |

---

## Requirements

- **AntiGem Android IDE** (or compatible agent environment supporting `SKILL.md` skills)
- **Browser Automation MCP (`browser_mcp`)** enabled in AntiGem settings
- For Facebook, Instagram & TikTok scans, an active browser session opened by the user (and any login/CAPTCHA/checkpoint resolved by the user)

---

## How to Install (Just Paste the Link)

Just send the folder link or any single skill sublink to your **AntiGem AI agent** — the AI will fetch and install it for you automatically.

### Install All 4 Skills
```text
Install all skills from this folder:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos
```

### Install One Skill
- **Facebook:**
  ```text
  Install this skill:
  https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos/facebook-dignos-id
  ```
- **Instagram:**
  ```text
  Install this skill:
  https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos/instagram-dignos-id
  ```
- **Snapchat:**
  ```text
  Install this skill:
  https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos/snapchat-dignos-id
  ```
- **TikTok:**
  ```text
  Install this skill:
  https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos/tiktok-dignos-id
  ```

> Start a new chat (or reload skills) in AntiGem after installation so the agent picks up the new `SKILL.md` files.

---

## Example Prompts

- *"Diagnose `https://www.facebook.com/<username>` — include About info, Reels, reactors, and activity timestamps."*
- *"Diagnose `@username` on Instagram — focus on comments, post likers, and upload times."*
- *"Check `https://www.snapchat.com/@username` for public Stories, Spotlight videos, and comments."*
- *"Run a full TikTok diagnosis on `@username` including reposts, video editing skill, and PKT/UK schedule."*

---

## Core Safety Rules (All Skills)

1. **Ask First:** Skips anything already provided and asks only missing preferences via `ask_question` before scanning.
2. **Evidence Only:** Never fabricates handles, counts, timestamps, quotes, or links; separates observed facts from cautious inferences and discloses sample coverage limits.
3. **Strict Anti-CAPTCHA / Checkpoint / Privacy Boundary:** Immediately stops and unlocks the browser (`browser_lock(locked=false)`) on any CAPTCHA, verification challenge, checkpoint, privacy wall, or rate limit.
4. **Always Unlocks:** Releases the browser tab lock when a scan finishes or halts.

---

## License

Part of [AntiGem-Skills](../README.md) — licensed under **GPL-3.0** (see [../LICENSE](../LICENSE)).
