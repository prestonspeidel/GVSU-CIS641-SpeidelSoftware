# Test Plan and Results

**Project:** LogBook — Vehicle & Boat Maintenance Tracker
**Course:** CIS 641 — Systems Analysis and Design
**Last run:** December 1, 2026

This document covers both sides of quality checking from the course:

- **Verification** — did we build the system right? Each requirement in the [final SRS](software_requirements_specification_final.md) is checked by an automated or manual test.
- **Validation** — did we build the right system? Real vehicle and boat owners try the app and we fix what confuses them.

---

## 1. Test levels

| Level | Tool | What it checks | How many | Result |
|---|---|---|---|---|
| Unit | Swift Testing | App rules: reminder status, sorting, form validation, formatting, data coding, notification planning, the offline copy, CSV export | 110 tests | All pass |
| Database | SQL script on a local Supabase | Tables, triggers, functions and row level security | 20 checks | All pass |
| UI | XCTest | Full user flows on the simulator against the real Supabase project, NFR7 timing, accessibility audit | 3 tests | See §4 |
| Manual | Checklist (§6) | Things that are hard to automate: notifications, real device, VoiceOver | — | In progress |

The database checks run automatically on GitHub for every push and pull request (`.github/workflows/tests.yml`). The unit tests and UI tests are run in Xcode before changes are committed.

---

## 2. Requirements traceability

| Requirement | Verified by | Result |
|---|---|---|
| **FR7, FR8** Add vehicles and boats with make, model, year, and mileage or engine hours | `VehicleDraftTests`, `VehicleCodingTests`, UI flow test (adds an SUV) | Pass |
| **FR16** Log services with a title, date, reading, cost, and notes | `RecordLogicTests`, UI flow test (logs an oil change) | Pass |
| **FR18, FR19** View, edit, and delete service records | `RecordLogicTests` (history grouping, search), UI flow test (history shows the record) | Pass |
| **FR23** Schedule maintenance by date, mileage, or engine hours | `ReminderStatusTests`, `ReminderPlanningTests`, `SettingsAndOfflineTests` (which notifications get scheduled, when, and the reading alerts), UI flow test (adds and completes a reminder) | Pass; notifications on a device still to check by hand |
| **NFR1** Runs on iPhone and iPad with iOS 26 | Run on iPhone 17 Pro and iPad Pro 11-inch simulators (iOS 26.0) and on a real iPhone | Pass |
| **NFR7, NFR8** Shows vehicle info and records within 3 seconds | `testGarageAppearsWithinThreeSeconds`; after the first sign-in the Garage also shows the copy saved on the device right away while fresh data loads | **1.1–1.2 s** over four runs — Pass |
| **NFR13** Users must sign in to see their data | Root view only shows data screens with a session; database check: signed-out requests can't read tables or call functions | Pass |
| **NFR14** Users can only access their own records | 20 database checks with two test users (§3) | Pass |

---

## 3. Database security checks (NFR14)

File: `supabase/tests/database_checks.sql`. Two test users, Alice and Bob, are created inside a transaction that is rolled back at the end, so no test data is left behind.

**Data rules**
- Adding a vehicle sets when its reading was last updated
- A higher service reading raises the vehicle's reading; a lower one doesn't
- A trailer can't be attached to a car, and a boat can't have two trailers
- Trailer records can't have a reading
- A reminder needs a due date or a reading
- Delete counts include the trailer's rows
- Completing a reminder creates a linked record, and can't be done twice
- Scheduling the next reminder copies the repeat settings

**Security (Bob trying to reach Alice's data)**
- Bob can't see Alice's vehicles, records or reminders
- Bob can't update or delete Alice's rows
- Bob can't add records to Alice's vehicle by using its ID
- Bob can't create rows owned by Alice
- Bob can't attach a trailer to Alice's boat
- Bob can't use Alice's reminders through the database functions
- Bob can't see Alice's photos
- Signed-out requests can't read tables or call functions
- Deleting an account removes the user and all of their data

To run: `supabase start`, then
`psql "postgresql://postgres:postgres@127.0.0.1:55322/postgres" -v ON_ERROR_STOP=1 -f supabase/tests/database_checks.sql`

---

## 4. UI tests

File: `src/MaintenanceTracker/MaintenanceTrackerUITests/CriticalFlowsUITests.swift`

| Test | Use cases covered | Result |
|---|---|---|
| `testVehicleServiceAndReminderFlow` | Add Vehicle → View Vehicle Details → Add Maintenance Record → Set Next Maintenance Reminder → Mark Maintenance Complete → View Maintenance History → Delete Vehicle | Pass |
| `testGarageAppearsWithinThreeSeconds` | NFR7 | Pass (1.11–1.17 s) |
| `testAccessibilityAudit` | Xcode's audit of the Garage, Add Vehicle and vehicle form screens | Pass after fixing defects 7–9, 11 and 12 (defects 13–14 open) |

The UI tests use a separate test account. Its email and password come from environment variables, so they are never committed:

```
TEST_RUNNER_LOGBOOK_TEST_EMAIL=... TEST_RUNNER_LOGBOOK_TEST_PASSWORD=... \
xcodebuild test -project src/MaintenanceTracker/MaintenanceTracker.xcodeproj \
  -scheme MaintenanceTracker -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:MaintenanceTrackerUITests
```

**About the NFR7 number:** it's measured from when the app is on screen until the Garage shows its vehicles (three database queries run at the same time). Starting the app process in the simulator took 2.5–8 seconds on the development Mac; that time belongs to iOS and the simulator, not the app, so it is recorded separately. When the simulator was overloaded, one run measured 3.16 s, so results should be taken on a freshly started simulator or a real device.

**Accessibility audit exceptions.** The audit skips these, each explained in the test code:
- Apple's search bar is reported as possibly clipping text at the largest sizes.
- Top-bar buttons like Cancel don't grow with text size; iOS shows them in the Large Content Viewer instead.
- Disabled buttons are gray on purpose, and WCAG 1.4.3 doesn't require contrast for disabled controls.
- Contrast and text-size checks on the vehicle form screen only (defects 13 and 14). Labels, tap sizes and clipping are still checked there.

---

## 5. Defects found during testing

Testing found real problems. Each was fixed and re-tested unless noted.

| # | Found by | Problem | Fix |
|---|---|---|---|
| 1 | Screenshot review | The email placeholder on Sign In showed as a blue link, because SwiftUI treated the text as Markdown | Show it as plain text |
| 2 | UI test | Sign-in and password fields had no names for VoiceOver (it only read "Required") | Added labels: "Email", "Password", "Confirm password" |
| 3 | UI test | Some form fields were read twice by VoiceOver ("Name, Name") | Removed the duplicate labels |
| 4 | UI test | A side-by-side iPad layout broke the link from a boat to its trailer | Kept one-screen-at-a-time navigation; side-by-side moved to future work |
| 5 | Screenshot review | Reminder rows were cramped, and repeat text read "every 6 mo or every 5,000 mi" | Shorter row text; "every 6 mo or 5,000 mi" |
| 6 | Screenshot review | Far-off due dates were cut off in status pills ("May 24, 20…") | Show "In 6 mo" instead, as in the mockups |
| 7 | Accessibility audit | Gray secondary text was just under the 4.5:1 contrast minimum | New darker gray from the mockup palette, used everywhere |
| 8 | Accessibility audit | The big number on Update Reading didn't grow with the user's text size | Uses a Dynamic Type text style |
| 9 | Accessibility audit | The "Take Photo" link's tap area was about 18 points tall | Tap area is now at least 44 points |
| 10 | Screenshot review | The "Service logged" message covers the Log Service button for 4 seconds | Open — minor, the message hides itself |
| 11 | Accessibility audit | Form headings, footnotes and the "Required" hints used the system's light gray | Same darker gray as defect 7 |
| 12 | Accessibility audit | The Miles/Kilometers segmented control on the vehicle form didn't grow with the user's text size | Replaced with a menu picker ("Tracks: Miles") |
| 13 | Accessibility audit | On the vehicle form, Apple's default light gray for picker values ("Miles") and empty-field hints ("Optional") is just under the contrast minimum | Open — design decision: override Apple's default grays or keep the standard look |
| 14 | Accessibility audit | The audit reports the "Optional" form section heading as not growing with text size, but not the identical "Required" heading; form headings are Apple's standard component | Open — re-check by hand at the largest text size |
| 15 | Accessibility audit | Once in five runs, the audit reported "text may be clipped" on the empty Garage screen; it passed on the rerun with no code change | Open — likely the system search bar not being recognized; watch for it in CI |

---

## 6. Manual checklist

✅ = verified · ☐ = still to do

**Accounts**
- ✅ Create an account and land in the empty Garage
- ✅ Quit and relaunch; still signed in
- ✅ Sign out and sign back in; wrong password shows an error
- ☐ Sign in on a second device and see the same data

**Vehicles**
- ✅ Add a car with a symbol and a boat with a trailer
- ☐ Add a vehicle with a photo from the library and from the camera (real device)
- ✅ Update a reading; lower and very large readings show warnings
- ☐ Archive a vehicle, see it under Archived, and restore it
- ✅ Delete a vehicle; the confirmation lists what will be removed

**Records and reminders**
- ✅ Log a service; a higher reading updates the vehicle; Undo puts it back
- ✅ History is grouped by year with totals
- ✅ Add a repeating reminder by mileage; the Garage card and Upcoming tab show it
- ✅ Mark it complete and schedule the next one
- ☐ A trailer reminder only offers a due date
- ☐ Move a reading past a reminder and see it turn Overdue

**Device and accessibility**
- ✅ Run on a real iPhone
- ☐ Dark mode and the largest text size on Garage, vehicle detail and Log Service
- ☐ VoiceOver can reach and name every button on Garage and Log Service

**Notifications, offline and Settings**
- ☐ A reminder due in 7 days gets a notification at 9:00 AM seven days before (set the simulator clock ahead)
- ☐ Saving a reading within 500 mi of a reminder shows a notification right away
- ☐ Archiving a vehicle or completing a reminder removes its pending notifications
- ☐ A stale reading gets one nudge, not repeated ones
- ☐ Tapping a notification opens that vehicle
- ☐ With the network off (Network Link Conditioner, 100% Loss), relaunching shows the saved data with the offline banner, and edit buttons say "You're offline"
- ☐ Export All Data: the three CSV files open correctly in Numbers and Excel
- ☐ Delete Account removes the user, their data and their photos from Supabase

---

## 7. Validation plan

Verification shows the app matches the SRS. Validation checks that it's actually useful to the people it's for.

**Who:** 2–3 people who own a car or boat, using the app on their own phone for about a week.

**Tasks to try without help:**
1. Add your vehicle.
2. Log the last service you remember.
3. Set a reminder for the next one.
4. Find out how much you've spent on it this year.

**What to record:** where they hesitate, anything they tap by mistake, and anything they expected the app to do. Notes go in `meetings/`, and the top issues become fixes in the next iteration.
