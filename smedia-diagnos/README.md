# `smedia-diagnos` — Social Media Account Diagnostics

> [← Back to `AntiGem-Skills` root README](../README.md)

A plug-and-play collection of **AntiGem AI agent skills** for structured, evidence-only diagnosis of **Instagram**, **Snapchat**, and **TikTok** profiles using **`browser_mcp`**.

---

## Folder Hierarchy

```text
AntiGem-Skills/
└── smedia-diagnos/                    # You are here
    ├── README.md                      # Suite overview, comparison & install guide
    ├── instagram-dignos-id/
    │   └── SKILL.md                   # 6-step Instagram account, network & likers skill
    ├── snapchat-dignos-id/
    │   └── SKILL.md                   # 4-step Snapchat public profile & Spotlight skill
    └── tiktok-dignos-id/
        └── SKILL.md                   # 4-step TikTok account, reposts & comments skill
```

---

## Included Skills

### 1. [`instagram-dignos-id`](./instagram-dignos-id/SKILL.md)
Structured Instagram account & network diagnosis (`@username` or `instagram.com/<username>`).
- **Workflow (6 steps):**
  1. Clarifying intake (`ask_question`)
  2. Lock tab & extract profile, grid, Reels views & Tagged tab
  3. Batched post/reel modal scan (comments, replies, `Liked by author` hearts, audio & location)
  4. Followers & following modal scan (mutuals & network sample)
  5. Post likers (`liked_by`) scan
  6. Structured analysis & report (themes, filming locations, captions/hashtags/audio/alt-text, editing skill, interactions & PKT/UK upload schedule)

### 2. [`snapchat-dignos-id`](./snapchat-dignos-id/SKILL.md)
Structured Snapchat public profile & Spotlight diagnosis (`@username`, `snapchat.com/@username`, or `snapchat.com/add/<username>`).
- **Workflow (4 steps):**
  1. Clarifying intake (`ask_question`)
  2. Lock tab & extract profile metadata, `ld+json` & Next.js payload (`dateCreated`, `dateModified`, Creator tier vs Regular/Private)
  3. Spotlight pagination, individual video stats (`VideoObject` & `SocialMediaPosting`), comments & creator replies (`View X reply` threads), and active Public Story check
  4. Structured analysis & report (reach + viral-outlier-adjusted baseline, themes, location clues, captions, editing skill & PKT/UK upload schedule)

### 3. [`tiktok-dignos-id`](./tiktok-dignos-id/SKILL.md)
Structured TikTok account & network diagnosis (`@username` or `tiktok.com/@username`).
- **Workflow (4 steps):**
  1. Clarifying intake (`ask_question`)
  2. Lock tab & extract profile, post grid, reposts & follower/following modals
  3. Batched deep comment & creator reply scan (timeout-safe)
  4. Structured analysis & report (themes, filming locations, captions/hashtags/sounds, editing skill, area clues, reposts, overlaps & PKT/UK upload schedule)

---

## Platform Capability Matrix

| Feature | `instagram-dignos-id` | `snapchat-dignos-id` | `tiktok-dignos-id` |
| --- | :---: | :---: | :---: |
| Profile metadata & bio | Yes | Yes (public & basic private fields) | Yes |
| Posts / videos & view counts | Yes (posts + reels) | Yes (Spotlight + active Public Story) | Yes |
| Comments & creator replies | Yes | Yes (public Spotlight only) | Yes |
| `Liked by author` hearts | Yes | — | — |
| Individual post likers (`liked_by`) | Yes | — | No *(not exposed by TikTok)* |
| Reposts tab | — | — | Yes |
| Followers / following sample | Yes *(lazy-loaded)* | — | Yes *(if public)* |
| Content themes & filming locations | Yes | Yes | Yes |
| Captions, hashtags & audio/sound | Yes (+ `img.alt`) | Yes (captions vs AI descriptions) | Yes |
| Editing & production skill rating | Yes | Yes | Yes |
| Upload schedule (PKT & UK time) | Yes | Yes | Yes |

---

## Requirements

- **AntiGem Android IDE** (or compatible agent environment supporting `SKILL.md` skills)
- **Browser Automation MCP (`browser_mcp`)** enabled in AntiGem settings
- For Instagram & TikTok scans, an active browser session opened by the user (and any login/CAPTCHA resolved by the user)

---

## How to Install (Just Paste the Link)

Just send the folder link or any single skill sublink to your **AntiGem AI agent** — the AI will fetch and install it for you automatically.

### Install All 3 Skills
```text
Install all skills from this folder:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-diagnos
```

### Install One Skill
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
