---
name: facebook-dignos-id
description: Diagnose a Facebook profile or Page (`facebook.com/<username>` or `profile.php?id=...` or share link) via browser_mcp. Always asks clarifying questions via ask_question first, then extracts verified profile metadata (Intro/bio, website, friends count, About sub-tabs, Sports/TV interests), Check-ins (`/map`), Friends/Following lists, Posts & Reels (views, reactions, shares, audio, captions, video specs), comments & creator replies, reactors (`See who reacted to this`), female-linked interactions, content themes, area/location clues, video skill, and activity timestamps (PKT & UK time) while respecting login walls, checkpoints, and CAPTCHAs. Use when the user asks to diagnose/scan/inspect a Facebook username/ID or link, check posts/reels/comments/reactions, female commenters or reactors, area/circle overlaps, or video/editing skill.
---

# `facebook-dignos-id` — Structured Facebook Profile & Network Diagnosis

Use this skill whenever the user wants a detailed investigation/diagnosis of a Facebook profile or Page (`facebook.com/<username>`, `profile.php?id=<id>`, or `mibextid=...` share link), including Intro/About/Check-ins, Friends vs public `Following` interests, posts & Reels, comments & creator replies, **post reactors (`See who reacted to this`)**, female-named interactions, **what the creator posts about**, **where posts/videos were filmed or tagged**, **captions/audio**, **video skill**, and **activity timestamps**.

## Core Rules (Non-Negotiable)
1. **Ask Questions First:** Before opening pages or scanning, skip anything the user already told you (e.g., if they already shared the URL or opened the tab) and ask ONLY missing preferences in ONE `ask_question` call (plus plain-text prompt if the target profile link/ID is still missing).
2. **Evidence Only:** Never invent counts, names, quotes, timestamps, locations, or links. Clearly distinguish observed facts from cautious inferences (e.g., unisex/ambiguous names vs clearly female-presenting names, **brand/e-commerce pages vs personal female accounts**, and possible backup/alt accounts).
3. **Timestamp Integrity Warning:** Facebook obfuscates visible post timestamps using Unicode combining grapheme joiners (`\u034f`) and sometimes renders a **12-hour AM/PM mismatch** between duplicate accessibility labels on the same comment. **Always strip `\u034f`**, cross-check raw comment timestamps, and **explicitly flag any AM/PM discrepancy** instead of fabricating an exact average upload hour.
4. **Strict Anti-CAPTCHA / Checkpoint / Login-Wall Boundary:** NEVER solve, click through, wait out, or bypass any Facebook security check (`/security check|verify you are human|captcha|recaptcha|enter the characters|checkpoint|account locked|unusual activity/i`) or forced login wall (`/Log in to Facebook|You must log in to continue/i`). Immediately unlock (`browser_lock(locked=false)`), report what was captured so far, and ask the user to log in / resolve the check before resuming.
5. **Always Unlock When Done:** Call `browser_lock(locked=false)` at the end of every run (or immediately on block/checkpoint).
6. **`browser_eval_js` State Rule:** Always use **top-level `await`** (never wrap in `(async () => ...)()` because returning a Promise serializes to `{}`). Top-level `const`/`let` persist across calls on the same tab — store reusable helpers and scan state on `window._fb*` and use `var` or unique variable names to avoid `SyntaxError: Identifier has already been declared`.

---

## Step 1: Clarifying Intake (`ask_question`)

Check `browser_list_tabs` if the user says the tab is already open. Skip anything already known and call `ask_question` once with relevant options:
1. **Browser State** *(skip if user already provided the URL or said tab is open)*:
   - `Open the Facebook link for me (Recommended)` / `Tab is already open`
2. **Scan Depth:**
   - `Full public scan — profile, About/location, posts/reels, comments, reactions & video skill (Recommended)`
   - `Profile info, bio, friends/following & recent posts only (fast)`
   - `Focus on specific commenters (female accounts / specific circle)`
3. **Timezone for Timestamps / Schedule:**
   - `Both PKT (UTC+5) & UK (GMT/BST) (Recommended)` / `PKT (UTC+5) only` / `UK (GMT/BST) only`
4. **Target Overlap / Special Focus** *(multi-select)*:
   - `Female commenters, reactors & friends/followers` · `Video content, locations, captions & editing skill` · `Overlap with previously checked accounts` · `Who the creator replies to`

---

## Step 2: Lock Tab, Profile Overview, About, Friends/Following, Reels & Check-ins

1. Open the target URL in **desktop mode** (`browser_open_url`), or reuse the existing tab from `browser_list_tabs`. *(Facebook often returns `still loading after 10 s` — wait until `document.body.innerText.length > 150`.)*
2. Lock it: `browser_lock(locked=true, tab_id=..., action_summary="Diagnosing Facebook profile")`.
3. **Check Security / Login State First:**
   - Detect checkpoint/CAPTCHA keywords and check login state (`!document.querySelector('input[name="email"][type="text"]') && !/\/login/i.test(location.href)`).
   - Extract display name, friend/follower count, Intro/bio, external website (`l.facebook.com/l.php?u=...`), and profile tabs (`Posts`, `About`, `Friends`, `Photos`, `Reels`, `Check-ins`).
4. **Inspect Sub-Tabs Cleanly:**
   - **About (`/about`):** Visit `about_overview`, `about_work_and_education`, `about_places`, `about_contact_and_basic_info`, `about_family_and_relationships`, `about_details`, and `about_life_events`. Also note visible **Sports Teams / Athletes** and **TV Shows** blocks.
   - **Friends & Following (`/friends`):** Record whether the Friends list is public or hidden. **If Friends is hidden, Facebook shows the public `Following` tab** — collect those Pages, creators, and accounts because they reveal real interests, niche, and regional links.
   - **Reels (`/reels_tab`):** Capture every visible `/reel/<id>/` link and its **view count** text.
   - **Check-ins (`/map`):** Capture tagged places (or confirm `No places to show`).

---

## Step 3: Timeline Posts, Direct Reel Inspection, Comments & Reactors

Important modern Facebook DOM rules:
- **Feed posts are NOT `[role="article"]`** — `[role="article"]` matches **comments**! Find posts via `a[href*="/posts/"], a[href*="/permalink/"], a[href*="/reel/"], a[href*="/videos/"], a[href*="fbid="], a[href*="story_fbid"]`.
- **Always normalize profile URLs safely** so different users on `profile.php?id=...` are NEVER merged:
  ```js
  const normFbUrl = (h) => {
    if (!h) return '';
    const m = h.match(/profile\.php\?id=(\d+)/);
    if (m) return 'https://www.facebook.com/profile.php?id=' + m[1];
    return h.split('?')[0];
  };
  ```
- **Strip `\u034f`** from all extracted text (`.replace(/\u034f/g, '')`).

### A. Timeline Scroll (Posts Overview)
1. Return to the main profile URL (`/username/`), wait for hydration (`Intro` visible), and scroll gently (`1300ms` delay, stop after `3–4` unchanged `body.innerText.length` rounds).
2. Capture unique post URLs (`/posts/pfbid...`, `/photo/?fbid=...`, `/reel/...`), reaction/comment/share counts, tagged people (`is with ...`), shared-post sources (e.g., local community pages!), and captions/translations. *(If scrolling back to Posts shows a stub `body.innerText.length < 1500`, open high-value post/photo URLs directly.)*

### B. Direct Post & Reel Inspection (Comments, Replies & Video Skill)
1. **Reels (`https://www.facebook.com/reel/<id>/`):**
   - Extract exact caption (click `See more` if truncated), audio/music credit, reactions/comments/shares (`aria-label`), `<video>` metadata (`duration`, `videoWidth × videoHeight`), and optionally take a `browser_computer` screenshot for visual framing/location/editing cues.
2. **High-Value Posts & Photos (`/posts/pfbid...`, `/photo/?fbid=...`):**
   - Open directly in **small steps** (`1500ms` settle).
   - Expand comments/replies safely by clicking buttons matching `/^View (more|\d+ more|\d+) comment|^View all \d+ comment|^View \d+ repl|replied/i` (`600ms` delay, up to `6` per post).
   - Extract each `[role="article"]` comment: author name, normalized URL (`normFbUrl`), comment text (cleaned of `\u034f`), reaction count, and exact date/time string (noting any duplicate AM/PM mismatch).
   - Flag any written replies by the **target profile owner** vs tagged friends.
3. **Reactors Modal (`See who reacted to this`) — Filter Correctly!**
   - Click `[aria-label="See who reacted to this"], [aria-label*="see who reacted"]` and wait `1500–1800ms`.
   - **CRITICAL:** Do NOT blindly grab the last `[role="dialog"]` (you may accidentally read the **Notifications** dropdown!). Find the dialog whose text contains reaction tabs (`All` + `Like`/`Love`/`Care`/`Haha` and NOT `Notifications` / `Unread` / `See all`).
   - Collect `{ name, href: normFbUrl(...) }` skipping buttons (`Add friend`, `Message`) and system links (`/reactions/`, `/notifications/`, `/friends/center/`). Close the modal (`[aria-label="Close"]`) cleanly.
4. **Unlock the Browser Immediately:** Call `browser_lock(locked=false)` once extraction completes.

---

## Step 4: Analyze & Present the Report

Format the final diagnosis clearly with clickable `[label](url)` links:
1. **Profile & Visibility Summary:** Display name, handle/link, Intro/bio, website, friend count, About visibility (Work/Education/Places/Family/Contact), Check-ins count, Reels count, Sports/TV interests, and exact Friends vs `Following` visibility.
2. **Content Themes, Area/Location Clues, Captions & Video/Reel Skill:**
   - **What the creator posts & shares about:** Themes across timeline posts, shared posts, tagged posts, Reels, and public `Following` interests.
   - **Where posts/videos appear to be based or filmed:** Check-ins (`/map`) and About `Places lived` first, then community/tagged pages, local organization names, language/script clues, and visual cues from sampled screenshots — marking `Confirmed tag` vs `Community/page clue` vs `Unknown`.
   - **Captions, Links & Audio:** Caption style, languages, external links, AI content labels, and Reel audio credits.
   - **Video / Reel Skill Assessment:** Observed level (*Casual Reposter / Occasional* / *Intermediate* / *Advanced*), Reel views/reactions/comments/shares, duration & resolution, hook/editing observations, and 2–3 concise notes.
3. **Overlap With Previously Checked Accounts:** Direct matches with any previously inspected Instagram/TikTok/Snapchat handles, display names (e.g., Urdu/Latin spellings), or area hashtags.
4. **Posts & Reels Captured:** Summary table with clickable links, reactions, comments, shares, views (for Reels), and content/notes.
5. **Commenters, Reactors & Creator Replies:** Listed by post with exact quotes/replies, explicitly noting `0` if the profile owner did not reply directly, plus captured reactors (stating partial vs full coverage clearly).
6. **Female-Linked Activity:** Separate **female-named commenters**, **female-named reactors**, **female friends** (or state `Friends list private`), and **female-named `Following` entries** (clearly distinguishing **pages/brands/shops** from personal accounts and flagging ambiguous names cautiously).
7. **Activity Timestamps & Schedule Notes:** Observed date range and verified comment/post timestamps in the requested timezone (**PKT `UTC+5`**, **UK `Europe/London` GMT/BST**, or both). If Facebook's DOM obfuscated post times or showed conflicting AM/PM labels, report that honestly rather than guessing an average upload hour.
