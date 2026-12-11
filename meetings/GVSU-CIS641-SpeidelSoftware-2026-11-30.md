# Weekly Progress Notes — Week of November 30, 2026

**Team name:** Speidel Software

**Members:** Preston Speidel (individual project, so these are weekly progress notes rather than team meeting minutes)

**Date:** November 30, 2026

## Summary

With the core features working, this week I focused on what makes the app useful day to day: notifications so maintenance isn't missed, offline viewing for places without a signal, such as a boat dock, and a complete Settings screen. I tested each part as I went and finished the week with all unit and UI tests passing.

## Work completed

**Notifications**

* Added reminder notifications a chosen number of days before the due date (1, 3, 7, or 14) and on the due date.
* Added a notification that appears right away when a new mileage or engine-hour reading makes a reminder due soon.
* Added a reminder to update a vehicle's reading when it hasn't been updated in 30 days, which skips boats that are put away for the season.
* Made tapping a notification open that vehicle.

**Offline viewing**

* Saved the user's garage on the device, so it appears right away when the app opens.
* Added an offline banner with a Retry button, and a clear "You're offline" message instead of opening edit forms without a connection.

**Settings and data**

* Finished Settings: notification options, Export All Data to CSV, Change Password, Sign Out, and Delete Account.
* Added Export History for a single vehicle, which is useful when selling it.

**Testing**

* Added unit tests for notification planning, the saved data, and CSV export, for 110 unit tests in total.

## Problems and solutions

* **Notification limit:** iOS allows at most 64 scheduled notifications per app, so the app schedules only the 60 soonest and refreshes the list whenever data changes.
* **Deleting photos:** Supabase doesn't allow deleting stored photos with SQL, so Delete Account removes the user's photos first and then deletes the account.
* **Excel and special characters:** Exported CSV files needed a marker at the start of the file so Excel shows accented characters correctly.

## Goals for next week

* Test the app on a real iPhone.
* Write the final SRS, change management plan, and traceability tables.
