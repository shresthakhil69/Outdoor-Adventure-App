#!/usr/bin/env node
/*
 * Fills the Firestore `trails` collection from trails.json.
 *
 * The app cannot do this itself: firestore.rules says `allow write: if false`
 * for trails. The Admin SDK ignores the rules, so this script can.
 *
 *   cd database/seed
 *   npm install
 *   node seed.js --dry-run     # only checks the file, needs no credentials
 *   export GOOGLE_APPLICATION_CREDENTIALS=/path/to/serviceAccountKey.json
 *   node seed.js               # writes to the project in the key file
 *
 * Get the key in Firebase console > Project settings > Service accounts.
 * NEVER commit that key.
 *
 * Trails are written with set(), so running it again updates them. Trails you
 * added by hand in the console are not touched.
 */
const fs = require('fs');
const path = require('path');

const dryRun = process.argv.includes('--dry-run');
const file = path.join(__dirname, 'trails.json');
const trails = JSON.parse(fs.readFileSync(file, 'utf8'));

const required = [
  'name', 'activity', 'difficulty', 'distanceKm', 'durationHours',
  'elevationGainM', 'maxElevationM', 'lat', 'lng',
];
const problems = [];
for (const [id, t] of Object.entries(trails)) {
  for (const key of required) {
    if (t[key] === undefined || t[key] === null || t[key] === '') {
      problems.push(`${id}: missing ${key}`);
    }
  }
  if (typeof t.permitRequired !== 'boolean') problems.push(`${id}: permitRequired must be true/false`);
  if (!Array.isArray(t.searchKeywords) || t.searchKeywords.length === 0) {
    problems.push(`${id}: searchKeywords is empty (run tool/export_trails_json.dart)`);
  }
}
if (problems.length) {
  console.error('trails.json has problems:\n  ' + problems.join('\n  '));
  process.exit(1);
}
console.log(`${Object.keys(trails).length} trails look valid.`);
if (dryRun) process.exit(0);

const admin = require('firebase-admin');
admin.initializeApp(); // uses GOOGLE_APPLICATION_CREDENTIALS

(async () => {
  const db = admin.firestore();
  const batch = db.batch();
  for (const [id, data] of Object.entries(trails)) {
    batch.set(db.collection('trails').doc(id), data);
  }
  await batch.commit();
  console.log(`Wrote ${Object.keys(trails).length} trails to project ${admin.app().options.projectId || '(from credentials)'}.`);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
