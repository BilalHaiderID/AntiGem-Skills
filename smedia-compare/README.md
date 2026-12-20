# `smedia-compare` — Social Media Dual-Account Similarity Comparison

> [← Back to `AntiGem-Skills` root README](../README.md)

A plug-and-play collection of **AntiGem AI agent skills** for comparing **two accounts on the same platform** (**Facebook**, **Instagram**, **Snapchat**, or **TikTok**) using **`browser_mcp`** to estimate whether they may belong to the same person (e.g., main vs backup/alt account) with a transparent **`0–100` similarity score**.

---

## Folder Hierarchy

```text
AntiGem-Skills/
└── smedia-compare/                    # You are here
    ├── README.md                      # Suite overview, scoring rubric & install guide
    ├── facebook-compare-id/
    │   └── SKILL.md                   # 4-step Facebook dual-profile similarity skill
    ├── instagram-compare-id/
    │   └── SKILL.md                   # 4-step Instagram dual-account similarity skill
    ├── snapchat-compare-id/
    │   └── SKILL.md                   # 4-step Snapchat dual-account similarity skill
    └── tiktok-compare-id/
        └── SKILL.md                   # 4-step TikTok dual-account similarity skill
```

---

## Included Skills

### 1. [`facebook-compare-id`](./facebook-compare-id/SKILL.md)
Compare two Facebook profiles or Pages (`facebook.com/<user>`, `profile.php?id=...`, or `share/...` links).
- **Workflow (4 steps):**
  1. Clarifying intake (`ask_question`)
  2. Inspect Account A & Account B in desktop mode (resolved URL, numeric FB ID era, Intro/bio/links, About & privacy signature, Friends vs public `Following`, posts/Reels/photos, `"X others"` tag modals, comments, reactors & optional 1-hop tagged-friend area checks)
  3. Score similarity out of 100 using the 6-category weighted rubric
  4. Present comparison report (score, breakdown, side-by-side table, reasons FOR & AGAINST, safe confirmation steps)

### 2. [`instagram-compare-id`](./instagram-compare-id/SKILL.md)
Compare two Instagram accounts (`@user1` vs `@user2` or profile URLs).
- **Workflow (4 steps):**
  1. Clarifying intake (`ask_question`)
  2. Collect Account A & Account B signals (header/bio/Threads, Reels views, Tagged tab, batched posts/comments/`Liked by author`, lazy-loaded Followers/Following samples & **`liked_by` post likers**)
  3. Compute exact set intersections & circular mean/median upload hours (PKT/UK) and score out of 100
  4. Present comparison report (score, breakdown, side-by-side table, exact overlaps, reasons FOR & AGAINST, safe confirmation steps)

### 3. [`snapchat-compare-id`](./snapchat-compare-id/SKILL.md)
Compare two public Snapchat accounts or share links (`snapchat.com/@user` or `/add/user`).
- **Workflow (4 steps):**
  1. Clarifying intake (`ask_question`)
  2. Extract public metadata from both accounts (`ProfilePage` JSON-LD, `__next_f` payload, `dateCreated`/`dateModified`, `bitmojiAvatarId`, `activeStory`, `VideoObject` Spotlights, raw creator `caption` vs AI descriptions, plus two-pass `fetch()` + reply expansion for `replyPosterId` comments)
  3. Compute exact `replyPosterId`/hashtag overlaps & circular upload rhythm and score out of 100
  4. Present comparison report (explicitly flagging private/regular account limits and AI-metadata caveats)

### 4. [`tiktok-compare-id`](./tiktok-compare-id/SKILL.md)
Compare two TikTok accounts (`@user1` vs `@user2` or profile/share links).
- **Workflow (4 steps):**
  1. Clarifying intake (`ask_question`)
  2. Extract Account A & Account B signals (profile, tile grid with 64-bit video ID timestamps, Reposts tab, Liked visibility, Following/Followers, batched captions/hashtags/sounds/POI/video specs & comment replies)
  3. Compute exact overlaps & circular mean/median upload hours (PKT/UK) and score out of 100
  4. Present comparison report (score, breakdown, side-by-side table, exact overlaps, reasons FOR & AGAINST, safe confirmation steps)

---

## Similarity Scoring & Verdict Bands

Every skill calculates an exact **100-point** transparent score summed across 6 evidence-backed categories:

| Category | Facebook | Instagram | Snapchat | TikTok |
| --- | :---: | :---: | :---: | :---: |
| Direct cross-links / proof | 20 | 20 | 20 | 20 |
| Handle / name / alias / bio style | 18 | 16 | 18 | 16 |
| Network / interactions overlap | 18 *(area & 1-hop circle)* | 20 *(`liked_by`, comments, network)* | 18 *(`replyPosterId` & replies)* | 18 *(network, reposts, comments)* |
| Location / community clues | *(merged above)* | 14 | 14 | 16 |
| Persona / content / editing style | 16 *(persona & interests)* | 16 | 16 | 16 |
| Account era / privacy / schedule | 14 *(privacy & era)* + 14 *(style & timing)* | 14 | 14 | 14 |
| **Total** | **100** | **100** | **100** | **100** |

**Verdict Bands (All 4 Skills):**
- **`85–100`** — Very likely the same person (direct proof / overwhelming overlap)
- **`65–84`** — Strong circumstantial match (plausible backup/alt account, **not** conclusively proven)
- **`40–64`** — Moderate overlap (similar circle, region, or style — could be two different people)
- **`0–39`** — Weak match (likely different people — or insufficient public data on Snapchat)

---

## Platform Signal Matrix

| Signal | `facebook-compare-id` | `instagram-compare-id` | `snapchat-compare-id` | `tiktok-compare-id` |
| --- | :---: | :---: | :---: | :---: |
| Account creation / era clue | Numeric FB ID (`set=ecnf`/`pb`/`profile.php`) | Timeline continuity | `dateCreated` / `dateModified` | 64-bit video ID timestamps |
| Individual post likers / reactors | Yes (`See who reacted to this`) | Yes (`liked_by`) | No *(hidden on web)* | No *(hidden on TikTok)* |
| Comments & creator replies | Yes | Yes (+ `Liked by author`) | Yes (`replyPosterId`, public Spotlight) | Yes |
| Tags / 1-hop circle check | Yes (`"X others"` + 1-hop) | Tagged tab & co-authors | — | `@mentions` & Reposts |
| Followers / Following overlap | Friends or public `Following` | Lazy-loaded samples | No *(hidden on web)* | Public lists if exposed |
| Upload schedule (PKT & UK) | Verified dates *(flags `\u034f`/AM-PM)* | Circular mean/median | Circular mean/median | Circular mean/median |
| Special caveat | Skips Notifications dialogs | Discloses lazy-load caps | Separates raw captions vs AI SEO text | Discloses partial web lists |

---

## Requirements

- **AntiGem Android IDE** (or compatible agent environment supporting `SKILL.md` skills)
- **Browser Automation MCP (`browser_mcp`)** enabled in AntiGem settings
- For Facebook, Instagram & TikTok scans, an active browser session opened by the user (with any login/CAPTCHA/checkpoint resolved by the user)

---

## How to Install (Just Paste the Link)

Just send the folder link or any single skill sublink to your **AntiGem AI agent** — the AI will fetch and install it for you automatically.

### Install All 4 Skills
```text
Install all skills from this folder:
https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-compare
```

### Install One Skill
- **Facebook:**
  ```text
  Install this skill:
  https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-compare/facebook-compare-id
  ```
- **Instagram:**
  ```text
  Install this skill:
  https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-compare/instagram-compare-id
  ```
- **Snapchat:**
  ```text
  Install this skill:
  https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-compare/snapchat-compare-id
  ```
- **TikTok:**
  ```text
  Install this skill:
  https://github.com/BilalHaiderID/AntiGem-Skills/tree/main/smedia-compare/tiktok-compare-id
  ```

> Start a new chat (or reload skills) in AntiGem after installation so the agent picks up the new `SKILL.md` files.

---

## Example Prompts

- *"Compare these two Facebook links and score similarity out of 100: `<url1>` vs `<url2>`."*
- *"Are `@user1` and `@user2` the same person on Instagram? Check `liked_by`, comments, and upload times."*
- *"Compare `https://www.snapchat.com/@user1` and `https://www.snapchat.com/@user2` using public Spotlights and metadata."*
- *"Compare `@user1` vs `@user2` on TikTok — check Reposts, sounds, comments, and PKT/UK schedule."*

---

## Core Safety Rules (All Skills)

1. **Ask First:** Reuses already-provided links/notes and asks only missing preferences via `ask_question`.
2. **Evidence Only — Never Overclaim:** Separates direct proof from circumstantial clues, shows exact arithmetic, lists reasons **for and against** a match, and never presents a circumstantial score as 100% proof.
3. **Strict Anti-CAPTCHA / Checkpoint / Privacy Boundary:** Immediately stops and unlocks the browser (`browser_lock(locked=false)`) on any CAPTCHA, verification challenge, checkpoint, login wall, or rate limit. Never recommends third-party "private viewer" scams.
4. **Always Unlocks:** Releases the browser tab lock when scanning finishes or halts.

---

## License

Part of [AntiGem-Skills](../README.md) — licensed under **GPL-3.0** (see [../LICENSE](../LICENSE)).
