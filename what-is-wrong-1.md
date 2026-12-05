# What is wrong — review 1

Reviewed: `index.html`, `CLAUDE.md`, `README.md` at commit `7e5e63a` (5 Dec 2026).

## The product does not reach its own audience

1. The people this app is for cannot use it. Lonely strangers cannot write: only the owner and invited members of the owner's organisation can. Signed-out visitors cannot even read the chat. The one thing the brief asks for, "talk to other lonely people", does not work for the public.
2. Launch is planned for ~25 Dec, about 20 days away. The biggest open questions (who moderates, which platform, public or invite-only) are still unanswered.
3. A vulnerable audience will be on an emotional night for 26 hours with no moderation at all: no word filter, no auto-hide, no moderator, and nobody awake to read reports.
4. There is no age gate, even though the stated audience is 18+.
5. Anyone can pick any display name, including "Host" or another user's name. Impersonation takes no effort.
6. The helpline link is the last-but-two card at the bottom of the Profile tab. A person in crisis will not find it.

## "Private" is not private, and safety features are fake

7. Every private message is readable by anyone who can open the page. The data model stores them in world-readable documents. "Private chats" is a false label, and a small grey footnote does not fix that.
8. Reports are written into the reporter's own world-readable document. The reported person can see that they were reported, and by whom.
9. Block lists are world-readable too. Everyone can see whom you blocked.
10. The report toast says "The host will see your report." Nobody is notified, so this is a false statement to a user who may be in distress.
11. Block, the request switch, the rate limits and the 400-character limit exist only in the client. Anyone with dev tools can bypass all of them.
12. Turning off "Let people ask to raise a glass with me" does nothing to requests that already arrived, and the server does not enforce it.

## Core flows are broken or misleading

13. "Raise a glass" was meant to let silent watchers take part without writing. It requires a profile and write access, so silent watchers cannot use it. That includes the button on the midnight screen.
14. All times ("your time", "on your clock", the journey list, the header clock) use the device's time zone, not the zone the user picked in Profile. Pick a different zone and the screen contradicts itself.
15. The midnight moment says "N people here crossed midnight with you". N counts every saved profile in that zone, whether or not they are online. The README explicitly rejects counting people for this reason, and then the code does it at the most sensitive moment.
16. The 10-second countdown only runs if the tab is open and in the foreground. Background tabs throttle timers, so the moment is late or skipped. It also fires once per device per year, so a wrong early trigger, e.g. before the profile zone loads from the server, uses it up.
17. "Not now" is permanent. The requester can never ask again, the person who declined cannot change their mind, a sent request cannot be withdrawn, and the only way to leave a conversation is Block.
18. New private messages raise no badge, no dot and no notification. Only incoming requests do. Someone can write to you all night and you will not know.
19. A failed send still clears the text box and shows the message as sent. The toast says "try again", but the text is gone.
20. Any `invalid_argument` error switches the user to read-only for the rest of the session, whatever caused it.
21. Without a connection, Profile says "Saved on this device" after a name is entered. Only the time zone is saved, and the name is thrown away.
22. The English hint fires on ordinary English. "die" and "pour" are in the foreign stop-word list, so "I could die for a drink, pour me one" counts as non-English. On this audience, flagging a message that contains "die" is the worst possible misfire.

## The map is drawn wrong

23. UTC−12 to UTC+14 is 27 hourly offsets, but the map has 26 columns. Kiritimati (+14), the first and most important midnight, is drawn past the right edge of the grid. Its axis label is too.
24. Countries are said to sit at "their capital's time zone", but Kiribati is placed at Kiritimati, not Tarawa. The rule is broken for the one country that matters most to the story.
25. The headline counts 196 countries. The docs say 195 and 196 in different places. The list includes Taiwan and Palestine and leaves out Kosovo without saying why, which is a political choice made silently.
26. The map is an SVG redrawn as a string every minute. Its `aria-label` never changes, so a screen-reader user gets nothing of the live state.

## Data model and performance

27. Every client subscribes to the entire `profiles`, `posts` and `dm` collections. Every user downloads every other user's private threads, reports and blocks on every change. The cost grows with the square of the number of users.
28. Each user's private messages with all contacts live in one document, rewritten in full on every message. The document grows without bound across contacts and will hit size limits.
29. Writes overwrite the whole document from local state. Two tabs or two devices for the same user silently erase each other's messages, requests and blocks.
30. The feed, the private pane and the compose box are rebuilt with `innerHTML` on every snapshot. The textarea is torn down and rebuilt mid-typing, which breaks IME input on phones. An open private thread jumps to the bottom on every update, so earlier messages cannot be read while someone is writing.
31. The midnight screen and the person sheet claim `aria-modal` but have no focus trap, do not return focus, and Escape does not close the midnight screen. The countdown's `aria-live` node is replaced four times a second, so it either announces nothing or announces noise.

## Process and documentation

32. Nothing has been tested on a phone. This is a mobile app. The chat was never tested in its working state with more than zero people. Fonts did not load in the only check.
33. `README.md` is one line. Everything a human needs is in `CLAUDE.md`, a file meant as instructions for an AI.
34. The "Feedback from the other pair" section is empty. The review step the project depends on has not happened.
35. Profiles, posts and private messages cannot be deleted by their owner. There is no way to leave, and nothing says what happens to the data after 1 January.
