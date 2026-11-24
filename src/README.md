# Logbook (Vehicle & Boat Maintenance Tracker)

Native iOS app for tracking maintenance on cars, trucks, boats, and other vehicles. Built with SwiftUI, with Supabase for sign-in and data storage.

## Requirements
- Xcode 26 or later
- iOS 26 simulator or device
- A Supabase project (free tier is fine)

## Setup
1. Open `src/MaintenanceTracker/MaintenanceTracker.xcodeproj` in Xcode. The Supabase Swift package downloads automatically.
2. Copy `src/MaintenanceTracker/Config/Secrets.example.xcconfig` to `Secrets.xcconfig` in the same folder.
3. Fill in `SUPABASE_HOST` and `SUPABASE_ANON_KEY` from the Supabase dashboard (Project Settings → API). Use the host only, without `https://`.
4. Choose the **MaintenanceTracker** scheme and an iPhone simulator, then press ⌘R.

`Secrets.xcconfig` is ignored by git, so keys never get committed.

## Project layout
```
MaintenanceTracker/
  App/       app entry point and root view
  Config/    reads Supabase settings from Info.plist
  Theme/     colors and sizes from the mockups
Config/      build settings (xcconfig) and Info.plist
MaintenanceTrackerTests/    unit tests (Swift Testing)
MaintenanceTrackerUITests/  UI tests
```

## Running tests
In Xcode press ⌘U, or from the terminal:
```
xcodebuild test -project src/MaintenanceTracker/MaintenanceTracker.xcodeproj \
  -scheme MaintenanceTracker \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```
