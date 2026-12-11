# Weekly Progress Notes — Week of November 23, 2026

**Team name:** Speidel Software

**Members:** Preston Speidel (individual project, so these are weekly progress notes rather than team meeting minutes)

**Date:** November 23, 2026

## Work completed

* Set up the Xcode project with the Supabase Swift package, kept the API keys out of Git, and added the app theme from the mockups.
* Built the Supabase backend: tables, triggers, row-level security, database functions, and private photo storage, plus a SQL script with 20 security and data checks.
* Built Create Account, Sign In, Sign Out, and Change Password.
* Built the Garage: vehicle list with search, filters, and sorting; adding and editing vehicles with symbols or photos.
* Built the vehicle detail screen with trailers, reading updates, archive, and delete.
* Built service records: Log Service, history grouped by year with totals, edit, delete, and Undo.
* Built reminders: due by date or reading, repeat intervals, status rules, Mark Complete, scheduling the next reminder, and the Upcoming tab.
* Added unit tests, UI tests that run the main user flows, and GitHub Actions to run tests on every push.
* Ran Xcode's accessibility audit and fixed contrast, text size, and tap-size problems. Wrote the test plan and results.

## Problems and solutions

* Local Supabase conflicted with another project's ports, so this project uses its own ports.
* Some form fields were missing VoiceOver labels, which the UI tests found. Added labels to each field.

## Goals for next week

* Add notifications, offline viewing, and the rest of Settings.
