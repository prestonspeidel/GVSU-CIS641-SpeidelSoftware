# Weekly Progress Notes — Week of November 23, 2026

**Team name:** Speidel Software

**Members:** Preston Speidel (individual project, so these are weekly progress notes rather than team meeting minutes)

**Date:** November 23, 2026

## Summary

This week I built the core of the app, following the build order planned earlier in the month. I started with the project setup and the Supabase backend, since every screen depends on them, and then built each feature on top: accounts, the Garage, vehicle details, service records, and reminders. I finished the week by adding automated tests and fixing the accessibility problems they found.

## Work completed

**Project setup and backend**

* Created the Xcode project with the Supabase Swift package, kept the API keys out of Git, and added the colors and spacing from the mockups.
* Built the Supabase database: tables for vehicles, records, and reminders, triggers that keep the data consistent, row-level security so users only see their own data, database functions for completing reminders and deleting accounts, and private photo storage.
* Wrote a SQL script with 20 checks that confirm the security rules and data rules work.

**Accounts**

* Built Create Account, Sign In, Sign Out, and Change Password, with clear error messages.

**Vehicles**

* Built the Garage: the vehicle list with search, filters, and sorting.
* Built adding and editing vehicles, with a symbol and color or a photo for each one.
* Built the vehicle detail screen with reading updates, trailers for boats, archive and restore, and delete with a confirmation that shows what will be removed.

**Service records**

* Built Log Service, the service history grouped by year with yearly totals, editing, deleting, and Undo right after logging.

**Reminders**

* Built reminders due by a date, a reading, or both, with optional repeat intervals.
* Added the status rules (Upcoming, Due Soon, Overdue), Mark Complete, scheduling the next reminder, and the Upcoming tab.

**Testing**

* Added unit tests for the app's rules, UI tests that run the main user flows, and GitHub Actions to run the database checks on every push.
* Ran Xcode's accessibility audit, fixed the contrast, text size, and tap-size problems it found, and wrote the test plan and results.

## Problems and solutions

* **Port conflict:** Local Supabase conflicted with another project already running on my computer, so I moved this project to its own ports.
* **Missing VoiceOver labels:** The UI tests showed that some form fields had no labels for VoiceOver. I added a label to each field.
* **iPad layout:** A side-by-side iPad layout broke the link from a boat to its trailer, so I kept one screen at a time and moved the iPad layout to future work.

## Goals for next week

* Add notifications, offline viewing, and the rest of Settings.
