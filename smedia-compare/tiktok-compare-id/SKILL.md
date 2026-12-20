---
name: tiktok-compare-id
description: Compare two TikTok accounts (`@user1` vs `@user2` or share links) via browser_mcp to test whether they belong to the same person (main vs backup/alt account). Always asks clarifying questions via ask_question first, then collects verified evidence from both accounts (handle/display-name/bio patterns, loaded followers/following overlap, Reposts overlap, commenters & creator-reply overlap, hashtags/@mentions, location/POI & visual cues, sounds/Original sound reuse, video editing skill/CapCut/aspect ratio, and 64-bit video ID upload schedule alignment in PKT/UK time), scores similarity out of 100 with a transparent weighted breakdown, and explains reasons for AND against a match while respecting CAPTCHAs and rate limits. Use when the user asks to compare two TikTok IDs/links, check if two TikTok accounts are the same person, or calculate a similarity score on TikTok.
---

# `tiktok-compare-id` — TikTok Dual-Account Similarity & Alt-Account Comparison

Use this skill whenever the user provides **two TikTok accounts** (`@username` or TikTok profile/share links) and asks whether they belong to the **same person**, how similar they are, and for a **similarity score out of 100** with reasons.

## Core Rules (Non-Negotiable)
1. **Ask Questions First:** Skip anything already given (handles, links, or already-scanned accounts). Ask ONLY missing preferences in ONE `ask_question` call.
2. **Evidence Only — Never Overclaim:** Distinguish **direct proof** (shared personal contact/link, cross-tagging `"backup ID"`, mutual replies, confirmed same voice/face/room) from **circumstantial clues** (same hashtags, same city, similar upload times, common trending sounds). Note explicitly that TikTok hides *who* liked individual videos and may only expose partial/hidden Following & Followers lists.
3. **Strict Anti-CAPTCHA / Rate-Limit Boundary:** NEVER solve, click through, wait out, or bypass any TikTok CAPTCHA (`Verify to continue`, slider, `Select 2 objects`, `#captcha_container`) or `ERR_HTTP_RESPONSE_CODE_FAILURE`. Immediately unlock (`browser_lock(locked=false)`), report what was captured so far, and stop.
4. **Always Unlock When Done:** Call `browser_lock(locked=false)` once done.
5. **`browser_eval_js` State Rule:** Use **top-level `await`** and `var` / `window._ttc*` namespaces (no wrapped `(async () => ...)()`).

---

## Step 1: Clarifying Intake (`ask_question`)

Check whether both handles/URLs are provided (reuse verified findings if either account was already scanned in this chat). Ask ONLY missing preferences in ONE `ask_question` call:
1. **Scan Depth:**
   - `Full comparison — profile, grid, Reposts, Following/Followers, batched comments/replies & video skill (Recommended)`
   - `Fast comparison — profile, bio, hashtags, Reposts, sounds & upload schedule only`
2. **Upload Schedule Timezone:**
   - `Both PKT (UTC+5) & UK (GMT/BST) (Recommended)` / `PKT (UTC+5) only` / `UK (GMT/BST) only`
3. **Extra Focus** *(multi-select)*:
   - `Check if Account A mentions/reposts Account B` · `Visual framing, room & editing skill match` · `Cross-check with previously scanned IG/FB/Snapchat IDs`

---

## Step 2: Extract Account A & Account B Signals

For **each** account (batched safely to avoid the `32.0s` `eval_js` timeout):
1. Open `https://www.tiktok.com/@<username>` (`browser_open_url`), lock tab (`browser_lock(locked=true, ...)`), and check CAPTCHA first.
2. Scroll `[data-e2e="user-post-item"]` tiles (`700–900ms`, stop after `4` unchanged rounds) and extract:
   - `user-title`, `user-subtitle`, `user-bio`, `following-count`, `followers-count`, `likes-count`, `Suggested accounts`, and bio external links/social tags.
   - Per post: `href`, `views`, `pinned`, `img.alt` (captions/hashtags/`@mentions`), format (`video` vs `photo`), and **64-bit upload timestamp**:
     ```js
     const m = href.match(/\/(?:video|photo)\/(\d+)/);
     const tsMs = m ? Number(BigInt(m[1]) >> 32n) * 1000 : null;
     ```
3. **Tabs & Modals:**
   - **Reposts (`repost-tab`):** Collect reposted creators (`/@creator/...`) — check if Account A & B repost each other OR the exact same niche creators!
   - **Liked (`liked-tab`):** Check if public or private.
   - **Following & Followers:** Record privacy notices or collect loaded handles/display names (note partial web samples clearly).
4. **Batched Video Details, Comments & Replies (`6–8` videos/call):**
   - Advance via `[data-e2e="arrow-right"]` storing results on `window._ttcA` / `window._ttcB`.
   - Extract full caption (`[data-e2e="browse-video-desc"]`), hashtags, `@mentions`, sound/music (`[data-e2e="browse-music"]`), POI/location anchor, `video.duration`, `videoWidth × videoHeight`, CapCut/effect/template links, and engagement ratios.
   - Expand ONLY `[class*="PReplyActionText"]` matching `/^View \d+ repl|^View more repl/i`; capture commenters + parent→creator replies (check whether Account A & B reply to the **same users** or use the **exact same reply tone/emojis**!).
   - Optionally take `2–3` representative `browser_computer` screenshots per account to compare room/background, lighting, text font/color overlay style, and face/person (note honestly if screenshots are blank or unavailable).
5. **Unlock Browser Immediately:** `browser_lock(locked=false)`.

---

## Step 3: Score Similarity Out of 100 (Transparent Weighted Rubric)

Run a small Python script to verify exact overlaps (reposts, hashtags, `@mentions`, sounds, commenters, replied-to users, followers) and circular mean/median upload hours in the requested timezone. Score **strictly from verified evidence** (must sum to `100`):

| Category | Max Points | How to Score |
|---|---|---|
| **1. Direct Cross-Links / Proof** | **20** | Mutual `@mentions`, `"backup"` bio note, reposting each other, shared personal phone/email/IG/Snap link, or confirmed identical face/room/voice. None = `0–2`. |
| **2. Handle, Display Name, Bio & Emoji Style** | **16** | Shared stem/numbers/suffix (e.g., `alias101` vs `alias102`), identical bio phrasing/flags/emojis, nickname pattern. |
| **3. Network, Reposts & Commenter Overlap** | **18** | Exact overlap in loaded followers/following, **reposted creators**, **repeat commenters**, and **who the creator replies to** (stronger than generic followers!). |
| **4. Location, Hashtags & Community Clues** | **16** | Same POI/location tag, city/village hashtags, regional language/script, niche community markers (e.g., sports, language, local community). |
| **5. Video Style, Sounds & Editing Skill** | **16** | Same `Original sound` / niche songs, identical CapCut templates, font/caption style, resolution/aspect ratio, camera angle, lighting & engagement pattern. |
| **6. Upload Schedule & Activity Rhythm** | **14** | Matching **circular mean / median upload hour** (PKT/UK), same peak windows & zero-post sleep hours, complementary active dates (e.g., old account stops right when new starts!). |
| **Total** | **100** | Exact sum of the 6 categories. |

**Verdict Bands:**
- **`85–100`** — Very likely the same person
- **`65–84`** — Strong circumstantial match (plausible backup/alt account, **not** conclusively proven)
- **`40–64`** — Moderate overlap (same city/circle/niche — could be friends or relatives)
- **`0–39`** — Weak match (likely different people)

---

## Step 4: Present the Comparison Report

1. **Overall Similarity Score (`XX / 100`) & Verdict** (upfront, honest).
2. **Weighted Score Breakdown Table** (exact points + evidence).
3. **Side-by-Side Evidence Table** (Handles, Names, Bio/Links, Stats, Privacy, Top Hashtags, Top Reposts, Sounds, Video Specs/Skill, Active Date Range, Circular Avg & Median Upload Time).
4. **Exact Overlaps Found** (shared followers/following, reposted creators, commenters, replied-to users, hashtags, sounds — state `0` explicitly when empty).
5. **Reasons FOR Same Person vs Reasons AGAINST** (honest caveats on partial TikTok web lists, hidden likes, and coincidences).
6. **Fastest Safe Way to Confirm** (compare voice/face/room directly on top pinned clips, check linked IG/YouTube in bio).
