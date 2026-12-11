---
layout: default
title: Vehicle & Boat Maintenance Tracker
---

# Vehicle & Boat Maintenance Tracker

### CIS 641 - Systems Analysis and Design

**Developer:** Preston Speidel

## Project Overview

LogBook, the Vehicle & Boat Maintenance Tracker, is a native iOS app that helps people keep track of maintenance for their cars, trucks, motorcycles, and boats.

Users add their vehicles, log maintenance and repairs with dates, costs, and notes, and set reminders that are due by date, mileage, or engine hours, whichever comes first. The app shows what is upcoming or overdue, sends a notification before service is due, and keeps everything synced across the user's devices.

The goal is to keep everything organized in one place instead of relying on paper receipts and memory to know when something was last serviced.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/garage.png" width="180" alt="Garage"><br>Garage</td>
    <td align="center"><img src="docs/screenshots/info.png" width="180" alt="Boat details"><br>Boat Details</td>
    <td align="center"><img src="docs/screenshots/info-page.jpeg" width="180" alt="Vehicle info"><br>Vehicle Info</td>
    <td align="center"><img src="docs/screenshots/boat-trailer.jpeg" width="180" alt="Trailer"><br>Trailer</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/log-service.jpeg" width="180" alt="Log Service"><br>Log Service</td>
    <td align="center"><img src="docs/screenshots/add-reminder.jpeg" width="180" alt="Add Reminder"><br>Add Reminder</td>
    <td align="center"><img src="docs/screenshots/upcoming.jpeg" width="180" alt="Upcoming"><br>Upcoming</td>
    <td align="center"><img src="docs/screenshots/settings.jpeg" width="180" alt="Settings"><br>Settings</td>
  </tr>
</table>

## Features

- Create an account and sign in; data syncs across devices
- Add and manage cars, trucks, SUVs, motorcycles, boats, and other vehicles
- Track mileage, kilometers, or engine hours
- Attach a trailer to a boat, with its own service history
- Log maintenance with dates, costs, and notes, grouped by year with yearly totals
- Set one-time or repeating reminders by date, mileage, or engine hours
- Mark maintenance complete, which logs the service and schedules the next one
- Get notifications before maintenance is due
- View saved data offline, and export everything to spreadsheet (CSV) files

## Technologies

- **App:** Swift and SwiftUI for iOS 26 (iPhone and iPad)
- **Backend:** Supabase for sign-in, the Postgres database, and photo storage
- **Testing:** Swift Testing, XCTest UI tests, SQL database checks, and GitHub Actions

## Project Documentation

Below are the documents and diagrams I've created throughout the project.

### Requirements

- [Final Software Requirements Specification](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/software_requirements_specification_final.md)
- [Midterm Software Requirements Specification](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/software_requirements_specification.md)
- [Project Proposal](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/proposal-template.md)

### Use Case Diagrams

- [Vehicle Management Use Case Diagram](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/Use%20Case%20Diagram%201%20Vehicle%20Management.png)
- [Maintenance Management Use Case Diagram](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/Use%20Case%20Diagram%202%20Maintenance%20Management.png)

### Activity Diagrams

- [Add a Vehicle Activity Diagram](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/Activity%20Diagram%201%20Add%20a%20Vehicle.png)
- [Add a Maintenance Record Activity Diagram](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/Activity%20Diagram%202%20Add%20a%20Maintenance%20Record.png)

### Structural Modeling

- [Vehicle CRC Card](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/CRC%20Card%20-%20Vehicle.png)
- [Midterm Class Diagram](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/Vehicle%20%26%20Boat%20Maintenance%20Tracker.png)
- [Final Class and Object Diagrams, with Method Contracts](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/Class%20and%20Object%20Diagrams.pdf)

### Implementation and Testing

- [Installation and Run Instructions](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/README.md)
- [Source Code](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/tree/main/src/MaintenanceTracker)
- [Database Schema and Security Rules](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/tree/main/supabase/migrations)
- [Test Plan and Results](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/blob/main/docs/testing.md)

### Meeting Minutes

- [Weekly Progress Notes (Meeting Minutes)](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware/tree/main/meetings)

## Project Status

The app is complete. It runs on iPhone and iPad, and it has been tested in the simulator and on a real iPhone. The final requirements, change management plan, and traceability between requirements and diagrams are in the final Software Requirements Specification.

## GitHub Repository

[View Project Repository](https://github.com/prestonspeidel/GVSU-CIS641-SpeidelSoftware)
