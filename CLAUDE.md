# Midnight Together

A mobile web app for people who will greet the New Year alone. It shows midnight travelling around the world, time zone by time zone, and gives people a quiet place to be together while it happens: a live map, a shared chat in English, and private conversations that only open when both people agree.

- **Live preview:** https://claude.ai/artifact/Jq5yhF9NLhcWnG83bSpb9V (artifact slug `9062202b-52b4-4231-9e10-495f56bc36dc`)
- **GitHub Pages:** https://9380951-rgb.github.io/Midnight-Together/ (map, countdown and midnight moment only; **the chat does not work here**, see Limitations)
- **Source:** `index.html`, one self-contained file (HTML, CSS and JS), next to this file
- **Status:** first clickable version, built 5 Dec 2026. The map and time logic are real; the chat has not yet been tested with several people at once.

---

## 1. The brief

The owner's original brief, condensed:

> An app that tracks where the New Year has already arrived. It's for everyone, but especially for people who are very lonely and have nobody to celebrate with. Through the app they should feel they are not alone: they're greeting the New Year with the whole world, and the celebration lasts roughly 26 hours, the biggest time difference on Earth.
>
> Three screens: Profile, Map, Chat, so they can talk to other lonely people like them. One restriction: they talk to each other in English only.

### Who it's for

- Ages 18–99, mostly 30+.
- The core moment: a person sits at home, alone, at any hour, feeling low because midnight is coming and nobody is with them.
- What they want: to feel someone is sharing the moment with them. **They choose** whether to watch quietly (see the world celebrate and read others talking) or to join in. Both are full participation; the app must never push them to post.

---

## 2. Decisions and why

| Decision | Why |
|---|---|
| **Built as a Claude artifact** (one web page at a claude.ai link, opened in the phone's browser) | The owner asked for it. No App Store or Play review needed, which matters with a late-December launch. |
| **Launch ~25 Dec, run until the last New Year** (1 Jan, about 13:00 Kyiv time, when American Samoa/Niue cross midnight) | Owner's call. It gives the community a week to form before 31 Dec. |
| **Before 31 Dec the app is a community, not just a tracker** | Owner: people should talk, get to know each other, share their preparations and maybe arrange to celebrate together, so nobody ends up alone. A tracker with nothing happening for six days would get deleted before the holiday. |
| **Online only, never meeting in person** | Owner's call. It also removes the biggest risk: lonely, vulnerable people meeting strangers on an emotional night. As a result, **only a time zone is shared, never a city or location.** |
| **"Raise a glass" gesture** | Lets a silent watcher take part without writing anything. In the shared chat it posts "X raised a glass"; for private chats it's the wording of the request. |
| **Midnight moment: between "quiet" and "together"** | Owner's call. At the user's own midnight: a 10…1 countdown, then "Happy New Year. You're not alone…" with how many people here crossed midnight with them. **No full-screen fireworks**: a loud celebration on screen can sharpen the contrast with a silent room. |
| **Always-on world line** | Owner: every time someone opens the app it should say how many countries are already celebrating ("47 of 195 countries are already in 2027"). It counts countries, which is always true, rather than users online, which could read "3 online" and hurt. |
| **Private chats by request, "like Instagram"** | Owner's call. "Raise a glass together" → the other person sees Accept / Not now. Nothing opens without consent. The sender sees "Not now" after a decline. A profile switch turns requests off. Block and Report are always available. |
| **English: soft hint, not a block** | Owner: gently remind people to write in English. A hint appears under the text box only for longer messages detected as non-English; sending still works. Language detection misfires on short texts ("ok", names, emoji), and a lonely person scolded on their first message may never write again. |
| **The whole interface is in English** | My assumption, not explicitly confirmed: the chat is English-only and the audience is global. |
| **Typeface and palette, fixed** | Newsreader (display, warm, with italics) + Figtree (UI, very legible, body text 17px, nothing under 13px) for a 30+ audience. Palette: night blue `#0d1a30`, frost `#eef2f8`, lantern coral `#ff8f6b` (accent), window glow `#ffd8b8` (lit countries), muted text `#a9b7cf`. One night palette in both light and dark themes. Large tap targets (44–60px). |
| **The map is drawn in time, not geography** | 26 columns, one per hour from UTC−12 to UTC+14; latitude gives the vertical position, and dots are nudged inside their column by longitude so continents stay roughly recognisable. The midnight line is then exactly accurate and sweeps right to left. Each capital is a "window" that lights up once its New Year begins. |
| **Real IANA time zones via `Intl`, not a UTC+N table** | In December the southern hemisphere is on daylight time (Sydney UTC+11, New Zealand UTC+13), and some zones are offset by :30 or :45 (India, Nepal, Chatham). A hard-coded table would light Sydney an hour late. |

---

## 3. What changed along the way

1. **From tracker to community.** The first idea was a map plus chat around midnight. After the "what happens between 25 and 31 Dec?" question it became a community that lives for a week before the holiday, with 31 Dec as the climax.
2. **"26 hours" was made precise.** The span from the first time zone (UTC+14, Kiritimati, 31 Dec 12:00 Kyiv) to the last (UTC−12) is 26 h, but UTC−12 is uninhabited. The last inhabited midnight is UTC−11 (American Samoa, Niue), about 1 Jan 13:00 Kyiv. The map still shows all 26 columns.
3. **The platform was settled.** The owner first said iOS + Android "built on SFAC". That turned out to mean **Claude artifact**, so the app is a web page for now, not a store app.
4. **Moved from "chat for everyone" to "chat for invited testers"** after checking what artifacts can do (see Limitations). The architecture section explains the real public version.
5. **The midnight moment was toned down** from the options I offered (quiet / together / loud) to quiet + a small countdown.

---

## 4. Feedback from the other pair

**Nothing recorded yet.** The other pair's feedback was not shared in the chat where this project was built. Add it here, with the date and who gave it, before acting on it.

---

## 5. How it works

### Files and deployment
- Everything is in `index.html`: styles per section, markup, one script at the end of `<body>`.
- Publish the file to the artifact above. Its declared capabilities are `db` (shared store) and `user` (viewer id). Libraries: none. Fonts: Google Fonts (Newsreader, Figtree).
- GitHub Pages also serves `main` (from the repo root), rebuilt automatically about a minute after each merge. It is a plain website, so `window.claude` and the artifact `db` don't exist there: the Chat tab shows "The conversation is closed in this view", and profiles can't be saved (only the time zone, in `localStorage`). Pages publishes the whole of `main`, including this file and `README.md`.
- After merging to `main`, also republish the artifact, or the two versions drift apart.
- Routes are hash-based: `#map`, `#chat`, `#profile`.

### Time model
- `Y` = the target year (next year if the current UTC month is July or later).
- `NY = Date.UTC(Y,0,1)`. For each place, `o` = its UTC offset in minutes **at NY** (computed with `Intl.DateTimeFormat`, so DST is handled), and its midnight is `t = NY − o·60000`.
- `places` = 196 countries (each counted at its capital's time zone; Kiribati uses Kiritimati so it is the first) plus 22 extra cities that keep their own midnight (Pago Pago, Niue, Honolulu, LA, Chicago, Perth, Kamchatka, Chatham Islands, …). Extra cities don't count towards "N of 195 countries".
- `groups` = places that share a midnight instant, in order. They drive "Next: …", "Midnight's journey" and the system messages in chat ("Welcome to 2027, Japan & South Korea").
- `Europe/Kyiv` falls back to `Europe/Kiev` on older browsers.
- The user's zone defaults to the device zone; it can be changed in Profile and is stored in `localStorage` (`mt-zone`) and in their profile.

### Midnight moment
- It shows automatically when the user's midnight is ≤10 s away, or if they open the app within 2 h after it. It shows once per year per device (`localStorage` `mt-moment-<Y>`).
- "Preview my midnight" in Profile plays it on demand.

### Shared data (artifact `db`)
Each person writes only their own document; everyone who can open the page reads everything. The artifact owner can overwrite or delete any document (moderation).

```
rules:
  profiles        read: view  write: owner     profiles/{self}  write: interact
  posts           read: view  write: owner     posts/{self}     write: interact
  dm              read: view  write: owner     dm/{self}        write: interact
```

| Path | Shape | Notes |
|---|---|---|
| `profiles/<uid>` | `{ n: name, b: bio, z: IANA zone, o: open to requests (bool), t: saved at }` | Name ≤24 chars, bio ≤70. |
| `posts/<uid>` | `{ m: [ {t, x: text} \| {t, k: "g"} ] }` | That person's last 40 shared-chat items. `k:"g"` = raised a glass. |
| `dm/<uid>` | `{ req: {uid: ts}, ans: {uid: "y"\|"n"}, block: {uid: 1}, rep: {uid: ts}, th: {uid: [ {t, x} ]} }` | Outgoing requests, answers to incoming ones, blocks, reports, and this person's side of each private thread (last 100 per thread). |

- Shared feed = all `posts/*` merged and sorted, plus locally generated midnight events from the last 40 h; the last 160 items are shown.
- A private conversation is open if A requested and B answered `"y"`, or the other way round. A thread = A's `th[B]` + B's `th[A]`.
- Blocking or reporting hides the person both ways (client-side). A report also blocks.
- Client-side limits: one message per 2.5 s, 400 characters max, one glass per minute.
- Writes are queued per document (one at a time), only on user actions.

---

## 6. Known limitations of this version

1. **Strangers can't join.** Artifact `db` lets only the owner, invited Editors and Contributors in the owner's organization write. Other signed-in visitors can only read; signed-out visitors can't even read. On the GitHub Pages copy nobody can read or write the chat at all. **For a real public launch, the chat needs its own backend** (e.g. Firebase or Supabase, with auth) and, for iOS/Android, store apps or a PWA.
2. **Private chats are not private at the data level.** Every `dm/<uid>` doc is readable by anyone who can open the page (via dev tools). The app tells users this ("Preview build: private chats are not encrypted yet"). Fixing it needs a backend with per-conversation access rules.
3. **No moderation tooling.** Reports land in the reporter's own `dm/<uid>.rep`, and nobody is notified. The owner would have to read the db by hand. There is no word filter.
4. **No presence.** There is no "N people online"; the app counts profiles and countries instead.
5. **English detection is a heuristic**: non-Latin-script ratio plus a short stop-word list for Spanish, German, French, Portuguese, Italian and Polish. It ignores messages under 10 letters.
6. **Country = capital's time zone.** The US counts at New York, Russia at Moscow, Australia at Sydney, and so on. Big countries span many zones; only some extra cities show that.
7. **Checked on a single screen only.** I looked at the three screens and the midnight countdown on one desktop-width view. The chat was checked only in its "unavailable" state, and Google Fonts didn't load in that check. Test on real phones with 3+ invited accounts.

---

## 7. Open questions

1. **Who moderates for 26 hours straight, and how?** This is the biggest open question. The owner can't stay awake through the whole night. Options: automatic filters, reports that hide a message after N reports, volunteer moderators per time zone. Undecided.
2. **Real launch platform and timeline.** Is the 25 Dec launch the artifact (invited people only) or a public app with a backend? The second barely fits the time left.
3. **English: hint or block?** The owner said "only English" and also "gently remind". It's built as a non-blocking hint. Confirm.
4. **Interface language.** English is assumed. Confirm, or decide which languages to support.
5. **18+ check.** The audience is 18–99, but there is no age gate yet.
6. **After the last midnight.** Does the app close on 1 Jan, stay as a read-only memory, or keep the community going?
7. **Reminders.** A notification shortly before the user's own midnight would help, but artifacts can't send push notifications.
8. **Feedback from the other pair** is missing (see section 4).
