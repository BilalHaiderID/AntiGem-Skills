---
name: tiktok-dignos-id
description: Diagnose a TikTok account, profile network, posts, video content themes, filming locations, captions/hashtags/sounds, video editing & production skill, comments, creator replies, reposts, followers, female interactions, and upload schedule (PKT & UK time) via browser_mcp. Always asks clarifying questions via ask_question first, then extracts verified evidence cleanly while respecting CAPTCHAs and rate limits. Use when the user asks to diagnose/scan/inspect a TikTok username/ID or link, analyse what a creator uploads about, where videos were filmed, captions, video skill, who comments/replies most, female commenters, circle/area links, or upload time averages.
---

# `tiktok-dignos-id` — Structured TikTok Account & Network Diagnosis

Use this skill whenever the user wants a detailed investigation/diagnosis of a TikTok account (`@username` or `tiktok.com/@username`), including what the creator uploads about, where the videos were filmed/taken, captions & sounds analysis, video/editing skill level, commenters, creator replies, female-named interactions, reposts, followers/following, area/network overlaps, and upload time schedule.

## Core Rules (Non-Negotiable)
1. **Ask Questions First:** Before opening pages or scanning, skip anything the user already gave you and ask ONLY missing preferences in ONE `ask_question` call (plus plain-text prompt if the target `@username` is still missing).
2. **Evidence Only:** Never invent counts, handles, display names, quotes, or post links. Distinguish clearly between observed facts and cautious inferences (e.g., unisex names vs female-presenting names). Note explicitly that TikTok does not expose *who* liked individual videos.
3. **Strict Anti-CAPTCHA / Rate-Limit Boundary:** NEVER solve, click through, wait out, or bypass a TikTok CAPTCHA (`Verify to continue`, slider, `Select 2 objects`, `#captcha_container`) or `ERR_HTTP_RESPONSE_CODE_FAILURE`. Immediately unlock the browser (`browser_lock(locked=false)`), report what was captured so far, and ask the user to solve/refresh before resuming.
4. **Always Unlock When Done:** Call `browser_lock(locked=false)` at the end of every run (or immediately on CAPTCHA/block).

---

## Step 1: Clarifying Intake (`ask_question`)

Check what the user already told you. For anything missing, call `ask_question` once with relevant options:
1. **Browser State:** Is the TikTok account already open in the in-app browser (and CAPTCHA solved), or should I open `https://www.tiktok.com/@<username>`?
   - `Tab is already open (Recommended)` / `Open the profile URL for me`
2. **Scan Depth:**
   - `Maximum posts + full comments & creator replies (Recommended)`
   - `Profile, stats, reposts, followers & upload schedule only (fast)`
   - `Focus on specific commenters (female accounts / specific circle)`
3. **Upload Schedule Timezone:**
   - `Both PKT (UTC+5) & UK (GMT/BST) (Recommended)` / `PKT (UTC+5) only` / `UK (GMT/BST) only`
4. **Target Overlap / Special Focus** *(multi-select)*:
   - `Female commenters & followers` · `Video content, locations, captions & editing skill` · `Who the creator replies to` · `Overlap with previously checked accounts` · `Top liked & most viewed posts`

*(If no `@username` or URL was given yet, ask for the username in plain text alongside or right after.)*

---

## Step 2: Lock Tab & Extract Full Profile, Grid, Reposts & Modals

1. Run `browser_list_tabs` to locate the active TikTok tab (or `browser_open_url` to open `https://www.tiktok.com/@<username>`).
2. Lock it: `browser_lock(locked=true, tab_id=..., action_summary="Diagnosing @<username> profile")`.
3. **Important `browser_eval_js` Rule:** Always write **top-level `await`** scripts (never wrap in `(async () => ...)()` because returning a Promise serializes to `{}`).
4. **Scroll Profile Grid & Extract Posts:**
   - Check CAPTCHA first (`/Verify to continue|Drag the slider|Select 2 objects/i` or `[class*="captcha"], #captcha_container`).
   - Scroll `window.scrollTo(0, document.body.scrollHeight)` in a loop (`700–900ms` delay, stop after `4` unchanged rounds, up to `40` rounds) to load all `[data-e2e="user-post-item"]` tiles.
   - Extract `user-title`, `user-subtitle`, `user-bio`, `following-count`, `followers-count`, `likes-count`, `Suggested accounts`, and for each post: `href`, `views`, `pinned`, `img.alt` (captions/hashtags/mentions), and decoded upload timestamp from the 64-bit TikTok video/photo ID:
     ```js
     const m = href.match(/\/(?:video|photo)\/(\d+)/);
     const tsMs = m ? Number(BigInt(m[1]) >> 32n) * 1000 : null;
     ```
5. **Check Tabs & Modals:**
   - **Reposts (`repost-tab`):** Click `"Reposts"`, scroll until stable, collect all reposted URLs (`/@creator/video/...`) to tally favorite reposted accounts.
   - **Liked (`liked-tab`):** Click `"Liked"` and check if private (`"liked videos are private"` / `"currently hidden"`).
   - **Following & Followers:** Click `[data-e2e="following-count"]`, use the topmost modal (`const dlgs = document.querySelectorAll('[role="dialog"]'); const dlg = dlgs[dlgs.length - 1];`), scroll its scrollable container, and record either the loaded users or privacy notice (`"following list is currently hidden"`). Switch to `"Followers"` inside the modal, scroll, and extract loaded follower handles + display names (note if TikTok web only loads a partial ~30 sample or hides them). Close the modal cleanly afterward.

---

## Step 3: Batched Deep Comment & Creator Reply Scan (Timeout-Safe)

`browser_eval_js` times out at **`32.0s`**, and rapid navigation can trigger CAPTCHAs or soft rate limits (`gridCount: 0` / `ERR_HTTP_RESPONSE_CODE_FAILURE`). Always scan in **small batches of `6–8` videos per `eval_js` call**:

1. Ensure the modal is closed, scroll to top on `Videos`, and click the first `[data-e2e="user-post-item"] a[href*="/video/"], a[href*="/photo/"]`. Wait until `[data-e2e="browse-close"]` and `[data-e2e="browse-like-count"]` appear.
2. Store cumulative progress on `window._ttScan = { commenterMap: {}, creatorReplies: [], videoStats: [], seenUrls: [], ended: false, captcha: null }` and advance `6–8` posts per call using `[data-e2e="arrow-right"]`:
   - Poll (`150ms` steps, max `~2.2s`) for `[data-e2e="browse-like-count"]` and either `[data-e2e="comment-level-1"]` or a `0`-comment indicator.
   - **Lazy-Load Wakeup:** If `browse-comment-count !== "0"` and `comment-level-1` count is still `0`, click the `"Comments (X)"` header and set `DivCommentListContainer.scrollTop = 300`, then wait `750ms`.
   - Scroll `[class*="DivCommentListContainer"]` `2–3` times (`220ms` steps) to load additional comments.
   - **Expand Replies Safely:** Query ONLY `[class*="PReplyActionText"]` matching `/^View \d+ repl|^View more repl/i` (up to `5–6` per post), click them, and wait `600ms`. *(Never click outer wrapper `DIV`s twice or you will toggle them closed.)*
   - Extract level-1 comments (`[data-e2e="comment-username-1"]`, `[data-e2e="comment-level-1"]`) and level-2 replies (`[data-e2e="comment-level-2"]`). Trace each reply's parent via `l2.closest('[class*="DivReplyContainer"]')?.parentElement` to capture `(parentUser, parentText)` whenever the reply author matches the target username or `\bCreator\b`.
   - **Extract Video Content, Location, Caption & Skill Signals on Each Post:**
     - Full caption text (`[data-e2e="browse-video-desc"]`), hashtags, `@mentions`, and emojis.
     - Sound / music title & link (`[data-e2e="browse-music"]` — note `Original sound` vs trending song vs regional music).
     - Location / POI anchor (`a[href*="/place/"], [data-e2e="location-tag"], [class*="Location"]`) if shown.
     - Format & video metadata: photo slideshow (`/photo/`) vs video (`/video/`), `video.duration`, `video.videoWidth x video.videoHeight` (aspect/resolution clue), sticker/CapCut/template anchor links (`CapCut`, `Edit`, `Effects`), and `share-count` / `undefined-count` (saves/bookmarks) / `browse-like-count` / `browse-comment-count`.
     - When visually analysing **where** the video was filmed, **what** it is about, and **editing skill**, take selective `browser_computer` screenshots on `3–5` representative posts (e.g., top-viewed, newest, pinned) to inspect framing, lighting, camera stability, cuts/transitions, on-screen text/captions, and visible location clues (landmarks, street signs, vehicles, architecture, flags, terrain).
   - Check CAPTCHA or stalled URL (`not_on_video`) after each step; stop immediately if detected.
3. Close `[data-e2e="browse-close"]` and call `browser_lock(locked=false)` once done.

---

## Step 4: Analyze & Present the Report

*(Tip: When running Python on extracted JSON, write a small script or avoid `\"` backslashes inside `python3 -c '...'` f-strings.)*

Format the final diagnosis clearly with clickable `[id](url)` links:
1. **Profile & Privacy Summary:** Display name, handle, bio, Following / Followers / Likes / Post count, and exact visibility of Following, Followers, Liked, and Reposts.
2. **Video Content, Where Filmed, Captions & Video Skill Analysis:**
   - **What the creator uploads about:** Main content themes/categories (e.g., lifestyle/selfie clips, lip-sync, cricket/sports, travel, friend hangouts, sign-language/deaf community, edits, comedy, devotional, etc.), format mix (`video` vs `photo` slideshow), tone/vibe, and recurring subjects (clearly noting what came from captions/alt-text/screenshots vs cautious inference).
   - **Where the videos appear to be filmed/taken:** Confirmed TikTok location/POI tags first, followed by hashtag/caption place names, regional audio/language clues, and any visible background cues from sampled screenshots (landmarks, signs, plates, buildings, landscape) — explicitly marking `Confirmed tag` vs `Visual/hashtag clue` vs `Unknown`.
   - **Captions, Hashtags, Mentions & Sound Analysis:** Caption style (empty/emoji-only/short/storytelling), language(s), top hashtags grouped by topic & location, `@mentions`, and music/sound patterns (`Original sound` vs regional/trending tracks).
   - **Video Skill & Production Assessment:** Observed editing/creation level (e.g., *Raw casual phone upload* / *Beginner template user* / *Intermediate CapCut/sync editor* / *Advanced storyteller*), evaluating: video duration & pacing, resolution/aspect ratio, CapCut/effect/template usage, framing/lighting/stability (from sampled frames), hook & on-screen text quality, and engagement efficiency (**likes/views %, comments/views %, shares/views %, saves/views %**) with 2–3 concrete strengths and improvement tips.
3. **Area Clues, Reposts & Network Overlaps:** Most-mentioned handles (flag possible backup/alt accounts), top reposted creators, loaded followers, and exact overlaps with any requested accounts.
4. **Top Videos:** Top 10 Most Viewed & Top 10 Most Liked posts (with dates, counts, and links).
5. **Commenters & Female-Linked Activity:** Total scanned posts vs posts with comments loaded, unique commenter count, Top 15–30 commenters, highlighted female-named accounts (with links to every post they commented on), and an explicit list of requested accounts checked (even when `0` matches appeared).
6. **Who the Creator Replied To:** Ranked list of replied-to users with reply counts, exact sample parent comment → creator reply quotes, and clickable video links.
7. **Upload Schedule & Average Time:** Side-by-side 2-hour distribution table in **PKT (`UTC+5`)** and **UK (`Europe/London` GMT/BST)** with date range, average time, median time, peak hours, and zero-post sleep window.
