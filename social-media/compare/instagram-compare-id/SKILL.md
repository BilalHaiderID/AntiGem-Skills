---
name: instagram-compare-id
description: Compare two Instagram accounts (`@user1` vs `@user2` or profile URLs) via browser_mcp to test whether they belong to the same person (main vs backup/alt account). Always asks clarifying questions via ask_question first, then extracts verified evidence from both accounts (handle/name/Threads/bio patterns, followers/following/mutuals overlap, post likers `liked_by` overlap, commenters & `Liked by author`/creator-reply overlap, Tagged tab & co-author clues, location tags & hashtags, captions/alt-text/audio reuse, Reels specs & editing skill, and circular mean/median upload schedule in PKT/UK time), scores similarity out of 100 with a transparent weighted breakdown, and explains reasons for AND against a match while respecting checkpoints and rate limits. Use when the user asks to compare two Instagram IDs/links, check if two Instagram accounts are the same person, or calculate a similarity score on Instagram.
---

# `instagram-compare-id` — Instagram Dual-Account Similarity & Alt-Account Comparison

Use this skill whenever the user provides **two Instagram accounts** (`@username` or `instagram.com/<username>`) and asks whether they belong to the **same person**, how similar they are, and for a **similarity score out of 100** with reasons.

## Core Rules (Non-Negotiable)
1. **Ask Questions First:** Skip anything already given (usernames or already-scanned accounts in this chat). Ask ONLY missing preferences in ONE `ask_question` call.
2. **Evidence Only — Never Overclaim:** Clearly distinguish **direct proof** (mutual tags/collabs, shared bio link/email/Threads, confirmed same face/room/voice, backup-account callout) from **circumstantial clues** (shared followers/likers, same city, similar upload times, common audio). Always report sample coverage honestly when Instagram web lazy-loads only part of large lists or restricts Followers.
3. **Strict Anti-CAPTCHA / Checkpoint / Rate-Limit Boundary:** NEVER solve, click through, wait out, or bypass an Instagram challenge (`Confirm it's you`, `unusual activity`, `security code`, `Try again later`, `checkpoint`, `recaptcha`). Immediately unlock (`browser_lock(locked=false)`), report what was captured, and stop.
4. **Always Unlock When Done:** Call `browser_lock(locked=false)` after scanning.
5. **`browser_eval_js` State Rule:** Use **top-level `await`** and `var` / `window._igc*` namespaces (no wrapped `(async () => ...)()`).

---

## Step 1: Clarifying Intake (`ask_question`)

Check whether both handles/URLs are given (reuse verified data if one or both were already diagnosed in this chat!). Ask ONLY missing preferences in ONE `ask_question` call:
1. **Scan Depth:**
   - `Full comparison — profiles, posts/Reels, comments, liked_by, Tagged tab, Followers/Following & video skill (Recommended)`
   - `Fast comparison — profiles, bio, grid, audio/locations & upload schedule only`
2. **Upload Schedule Timezone:**
   - `Both PKT (UTC+5) & UK (GMT/BST) (Recommended)` / `PKT (UTC+5) only` / `UK (GMT/BST) only`
3. **Extra Focus** *(multi-select)*:
   - `Deep liked_by & commenter overlap` · `Visual style, rooms & editing skill` · `Cross-check with previously scanned TikTok/FB/Snapchat IDs`

---

## Step 2: Collect Account A & Account B Signals

For **each** account (batched safely under the `32.0s` `eval_js` limit):
1. Open `https://www.instagram.com/<username>/` (`mode: "desktop"`), lock tab (`browser_lock(locked=true, ...)`), check challenge text first.
2. Capture header (`posts`, `followers`, `following`, `bio`, `category`, Threads/external links, SEO meta cache), privacy state, **Reels tab** exact view counts, and **Tagged tab** posts (check if A tags B or both are tagged by the exact same third party!).
3. **Batched Modal Scan (`6` posts/call, `window._igcA` / `window._igcB`):**
   - Exact UTC `<time datetime>` (outside `/c/`), likes text, `h1` caption, hashtags/`@mentions`, audio (`a[href*="/reels/audio/"]`), location (`a[href*="/explore/locations/"]`), `img.alt` clues, `video.duration` + `videoWidth × videoHeight`.
   - Comments (`a[href*="/c/"]`), `Liked by author` boolean, nested creator replies (`View replies`).
4. **Followers & Following Samples:**
   - Use the **spinner `scrollIntoView({ behavior: 'instant', block: 'end' })`** trick (`1100ms` waits, batches of `14–18` rounds) to load `150–250` rows when large, or 100% when small. Note if restricted (`Only <user> can see all followers`).
5. **Post Likers (`liked_by`) Scan (`7–8` posts/call):**
   - Unique advantage of Instagram! Check **whether Account A likes Account B**, AND **whether the exact same inner-circle accounts like BOTH A and B**!
6. Optional `2–3` representative `browser_computer` screenshots for visual comparison (backdrop, face, editing fonts, watermarks). Note honestly if blank/unavailable.
7. **Unlock Browser Immediately:** `browser_lock(locked=false)`.

---

## Step 3: Score Similarity Out of 100 (Transparent Weighted Rubric)

Use a small Python script to compute exact set intersections (`Followers`, `Following`, `Mutuals`, `Likers`, `Commenters`, `Replied-to`, `Tagged`, `Hashtags`, `Audio`) plus circular mean/median upload hours. Score **strictly from verified evidence** (must sum to `100`):

| Category | Max Points | How to Score |
|---|---|---|
| **1. Direct Cross-Links / Proof** | **20** | Mutual tags/collabs, `"backup"` bio note, shared personal link/email/Threads, A actively commenting/liking most of B, or identical face/room. None = `0–2`. |
| **2. Handle, Display Name, Bio & Emoji Style** | **16** | Shared stem/numbers/suffix (e.g., `name123` vs `name456`, `alias101` vs `alias102`), identical display name/bio emojis/phrasing. |
| **3. `liked_by`, Commenter & Network Overlap** | **20** | **High-signal on IG:** Exact overlap in **`liked_by` supporters**, **commenters**, **creator replies**, **Tagged accounts**, and **Followers/Following/Mutuals** (note sample size!). |
| **4. Location Tags, Hashtags & Area Clues** | **14** | Same `/explore/locations/...` tag, city/village hashtags (e.g., `#cityname`), bio community clues, regional language. |
| **5. Content, Audio, Specs & Editing Skill** | **16** | Matching niche, audio tracks (`Original audio` vs same artists), caption habit (blank/emoji-only vs hooks), resolution/aspect ratio, TikTok watermark/CapCut habit, batch-filming style. |
| **6. Upload Schedule & Timeline Continuity** | **14** | Matching **circular mean / median upload hour** (PKT/UK), same peak windows & quiet hours, or clean old→new posting timeline handoff. |
| **Total** | **100** | Exact sum of the 6 categories. |

**Verdict Bands:**
- **`85–100`** — Very likely the same person
- **`65–84`** — Strong circumstantial match (plausible backup/alt account, **not** conclusively proven)
- **`40–64`** — Moderate overlap (same friend circle or family/region — could be two people)
- **`0–39`** — Weak match (likely different people)

---

## Step 4: Present the Comparison Report

1. **Overall Similarity Score (`XX / 100`) & Verdict** (upfront, honest).
2. **Weighted Score Breakdown Table** (exact points + evidence).
3. **Side-by-Side Evidence Table** (Handle, Display Name, Threads/Links, Counts, Privacy, Coverage, Area Clues, Audio, Caption Style, Video Specs/Skill, Active Date Range, Circular Avg & Median Upload Time).
4. **Exact Overlaps Found** (`liked_by`, Commenters, Creator Replies, Tagged, Followers/Following/Mutuals, Hashtags, Audio — report `0` explicitly when none).
5. **Reasons FOR Same Person vs Reasons AGAINST** (honest caveats about sample caps, common regional circles, and namesake friends).
6. **Fastest Safe Way to Confirm** (compare photos/voice/rooms directly, check bio/Threads links).
