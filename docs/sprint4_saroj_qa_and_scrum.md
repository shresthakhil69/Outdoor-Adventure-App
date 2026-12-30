# Sprint 4 – Saroj: test checklists and Scrum notes

## Test checklists (run on the emulator when the feature merges)

### US39 – My Trips (`/my-trips`)
1. Log in, open My Trips. **Expect:** spinner, then one card per upcoming trip (name, dates, trail name, day count).
2. Log in as a user with no trips. **Expect:** "No upcoming trips yet" message.
3. Turn on airplane mode / break Firestore, open screen. **Expect:** error text with "Try again"; button reloads.
4. Tap a card. **Expect:** Itinerary screen for that trip opens.
5. Pull down to refresh. **Expect:** list reloads.

### US32 – Itinerary
1. Open a trip. **Expect:** title, dates, trail name, summary card, one field per trip day.
2. Type notes in Day 1, tap Save. **Expect:** "Itinerary saved", screen closes.
3. Reopen the trip. **Expect:** Day 1 text is still there.
4. Trip with old plain notes (no "Day N:"). **Expect:** text appears in General notes, nothing lost.

### US36 – Trail summary card
1. Put `TrailSummaryCard(trail: t)` on a screen. **Expect:** duration matches `durationLabel` (e.g. 4h 30m).
2. Easy / Moderate / Hard trails. **Expect:** green / orange / red badge.

## Daily standup template
- Done:
- Next:
- Blockers:

## Sprint review / retrospective (Fri 11 Dec)
- Retrospective note: Sprint 3 map work was not started and was combined into Sprint 4; unfinished stories move to Sprint 5.
