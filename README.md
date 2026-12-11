# Speidel Software — LogBook

LogBook (the Vehicle & Boat Maintenance Tracker) is a native iOS app, built with Swift and SwiftUI, that gives vehicle and boat owners one organized place to manage their cars, trucks, motorcycles, and boats. Users can store each vehicle's details, log maintenance with dates, costs, and notes, and get reminded before the next service is due by date, mileage, or engine hours. Data is stored in Supabase, so it stays in sync across the user's devices.

**Project website:** [prestonspeidel.github.io/GVSU-CIS641-SpeidelSoftware](https://prestonspeidel.github.io/GVSU-CIS641-SpeidelSoftware/)

## Screenshots

These screenshots were taken on an iPhone running the app in dark mode.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/garage.png" width="200" alt="Garage"><br><b>Garage</b><br>Every vehicle and boat, with filters and a status pill for maintenance that's coming up</td>
    <td align="center"><img src="docs/screenshots/info.png" width="200" alt="Boat details"><br><b>Boat Details</b><br>Engine hours, money spent this year, the attached trailer, and upcoming reminders</td>
    <td align="center"><img src="docs/screenshots/info-page.jpeg" width="200" alt="Vehicle info"><br><b>Vehicle Info</b><br>A car's odometer reading and details</td>
    <td align="center"><img src="docs/screenshots/boat-trailer.jpeg" width="200" alt="Trailer"><br><b>Trailer</b><br>A boat's trailer, with its own history and date-based reminders</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/log-service.jpeg" width="200" alt="Log Service"><br><b>Log Service</b><br>Logging maintenance, with suggested titles from past services</td>
    <td align="center"><img src="docs/screenshots/add-reminder.jpeg" width="200" alt="Add Reminder"><br><b>Add Reminder</b><br>Due by date, engine hours, or both, with an optional repeat</td>
    <td align="center"><img src="docs/screenshots/upcoming.jpeg" width="200" alt="Upcoming"><br><b>Upcoming</b><br>Open reminders across all vehicles, grouped by status</td>
    <td align="center"><img src="docs/screenshots/settings.jpeg" width="200" alt="Settings"><br><b>Settings</b><br>Notifications, data export, and account options</td>
  </tr>
</table>

## Team Members and Roles

* [Preston Speidel](https://github.com/prestonspeidel) — developer (requirements, design, implementation, and testing)

## Features

* Account sign-up, sign-in, password change, and account deletion
* A Garage of cars, trucks, SUVs, motorcycles, boats, and other vehicles, with search, filters, and sorting
* Mileage, kilometers, or engine hours for each vehicle, with a symbol or photo
* Trailers attached to boats, with their own history and reminders
* Service history grouped by year, with yearly cost totals and CSV export
* Reminders due by date, reading, or both, with repeat intervals and Mark Complete
* Notifications before a reminder is due, offline viewing, and Export All Data

## Prerequisites

* A Mac with **Xcode 26** or later
* An iPhone simulator, or an iPhone or iPad with **iOS 26** or later
* A free **[Supabase](https://supabase.com)** account
* Optional: the **[Supabase CLI](https://supabase.com/docs/guides/cli)** (`brew install supabase/tap/supabase`) to set up the database from the terminal

## Installation

### 1. Clone the repository

```
git clone https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware.git
cd GVSU-CIS641-SpeidelSoftware
```

### 2. Create the Supabase backend

1. Create a new project in the [Supabase dashboard](https://supabase.com/dashboard).
2. Create the database tables, security rules, and functions using **one** of these options:
   * **Supabase CLI:**
     ```
     supabase link --project-ref <your-project-ref>
     supabase db push
     ```
   * **Dashboard:** open the **SQL Editor** and run each file in `supabase/migrations/` in order, from `…01_create_tables.sql` to `…05_add_photo_storage.sql`.
3. Go to **Authentication → Sign In / Providers → Email** and turn **off** "Confirm email." LogBook does not send emails, so accounts are ready to use as soon as they are created.

### 3. Connect the app to Supabase

1. Copy `src/MaintenanceTracker/Config/Secrets.example.xcconfig` to `Secrets.xcconfig` in the same folder.
2. In the Supabase dashboard, open **Project Settings → API** and fill in:
   * `SUPABASE_HOST`: the project URL **without** `https://` (for example, `abcd1234.supabase.co`)
   * `SUPABASE_ANON_KEY`: the `anon` public key

`Secrets.xcconfig` is listed in `.gitignore`, so keys are never committed.

## Running the App

### In the simulator

1. Open `src/MaintenanceTracker/MaintenanceTracker.xcodeproj` in Xcode. The Supabase Swift package downloads automatically.
2. Choose the **MaintenanceTracker** scheme and an iPhone simulator (for example, iPhone 17 Pro).
3. Press **⌘R**, then tap **Create Account** to get started.

### On an iPhone or iPad

1. Connect the device with a cable, and tap **Trust** on the device if asked.
2. On the device, turn on **Settings → Privacy & Security → Developer Mode** (the device restarts).
3. In Xcode, select the **MaintenanceTracker** target, open **Signing & Capabilities**, check **Automatically manage signing**, and choose your Apple ID as the **Team**.
4. Select the device at the top of Xcode and press **⌘R**.
5. If iOS says the developer is not trusted, open **Settings → General → VPN & Device Management**, tap your Apple ID, and tap **Trust**.

With a free Apple ID, the app needs to be reinstalled from Xcode every 7 days. Your data is stored in Supabase, so nothing is lost.

## Running the Tests

**Unit tests** (in Xcode, press **⌘U**, or from the terminal):

```
xcodebuild test -project src/MaintenanceTracker/MaintenanceTracker.xcodeproj \
  -scheme MaintenanceTracker \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:MaintenanceTrackerTests
```

**UI tests** run the main user flows against your Supabase project. Create a separate test account in the app first, then pass its email and password as environment variables:

```
TEST_RUNNER_LOGBOOK_TEST_EMAIL=<email> TEST_RUNNER_LOGBOOK_TEST_PASSWORD=<password> \
xcodebuild test -project src/MaintenanceTracker/MaintenanceTracker.xcodeproj \
  -scheme MaintenanceTracker \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:MaintenanceTrackerUITests
```

**Database checks** run against a local copy of the database (requires Docker and the Supabase CLI):

```
supabase start
psql "postgresql://postgres:postgres@127.0.0.1:55322/postgres" -v ON_ERROR_STOP=1 -f supabase/tests/database_checks.sql
```

Unit tests and database checks also run automatically on GitHub for every push and pull request. See the [test plan and results](docs/testing.md) for details.

## Repository Layout

```
docs/                     requirements, diagrams, and the test plan
meetings/                 meeting minutes
src/MaintenanceTracker/   the Xcode project
  MaintenanceTracker/
    App/                  app entry point, tabs, and notification handling
    Features/             one folder per screen (Garage, Vehicle Detail, Records, Reminders, Settings...)
    Components/           small reusable views
    Stores/               app state: who is signed in, and the user's garage data
    Services/             talking to Supabase, notifications, the saved copy, and CSV export
    Logic/                app rules with no screen code, such as reminder status
    Models/               vehicles, records, and reminders
    Theme/                colors and sizes
  MaintenanceTrackerTests/    unit tests
  MaintenanceTrackerUITests/  UI tests
supabase/
  migrations/             database tables, triggers, security rules, and functions
  tests/                  database checks
.github/workflows/        automated tests on GitHub
```

## Documentation

* [Final Software Requirements Specification](docs/software_requirements_specification_final.md)
* [Midterm Software Requirements Specification](docs/software_requirements_specification.md)
* [Test Plan and Results](docs/testing.md)
* [Project Proposal](docs/proposal-template.md)
