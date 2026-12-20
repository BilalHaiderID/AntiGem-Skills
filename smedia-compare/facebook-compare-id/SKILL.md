---
name: facebook-compare-id
description: Compare two Facebook profiles or Pages (`facebook.com/<user>`, `profile.php?id=...`, or `share/...` links) via browser_mcp to test whether they belong to the same person (main vs alt/secondary account). Always asks clarifying questions via ask_question first, collects verified evidence from both accounts (numeric FB ID era, naming/nickname habits, Intro/bio/links, About & privacy signature, Friends/Following overlap, tagged friends & 1-hop area clues, Posts/Reels/audio/captions, comments & reactors, and timestamps), scores similarity out of 100 with a transparent weighted breakdown, and explains reasons for AND against a match while respecting login walls, checkpoints, and CAPTCHAs. Use when the user asks to compare two Facebook IDs/links, check if two Facebook accounts are the same person, or calculate a similarity score on Facebook.
---

# `facebook-compare-id` — Facebook Dual-Profile Similarity & Alt-Account Comparison

Use this skill whenever the user provides **two Facebook accounts** (URLs, share links, or usernames) and asks whether they belong to the **same person**, how similar they are, and for a **similarity score out of 100** with reasons.

## Core Rules (Non-Negotiable)
1. **Ask Questions First:** Skip anything already given in the prompt (e.g., both URLs). Ask ONLY missing preferences in ONE `ask_question` call.
2. **Evidence Only — Never Overclaim:** Distinguish clearly between **direct proof** (mutual tags/comments/reactions, shared personal link/email/phone, identical face/room photos) and **circumstantial clues** (shared city/community, rare naming suffix, similar interests/privacy lock). Never present a circumstantial score as 100% proof. Report missing checks honestly (e.g., private Friends lists or blank screenshots).
3. **Timestamp & DOM Safety:** Strip Facebook's combining grapheme joiners (`\u034f`), preserve `id=` on `profile.php?id=<digits>` URLs when deduplicating, flag any AM/PM duplicate-label mismatch instead of faking exact averages, and filter `[role="dialog"]` away from the Notifications dropdown when reading `"See who reacted to this"` or `"X others"` tag modals.
4. **Strict Anti-CAPTCHA / Checkpoint / Login-Wall Boundary:** NEVER solve, click through, wait out, or bypass any security check, checkpoint, CAPTCHA, or forced login wall. Immediately unlock (`browser_lock(locked=false)`), report what was captured so far, and stop.
5. **Always Unlock When Done:** Call `browser_lock(locked=false)` after scanning.
6. **`browser_eval_js` State Rule:** Use **top-level `await`** and `var` / `window._fbc*` namespaces (no wrapped `(async () => ...)()`).

---

## Step 1: Clarifying Intake (`ask_question`)

Check whether both Facebook links/usernames were given (and if either is already diagnosed in the current chat, reuse verified notes rather than re-scraping unnecessarily!). Ask ONLY what is missing in ONE `ask_question` call:
1. **Comparison Depth:**
   - `Full deep comparison — profiles, About, Following, tagged friends (+1-hop area check), posts, comments & reactors (Recommended)`
   - `Fast profile & timeline comparison only`
2. **Timezone for Activity Dates:**
   - `Both PKT (UTC+5) & UK (GMT/BST) (Recommended)` / `PKT (UTC+5) only` / `UK (GMT/BST) only`
3. **Extra Focus** *(multi-select)*:
   - `1-hop check on tagged friends' locations/About` · `Cross-check with previously scanned IG/TikTok/Snapchat IDs` · `Female-linked / circle overlap`

---

## Step 2: Inspect Account A & Account B (Desktop Mode)

For **each** account (skipping one if already fully scanned in this chat):
1. Open the URL (`browser_open_url`, `mode: "desktop"`) and note the **final resolved username** (e.g., `/share/...` → `/username`). Lock the tab (`browser_lock(locked=true, ...)`).
2. Check security/login walls first. Wait until `document.body.innerText.length > 150`.
3. Extract:
   - **Identity & Numeric ID:** Display name, nickname/other name `(X)`, handle, **numeric FB ID** from `set=ecnf.<digits>` / `set=pb.<digits>` / `profile.php?id=<digits>` (reveals creation era: e.g., `6155...` older 2024 vs `6156...` newer 2024!).
   - **Joined Date, Intro/Bio, External Links** (WhatsApp groups, custom domains, `l.facebook.com/l.php?u=...`), friend/follower count, and `AI content` labels.
   - **Privacy & About Signature:** Check `About` sub-tabs (`work_and_education`, `places`, `contact_and_basic_info`, `family_and_relationships`, `details`, `life_events`), `Check-ins` (`/map`), `Sports`, `TV shows`, `Music`, and `More` tabs. Record **which exact fields are hidden/empty vs public**.
   - **Friends vs Public `Following`:** On `/friends`, capture Friends if public; if hidden (`No friends to show` / omitted), capture public `Following` pages/creators.
   - **Posts, Reels (`/reels_tab`) & Photos (`/photos`):**
     - Remember `[role="article"]` matches **comments**, NOT feed posts!
     - Open key posts and photo viewer pages (`Next photo` arrow) to extract captions, hashtags, audio credits, video specs, reactions, **all tagged accounts** (click `"X others"` modal!), comments, and reactors (`See who reacted to this` — skipping Notifications dialogs!).
     - Note `img` alt-text and take a screenshot on `1–2` representative photos only if rendering cleanly (if screenshot returns blank white, state that visual comparison could not be completed).
4. **1-Hop Area & Circle Verification (When Tagged Friends Exist):**
   - Open `2–4` repeatedly tagged friends' profiles (public Intro/About only!) to confirm city/district (e.g., hometown/district/region) and check whether the *other* target account appears anywhere in their public tags or visible comments.
5. **Unlock the Browser Immediately:** `browser_lock(locked=false)`.

---

## Step 3: Score Similarity Out of 100 (Transparent Weighted Rubric)

Compute every sub-score **strictly from verified evidence** (exact arithmetic must sum to `100`):

| Category | Max Points | How to Score |
|---|---|---|
| **1. Direct Visible Proof / Cross-Links** | **20** | Mutual tags/comments/reactions (`+6–10`), shared personal domain/email/WhatsApp/phone (`+8–12`), confirmed identical face/room photo (`+15–20`). Zero visible links & private lists = `0–3`. |
| **2. Naming / Handle / Alias Pattern** | **18** | Rare shared suffix/prefix (e.g., uppercase suffix, exact numbers, nickname/handle style, keyboard-pattern alt handle). Generic common names = `0–4`. |
| **3. Region, Area & 1-Hop Circle Overlap** | **18** | Same verified city/district/tehsil via About, Check-ins, community pages, or 1-hop tagged friends (`+10–14`); exact same tagged friends/mutuals (`+16–18`). |
| **4. Persona, Bio, Tech/Niche & Interests** | **16** | Matching bio style (e.g., matching motto, tech/hobby keywords), niche posts, shared `Following` pages, Sports/TV/music/language habits. |
| **5. Privacy Signature & Account-Era Pattern** | **14** | Matching locked-down field profile + realistic alt→main numeric ID progression (`6155...` small alias → `6156...` larger real-name account) + consistent posting habits. |
| **6. Content Style, Captions & Activity Timing** | **14** | Shared emoji/caption tone, language/script, audio taste, AI labels, Reel/video editing style, and overlapping verified activity dates/hours. |
| **Total** | **100** | Exact sum of the 6 categories. |

**Verdict Bands:**
- **`85–100`** — Very likely the same person (direct proof / overwhelming overlap)
- **`65–84`** — Strong circumstantial match (plausible alt/older account, **not** conclusively proven)
- **`40–64`** — Moderate overlap (similar circle, region, or interests — could be two different people)
- **`0–39`** — Weak match (likely different people)

---

## Step 4: Present the Comparison Report

1. **Overall Similarity Score (`XX / 100`) & Verdict** (bold, upfront, cautious).
2. **Weighted Score Breakdown Table** (6 categories, exact points, short evidence rationale).
3. **Side-by-Side Evidence Table** (Resolved URL, Numeric FB ID & Joined Era, Name/Nickname, Friends Count, Bio/Intro, External Links, About/Privacy, Following/Interests, Area Clues, Tagged Friends, Content/Reels, Photos/Comments).
4. **Why They Might Be the Same Person vs Why They Might NOT** (separate bullet lists — honest about gaps, private lists, or blank screenshots!).
5. **Fastest Safe Way to Confirm** (e.g., visually compare profile/cover photos, check shared handle/suffix branding on other platforms, or inspect public group/WhatsApp invites voluntarily).
