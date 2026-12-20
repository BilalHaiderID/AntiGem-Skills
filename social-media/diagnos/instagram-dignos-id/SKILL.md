---
name: instagram-dignos-id
description: Diagnose an Instagram account, profile network, posts, reels (view counts), video content themes, filming locations, captions/hashtags/audio/alt-text, video editing & production skill, comments, Liked-by-author hearts, creator replies, post likers (liked_by), followers/following mutuals, female-linked interactions, and upload schedule (PKT & UK time) via browser_mcp. Always asks clarifying questions via ask_question first, then extracts verified evidence cleanly while respecting challenges, checkpoints, and rate limits. Use when the user asks to diagnose/scan/inspect an Instagram username/ID or link, analyse what a creator uploads about, where videos/photos were filmed, captions, video skill, who likes/comments/replies most, female commenters/likers/followers, circle/area links, or upload time averages.
---

# `instagram-dignos-id` — Structured Instagram Account & Network Diagnosis

Use this skill whenever the user wants a detailed investigation/diagnosis of an Instagram account (`@username` or `instagram.com/<username>`), including what the creator uploads about, where videos/photos were filmed/taken, captions & audio analysis, video/editing skill level, posts & reels, commenters, **post likers (`liked_by`)**, creator likes/replies, female-named interactions, followers/following mutuals, location/area clues, and upload time schedule.

## Core Rules (Non-Negotiable)
1. **Ask Questions First:** Before opening pages or scanning, skip anything the user already gave you (e.g., if they already opened the tab or gave the username) and ask ONLY missing preferences in ONE `ask_question` call (plus plain-text prompt if the target `@username` is still missing).
2. **Evidence Only:** Never invent counts, handles, display names, quotes, timestamps, or post links. Distinguish clearly between observed facts and cautious inferences (e.g., unisex/ambiguous aliases vs clearly female-presenting names, or possible backup/alt accounts). Clearly state sample coverage when Instagram web lazy-loads only part of a large Followers/Following list.
3. **Strict Anti-CAPTCHA / Checkpoint / Rate-Limit Boundary:** NEVER solve, click through, wait out, or bypass an Instagram challenge (`Confirm it's you`, `We detected unusual activity`, `Enter the security code`, `Verify you're human`, `Suspicious Login`, `Try again later`, `checkpoint`, `recaptcha`). Immediately unlock the browser (`browser_lock(locked=false)`), report what was captured so far, and ask the user to resolve/refresh before resuming.
4. **Always Unlock When Done:** Call `browser_lock(locked=false)` at the end of every run (or immediately on challenge/block).
5. **`browser_eval_js` State Rule:** `browser_eval_js` uses **top-level `await`** (never wrap in `(async () => ...)()` because returning a Promise serializes to `{}`). Furthermore, **top-level `const`/`let` identifiers persist across calls on the same page** — store reusable helpers and scan state on `window._ig*` and use `var` or unique variable names in follow-up calls to avoid `SyntaxError: Identifier has already been declared`.

---

## Step 1: Clarifying Intake (`ask_question`)

Check `browser_list_tabs` if the user says the tab is already open (to detect the `@username` cleanly without scanning yet). Skip anything already known, and call `ask_question` once with relevant options:
1. **Browser State** *(skip if user already said tab is open)*:
   - `Tab is already open (Recommended)` / `Open the profile URL for me`
2. **Scan Depth:**
   - `Maximum posts/reels + full comments & creator replies (Recommended)`
   - `Profile, stats, bio, highlights, followers/following & upload schedule only (fast)`
   - `Focus on specific commenters (female accounts / specific circle)`
3. **Upload Schedule Timezone:**
   - `Both PKT (UTC+5) & UK (GMT/BST) (Recommended)` / `PKT (UTC+5) only` / `UK (GMT/BST) only`
4. **Target Overlap / Special Focus** *(multi-select)*:
   - `Female commenters & followers` · `Video content, locations, captions & editing skill` · `Who the creator replies to` · `Overlap with previously checked accounts` · `Top liked & most viewed posts/reels`

*(If no `@username` or URL was given yet and none is open in a tab, ask for the username in plain text alongside or right after.)*

---

## Step 2: Lock Tab & Extract Profile, Grid, Reels Views & Tagged Tab

1. Run `browser_list_tabs` to locate the active Instagram tab (or `browser_open_url` to open `https://www.instagram.com/<username>/`).
2. Lock it: `browser_lock(locked=true, tab_id=..., action_summary="Diagnosing @<username> on Instagram")`.
3. **Inspect Header, Privacy & Grid:**
   - Check challenge keywords first.
   - Check login state and whether `This account is private` appears.
   - Capture live `header.innerText`, SEO `meta[name="description"]` (note if cached counts differ slightly from live header counts), external/Threads links, post/follower/following counts, and main grid tiles (`main a[href*="/p/"], main a[href*="/reel/"], main a[href*="/tv/"]`).
   - Scroll the grid gently (`700–900ms`, stop after `4` unchanged rounds) if the account has more than 12–24 posts so all visible posts are collected.
4. **Check Reels Tab (`/<username>/reels/`):**
   - Click the Reels tab to capture exact **view counts** (`a.innerText`) for every reel.
5. **Check Tagged Tab (`/<username>/tagged/`):**
   - Click the Tagged tab to capture any posts where others tagged `@<username>` (or note `No Photos`).
   - Return to the main Posts tab (`/<username>/`).

---

## Step 3: Batched Post/Reel Modal Scan (Comments, Replies, Audio & Location)

`browser_eval_js` times out at **`32.0s`**, so scan in **batches of `6` posts per call**:

1. Click the first `main a[href*="/p/"], main a[href*="/reel/"]` to open `[role="dialog"]`.
2. Store cumulative progress on `window._igScan = { posts: [], seenShortcodes: {}, ended: false, captcha: null }` and advance using `svg[aria-label="Next"]` closest button (waiting for `location.href` to change, then `900ms` settle delay).
3. On each post, extract:
   - **Exact UTC timestamp:** `<time datetime="...">` inside an `<a>` whose `href` does **NOT** contain `/c/`.
   - **Likes text:** `a[href*="/liked_by/"]` text (or regex fallback on dialog text).
   - **Caption:** `h1.innerText` (fallback: first `ul li` containing the target handle without `/c/`).
   - **Audio:** `a[href*="/reels/audio/"]` text & href (`Original audio` vs regional/trending music).
   - **Location tag:** `a[href*="/explore/locations/"]` text & href.
   - **Co-authors / header tagged users:** `header a[href^="/"]` excluding target handle.
   - **Media / Video Content & Editing Skill Signals:** Media type (`Reel`, `Carousel`, `Single Photo`), `img.alt` AI-generated descriptions (captures visual cues like `turban`, `cricket`, `outdoors`, `beard`, `text`), `video.duration`, `video.videoWidth x video.videoHeight` (aspect/resolution clue), hashtags/`@mentions` inside caption, and filter/template/CapCut mentions. When visually analysing **where** the video/photo was taken, **what** it is about, and **editing skill**, take selective `browser_computer` screenshots on `3–5` representative posts/reels (e.g., top-viewed, top-liked, newest, location-tagged) to inspect framing, lighting, camera stability, cuts/transitions, on-screen text/captions, and visible location clues (landmarks, street signs, vehicles, architecture, flags, terrain).
   - **Comments (safe expansion):**
     - Scroll any overflowing `ul, div` inside `[role="dialog"]` (`clientHeight > 120`).
     - Click `svg[aria-label="Load more comments"]` up to `3` times.
     - Click buttons matching `/^(View replies|View all \d+ replies|View \d+ more repl)/i` (`450ms` wait, up to `10` per post, second pass up to `6`).
     - Collect each unique `a[href*="/c/"]` inside its `<li>`: handle, cleaned text, ISO timestamp, comment likes count, **`svg[aria-label="Liked by author"]` boolean**, `isReply` (nested inside a parent comment `<li>`), `parentUser`, and `@mentions`.
4. Check challenge text on every post; stop immediately if triggered.
5. Close `[role="dialog"]` via `svg[aria-label="Close"]` after dumping `window._igScan.posts`.

---

## Step 4: Followers & Following Modal Scan (Mutuals & Network Sample)

1. Click the `followers` link inside `header` (`[role="dialog"]` opens).
2. **Important Viewport Scroll Trick:** In tall desktop/WebView viewports, inner `overflow-y: auto` containers may report `scrollHeight === clientHeight`. To reliably trigger Instagram's IntersectionObserver lazy loader, scroll the **loading spinner** (`[role="progressbar"], svg[aria-label="Loading..."]`) into view (`scrollIntoView({ behavior: 'instant', block: 'end' })`) — falling back to the last user `<a>` row — with **`1100ms`** waits per step in batches of `14–18` rounds.
3. Capture `{ handle, displayName }` into `window._igFollowers` (stop on challenge or `4` unchanged rounds; for large accounts, stop around `150–250` unless the user explicitly asks to keep going).
4. Dump and close the modal, then repeat for `following` into `window._igFollowing`.
5. Compute **Mutuals** (`FLWR ∩ FLWG` within the loaded samples) to highlight real two-way connections.

---

## Step 5: Post Likers (`liked_by`) Scan — Crucial for Female-Interaction Audits

Unlike TikTok, **Instagram exposes who liked individual posts** via `a[href*="/liked_by/"]`!
1. Especially when the user focuses on female interactions or top supporters (and for accounts with manageable post/like counts), open posts in **batches of `7–8` shortcodes per `eval_js` call**:
   - Click `main a[href*="/<shortcode>/"]` → wait `1100ms` → click `[role="dialog"] a[href*="/liked_by/"]` → wait `1200ms`.
   - Read the topmost `[role="dialog"]` (`dlgs[dlgs.length - 1]`) for `{ handle, displayName }` rows into `window._igLikes[shortcode]`.
   - Close the inner likes modal (`350ms`), then close the post modal (`450ms`).
   - Stop immediately on any challenge text.
2. Dump `window._igLikes` and **unlock the browser immediately** (`browser_lock(locked=false)`).

---

## Step 6: Analyze & Present the Report

Write a small Python analysis script (avoid `\"` backslashes inside single-quoted `python3 -c '...'` f-strings) to verify every count mathematically from the saved JSON outputs:

1. **Profile & Visibility Summary:** Display name, handle, Threads/external links, bio, live vs cached follower/following counts, post/reel counts, total & avg likes, privacy, tagged posts count, and exact sample coverage (`likers`, `followers`, `following`, `mutuals`).
2. **Video & Post Content, Where Filmed, Captions & Video Skill Analysis:**
   - **What the creator uploads about:** Main content themes/categories (e.g., portraits/selfies, cricket/sports, travel, friend hangouts, sign-language/deaf community, edits, reels vs carousels vs photos), tone/vibe, and recurring subjects (explicitly noting what came from captions/alt-text/screenshots vs cautious inference).
   - **Where the videos/photos appear to be filmed/taken:** Confirmed Instagram location tags (`/explore/locations/...`) first, followed by hashtag/caption place names (e.g., `#chaksawari`), regional audio/language clues, and visible background cues from sampled screenshots (landmarks, signs, plates, buildings, landscape) — explicitly marking `Confirmed tag` vs `Visual/hashtag clue` vs `Unknown`.
   - **Captions, Hashtags, Mentions & Audio Analysis:** Caption style (empty/emoji-only/short/storytelling), language(s), top hashtags grouped by topic & location, `@mentions`/tags, alt-text visual clues, and reel audio patterns (`Original audio` vs regional/trending tracks).
   - **Video Skill & Production Assessment:** Observed editing/creation level (e.g., *Raw casual phone upload* / *Beginner template user* / *Intermediate CapCut/sync editor* / *Advanced storyteller*), evaluating: video duration & pacing, resolution/aspect ratio, format mix (Reels vs Carousel vs Photo), framing/lighting/stability (from sampled frames), hook & on-screen text/caption quality, and engagement efficiency (**likes/views %**, **comments/views %**, **avg likes per post/reel**) with 2–3 concrete strengths and improvement tips.
3. **Area Clues, Possible Alt Accounts & Network:** Location/bio/community clues, possible backup/namesake accounts (flagged cautiously), and local/core circle handles.
4. **Top Posts & Reels:** Top 10 Most Liked posts & Reels ranked by exact view count (with PKT/UK timestamps, likes, comments, and clickable URLs).
5. **Female-Linked Activity (Commenters, Likers, Mutuals, Followers & Following):**
   - Clearly separate **0 / N female-named commenters**, **female-named likers** (with exact count & clickable links to every liked post, plus timeline patterns), **female-named mutuals (`FLWR + FLWG`)**, **followers only**, and **following only**.
   - Separate clearly female-presenting names from unisex/ambiguous aliases.
6. **All Commenters, Top Likers & Creator Replies:** Total comments vs posts with comments, `Liked by author` heart count (`X / Y`), ranked commenters with sample comment text, written creator replies (or explicit note if `0`), and top overall likers.
7. **Upload Schedule & Average Time:** 2-hour distribution table in the requested timezone (**PKT `UTC+5`**, **UK `Europe/London` GMT/BST**, or both side-by-side) with date range, **circular average time**, linear mean, median time, peak hours, and zero-post quiet window.
