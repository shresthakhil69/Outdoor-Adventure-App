# Database and backend notes

Firestore project: `yak-and-trail`. No server of our own: the "backend" is the
repo layer (`lib/repo`), the services (`lib/services`) and `firestore.rules`.

## Collections

| Path | Who reads/writes | Used for |
|---|---|---|
| `trails/{trailId}` | signed-in users read, **nobody writes from the app** (seed script only) | US16 search, US17 featured, US19 sort, US36 permits/difficulty |
| `users/{uid}/trips/{tripId}` | owner | US37 dates, US38 weekend ride, US39 My trips |
| `users/{uid}/packingLists/{listId}` | owner | US33 checklist (`listId` = a trip id, or `camping`) |
| `invites/{tripId}_{contactKey}` | organizer and invitee, see rules | US35 |
| `userDirectory/{contactKey}` | `get` one key only, no listing | US35: finds the uid behind a username/phone |

### `trails/{id}` (new fields in bold)

`name, subtitle, region, activity, difficulty, distanceKm, durationHours, elevationGainM, maxElevationM, lat, lng, rating, reviewCount, tags, description, imageUrl`
plus **`aliases`** (other names, e.g. "EBC"), **`bestSeason`** (short text for cards),
**`permits`** (list), **`permitRequired`** (bool), **`featured`** (bool),
**`difficultyNote`** (one plain-English sentence), **`searchKeywords`** (lower-case words, built by `TrailModel.toMap`).
Old documents without the new fields still load.

`rating` and `reviewCount` are stored on the trail. When the reviews feature (US59/US60) is built it must update them
(for example in a transaction when a review is posted).

### `users/{uid}/trips/{tripId}`

`userId, trailId, tripName, startDate, endDate, itineraryNotes, isCompleted` (as before) plus
`type` (`trek` / `day_hike` / `weekend_ride`), `status` (`planned` / `active` / `completed`),
`distanceKm, avgSpeedKmh, startedAt, createdAt, updatedAt`.
For a weekend ride `startDate` includes the start time and `endDate` = start + estimated ride time.

### `invites/{tripId}_{contactKey}`

`tripId, ownerId, tripName, startDate, endDate, contact, contactKey, method, status (pending/accepted/declined), invitedAt, respondedAt, inviteeUid`.
Trip name and dates are copies so the invited person can see them; `TripRepoImpl.updateTrip` keeps them in step.

## First-time setup

1. Deploy the rules: `firebase deploy --only firestore:rules`
2. Seed the trails (the app cannot, the rules block it on purpose):
   ```
   dart run tool/export_trails_json.dart      # sample_trails.dart -> database/seed/trails.json
   cd database/seed && npm install
   node seed.js --dry-run                     # checks the file, no credentials needed
   export GOOGLE_APPLICATION_CREDENTIALS=/path/to/serviceAccountKey.json
   node seed.js
   ```
   Service account key: Firebase console > Project settings > Service accounts. Never commit it.
   Edit trail data in `lib/constants/sample_trails.dart` only, then re-run the two steps.
3. `flutter pub get` (a new `http` dependency was added for the weather forecast).

## What the screens need to call

| Story | Call |
|---|---|
| US16 | `TrailViewModel.setQuery(text)` now ranks with typo tolerance. Show `trail.permitLabel` on each result. |
| US17 | `TrailViewModel.featuredTrails`; card fields `rating`, `difficulty`, `bestSeason`, `imageUrl` |
| US19 | `TrailViewModel.setSort(TrailSort.mostPopular / highestRated / none)`; the sort survives filter changes |
| US33 | `TripViewModel.loadCampingChecklist({listId})` when the screen opens, then `toggleCampingItem`, `addCampingItem(name)`, `removeCampingItem(id)`, `packedCampingCount` / `totalCampingCount` |
| US35 | Organizer: `inviteFriend`, `loadInvites(tripId)` to see answers. Invited person: `loadMyInvites()`, `myInvites`, `respondToMyInvite(invite, accept: true/false)`. **After sign-up or profile edit call `UserDirectoryRepo().registerContacts(uid, username:, phone:)`**, otherwise nobody can be invited by that username/phone. |
| US36 | `trail.durationLabel`, `trail.difficultyPlain`, `trail.permits`, `trail.permitLabel`; the trail detail page already shows `permits` from the database |
| US37 | `TripViewModel.loadForecast(trip, trail)`, then `forecastFor(trip.id)` (`days`, `warnings`, `note`, `isStale`), `forecastErrorFor`, `isForecastLoading`. Change dates: `updateTripDates(...)` (refreshes the forecast when you pass `trail`) |
| US38 | `planWeekendRide(...)` (unchanged call) now saves `type`, `distanceKm`, `avgSpeedKmh` |
| US39 | `listUpcomingTrips` (sorted, hides finished trips), `renameTrip`, `updateItinerary`, `updateTripDates`, `deleteTrip` (also removes its invites and packing list), `startTrip(...)` returns the trip so you can open tracking |

## Known limits

* Weather comes from Open-Meteo (free, no key, non-commercial use). It forecasts about 16 days ahead; for trips further away the
  forecast object has an explanatory `note` and no days. Temperatures are for the trail's highest point (`maxElevationM`).
* An invite to someone who has not registered a username/phone in `userDirectory` is saved as pending but cannot be answered yet.
* The limit of 10 participants is checked in the app only (security rules cannot count documents).
* Trips and invites fall back to memory when Firestore is unreachable or the user is `guest`; nothing is saved then.
* `firestore.rules` and the Firestore code could not be run against the emulator in the environment they were written in. Test the
  rules in the Firebase console Rules Playground (or the emulator) before relying on them.
