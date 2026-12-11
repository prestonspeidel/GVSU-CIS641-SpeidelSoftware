# Weekly Progress Notes — Week of November 9, 2026

**Team name:** Speidel Software

**Members:** Preston Speidel (individual project, so these are weekly progress notes rather than team meeting minutes)

**Date:** November 9, 2026

## Work completed

* Planned the database: tables for vehicles, maintenance records, and maintenance reminders, with each row tied to its owner.
* Planned row-level security so each user can only read and change their own data (midterm NFR4).
* Planned the reminder rules: a reminder is due by a date, a reading, or both, and its status (Upcoming, Due Soon, Overdue) is calculated instead of stored.
* Listed every screen and broke the work into steps: project setup, backend, sign-in, Garage, vehicle detail, service records, reminders, testing, then notifications and Settings.
* Decided to leave emails out of scope (no email confirmation or password reset emails) to keep Supabase as the only outside service.

## Goals for next week

* Create the Xcode project and the Supabase project.
* Start building, following the planned order.
