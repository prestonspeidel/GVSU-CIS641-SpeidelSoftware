# Overview

This document is the final Software Requirements Specification (SRS) for LogBook, the Vehicle & Boat Maintenance Tracker. LogBook is a native iOS app that gives owners one organized place to keep their cars, trucks, motorcycles, and boats, log the maintenance done on each one, and get reminded before the next service is due. This SRS describes what the finished app does and how well it must do it, explains how a business would adopt it, and traces each requirement to the diagrams created during the semester. It replaces the [midterm SRS](software_requirements_specification.md), which was written before the app was built.

# Software Requirements

This section lists the requirements for the finished app. Functional requirements describe what the app does, and non-functional requirements describe the qualities it must have, such as speed, security, and accessibility. Both are grouped by feature, and each requirement has a unique ID (FR for functional, NFR for non-functional) that is used in the traceability tables later in this document.

Since the midterm, the app moved from a planned web app to a native iOS app, and the requirements were rewritten to match what was built. The original midterm requirements map to the new IDs as follows:

| Midterm ID | Final ID(s) |
| :-------------: | :----------: |
| FR1 | FR7, FR8 |
| FR2 | FR16 |
| FR3 | FR18, FR19 |
| FR4 | FR23 |
| NFR1 | NFR1 (revised from web browsers to iOS) |
| NFR2 | NFR7 |
| NFR3 | NFR13 |
| NFR4 | NFR14 |

## Functional Requirements

### Accounts

| ID | Requirement |
| :-------------: | :----------: |
| FR1 | The app shall let a new user create an account with an email address and a password of at least 8 characters. |
| FR2 | The app shall let a user sign in with their email and password, and shall show an error message when either is incorrect. |
| FR3 | The app shall keep the user signed in on the device after the app is closed and reopened, until the user signs out. |
| FR4 | The app shall let a signed-in user change their password. |
| FR5 | The app shall let the user sign out after confirming, and shall then return to the Sign In screen. |
| FR6 | The app shall let the user permanently delete their account after typing "DELETE" to confirm, removing all of their vehicles, records, reminders, and photos. |

### Vehicle Management

| ID | Requirement |
| :-------------: | :----------: |
| FR7 | The app shall let the user add a vehicle of type car, truck, SUV, motorcycle, boat, or other, with a name and an optional year, make, model, VIN or hull ID, and notes. |
| FR8 | The app shall track each vehicle's usage as a current reading in miles or kilometers for road vehicles and in engine hours for boats. |
| FR9 | The app shall let the user represent each vehicle with a chosen symbol and color, or with a photo from the photo library or camera. |
| FR10 | The app shall show all active vehicles in a Garage list that can be searched by name, year, make, or model, filtered by type (All, Cars & Trucks, Boats, Motorcycles, Other), and sorted by Needs Attention, Name, Recently Serviced, or Year. |
| FR11 | The app shall let the user update a vehicle's current reading, and shall warn before saving a reading that is lower than the current one or more than 10,000 miles or kilometers (or 500 engine hours) higher. |
| FR12 | The app shall let the user attach one trailer to a boat, with its own service history and date-based reminders. |
| FR13 | The app shall let the user edit a vehicle's details after it is created. |
| FR14 | The app shall let the user archive a vehicle to hide it from the Garage while keeping its history, and restore it later. |
| FR15 | The app shall let the user delete a vehicle after a confirmation that states how many service records and reminders will also be deleted. |

### Maintenance Records

| ID | Requirement |
| :-------------: | :----------: |
| FR16 | The app shall let the user log a service with a title, a date, and an optional reading, cost, and notes. |
| FR17 | The app shall suggest service titles the user has entered before, so a repeat service can be logged with one tap. |
| FR18 | The app shall show each vehicle's service history grouped by year, with the total cost for each year, and shall let the user search it. |
| FR19 | The app shall let the user edit and delete service records, and shall offer an Undo option right after a service is logged. |
| FR20 | The app shall raise a vehicle's current reading automatically when a service is logged with a higher reading. |
| FR21 | The app shall show how much was spent on a vehicle in the current calendar year, including its trailer. |
| FR22 | The app shall let the user export one vehicle's service history as a CSV file, for example to give to a buyer. |

### Maintenance Reminders

| ID | Requirement |
| :-------------: | :----------: |
| FR23 | The app shall let the user create a reminder that is due on a date, at a reading, or at whichever of the two comes first. |
| FR24 | The app shall let the user make a reminder repeat every set number of months, every set distance or number of hours, or both. |
| FR25 | The app shall label each open reminder as Later, Upcoming (within 60 days or 2,000 miles / 50 hours), Due Soon (within 14 days or 500 miles / 10 hours), or Overdue. |
| FR26 | The app shall let the user mark a reminder complete, which creates the matching service record in the same step. |
| FR27 | When a repeating reminder is completed, the app shall propose the next due date and reading based on when the work was actually done, and shall create the next reminder once the user confirms. |
| FR28 | The app shall show an Upcoming tab that lists open reminders for all active vehicles grouped by status, with a badge showing how many are Due Soon or Overdue. |
| FR29 | The app shall show a status summary on each Garage card, such as "2 overdue," "Oil Change: 286 mi left," or "All caught up." |
| FR30 | The app shall let the user edit and delete reminders. |

### Notifications and Data

| ID | Requirement |
| :-------------: | :----------: |
| FR31 | The app shall send a notification at 9:00 AM a chosen number of days (1, 3, 7, or 14) before a reminder's due date, and another on the due date. |
| FR32 | The app shall send a notification right away when a newly saved reading makes a reminder Due Soon or Overdue. |
| FR33 | The app shall remind the user to update a vehicle's reading when it has a reading-based reminder and the reading has not been updated in 30 days, at most once every 30 days. |
| FR34 | The app shall let the user turn notifications on or off in Settings, and shall offer a link to the iOS Settings app when notification permission was denied. |
| FR35 | The app shall open the related vehicle when the user taps a notification. |
| FR36 | The app shall let the user export all of their vehicles, service history, and reminders as CSV files that open in Numbers and Excel. |

## Non-Functional Requirements

### Compatibility and Accessibility

| ID | Requirement |
| :-------------: | :----------: |
| NFR1 | The app shall run on iPhone and iPad with iOS 26 or later. |
| NFR2 | The app shall support both light mode and dark mode. |
| NFR3 | The app's text shall resize with the user's Dynamic Type setting. |
| NFR4 | Every button and form field shall have a label that VoiceOver reads aloud. |
| NFR5 | Every tappable control shall have a touch area of at least 44 by 44 points. |
| NFR6 | Body text shall have a contrast ratio of at least 4.5:1 against its background. |

### Performance

| ID | Requirement |
| :-------------: | :----------: |
| NFR7 | The app shall display the user's vehicles and maintenance records within three seconds under normal network conditions. |
| NFR8 | After the first sign-in on a device, the app shall show the user's saved data immediately at launch while fresh data loads in the background. |
| NFR9 | The app shall calculate reminder statuses on the device, so they are always current without contacting the server. |
| NFR10 | The app shall resize vehicle photos so the longest side is at most 1,024 pixels before uploading them. |
| NFR11 | The app shall keep no more than 60 notifications scheduled at once, choosing the soonest ones, to stay within the iOS limit of 64. |

### Security and Privacy

| ID | Requirement |
| :-------------: | :----------: |
| NFR12 | The app shall require at least 8 characters for passwords, and passwords shall be stored only in hashed form by the authentication service, never by the app. |
| NFR13 | The app shall require users to sign in before they can see any saved vehicle or maintenance information. |
| NFR14 | The system shall ensure that users can only view and change their own vehicles, records, reminders, and photos, enforced by the database rather than the app. |
| NFR15 | Vehicle photos shall be stored privately, and the links used to display them shall expire within one hour. |
| NFR16 | The app shall remove location and other metadata from photos before uploading them. |
| NFR17 | Data saved on the device shall stay encrypted after the phone restarts until it is first unlocked, and shall be deleted when the user signs out. |

### Reliability and Maintainability

| ID | Requirement |
| :-------------: | :----------: |
| NFR18 | Completing a reminder and creating its service record shall happen in a single database transaction, so either both are saved or neither is. |
| NFR19 | The database shall enforce data rules on its own, such as non-negative costs and readings and at most one trailer per boat, regardless of which client sends the data. |
| NFR20 | When the server cannot be reached, the app shall keep showing the user's saved data with an offline banner, and shall explain that changes need a connection instead of opening edit forms. |
| NFR21 | If a vehicle's photo fails to upload, the app shall still save the vehicle and tell the user that the photo was not saved. |
| NFR22 | The app shall show errors as short, plain-language messages, such as "Can't connect. Check your connection and try again." |
| NFR23 | The automated database checks shall run on GitHub for every push and pull request, and all unit tests shall pass in Xcode before changes are committed. |

# Change Management Plan

This section describes how a business would adopt LogBook. The plan assumes the customer is a company that keeps a fleet of service trucks and work boats, such as a marina, a landscaping company, or a utility contractor. Today, its maintenance history is spread across paper logs, shop invoices, and a shared spreadsheet that only one person keeps up to date. The company needs LogBook, but some employees are hesitant to change how they work. The plan covers how people will be trained, how the app will fit into the company's existing tools, and how problems will be found and fixed after launch.

## 1. Preparing for the Change

Adoption starts by making sure everyone understands why the company is changing and what will be different for them.

- **Executive sponsor.** A manager, such as the operations or fleet manager, sponsors the rollout. The sponsor explains the reasons for the change at a short all-hands meeting: missed oil changes and late trailer bearing service led to expensive repairs last season, and the shared spreadsheet is often out of date. Hearing this from a manager, rather than only from IT, shows that the change is a company priority.
- **Address the concerns directly.** Hesitant employees usually have three worries. The first is that it will take more time. Logging a service in LogBook takes about 30 seconds, which is faster than filling in a paper log, and suggested titles make a repeat service one tap. The second is that the current spreadsheet works. LogBook can export everything to CSV, so the spreadsheet can still be produced whenever it is needed. The third is "Will this be used to track me?" LogBook records vehicles and services, not employee locations or hours.
- **Champions.** One respected employee from each crew or dock is chosen as a LogBook champion. Champions get access two weeks early, help shape the training, and are the first person their coworkers ask for help.
- **Success measures.** Before launch, the company agrees on how success will be measured: the percentage of fleet vehicles entered in LogBook, the number of services logged per week, and the number of overdue reminders over time. The goal is for every active vehicle to be in LogBook within 30 days and for overdue reminders to steadily decrease.

## 2. Training

Training is short and hands-on, and it is built around the real tasks people do, not a tour of every screen.

- **Champion training (week 1).** Champions attend a one-hour session where they install the app, add two or three of their own vehicles, log a past service, create a repeating reminder, and practice Mark Complete. They give feedback on anything confusing before everyone else starts.
- **Crew training (week 2).** Each crew attends a 30-minute session led by its champion. Everyone signs in on their own phone during the session, and the session ends with each person logging a real service. People leave having already used the app, not just having watched it.
- **Quick-start guide.** A one-page guide covers the five most common tasks: adding a vehicle, updating mileage or engine hours, logging a service, adding a reminder, and completing a reminder. It is printed for the shop wall and shared as a PDF.
- **Help built into the app.** The app is designed to teach itself. Empty screens explain what to do next (an empty Garage says "Add your first vehicle" and "It takes about 30 seconds"), forms show which fields are required, and confirmation messages appear after each save.
- **Ongoing support.** For the first month, champions hold a 15-minute drop-in session each week. New employees receive the same 30-minute training as part of onboarding.

## 3. Integrating with the Company's Ecosystem

LogBook needs to fit the devices, accounts, and records the company already uses.

- **Devices and distribution.** LogBook runs on the iPhones and iPads the company already provides (iOS 26 or later). The company installs it through Apple Business Manager and its mobile device management (MDM) system, or during a pilot through TestFlight, so employees do not need to find it on their own.
- **Accounts.** Each employee signs in with their work email. Hosting, sign-in, and data storage are handled by Supabase, so the company does not need to run any servers. Row-level security in the database ensures each account only sees its own data.
- **Moving existing records in.** During the first two weeks, champions help enter each vehicle and its most important history, especially the last service of each type and any upcoming due dates. Entering the next due date as a reminder gives value right away, even before the full history is entered.
- **Connecting to existing tools.** Export All Data produces CSV files of vehicles, service history, and reminders that open directly in Excel, Numbers, or Google Sheets. Accounting can use the cost columns for budgeting, and managers can keep their existing reports. Per-vehicle history export also makes it easy to give a buyer a full service record when a truck or boat is sold.
- **Pilot before full rollout.** The rollout is phased: first one crew and its vehicles for two weeks, then half the fleet, then everyone. Each phase only begins after the previous one meets its success measures and any serious problems are fixed.

## 4. Resolving Discovered Issues

Problems will come up after launch, so there is a clear path from reporting an issue to delivering a fix.

- **Reporting.** Employees report problems to their champion or through a shared feedback form. Champions add each report as an issue in the project's GitHub repository with the steps to reproduce it, the device and iOS version, and a screenshot. Reports are never lost in email or conversation.
- **Triage and priority.** Issues are reviewed twice a week and given a priority:
  - **Critical** (data loss, cannot sign in, or one user can see another's data): fixed and released within 24 hours.
  - **High** (a main task such as logging a service does not work): fixed in the next weekly release.
  - **Normal** (confusing wording or a minor display problem): scheduled into an upcoming release.
- **Fixing and testing.** Each fix is made on its own branch and includes a test that reproduces the problem when one can be written. The unit tests are run in Xcode before each fix is committed, GitHub Actions runs the database checks on every push, and a fix is merged only after all tests pass (NFR23), so fixing one problem does not bring back an old one.
- **Releasing.** Fixes are released to the champions through TestFlight first, then to everyone. Each release includes short release notes in plain language, such as "Fixed: trailer reminders now show on the boat's Garage card."
- **Closing the loop.** The person who reported an issue is told when it is fixed. Patterns in the reports, such as several people struggling with the same screen, are treated as usability problems and become new or revised requirements.

## 5. Managing Future Changes to Requirements

New requests are expected once people use the app every day. One example is shared fleet accounts, where several employees can see the same vehicles. Each request is written as a change request that describes the need and who is asking for it. It is then reviewed against this SRS and either approved, scheduled, or declined with a reason. Approved changes are added to this SRS with new requirement IDs and linked in the traceability tables, so the document always matches the app.

# Traceability Links

This section links each software artifact created during the semester to the requirements it supports. Every artifact links to at least one requirement. Requirements that are not shown in any diagram are listed as TBD at the end of this section, since they were added after the diagrams were drawn.

## Use Case Diagram Traceability

| Artifact ID | Artifact Name | Requirement ID |
| :-------------: | :----------: | :----------: |
| [UseCase1](Use%20Case%20Diagram%201%20Vehicle%20Management.png) | Add Vehicle | FR7, FR8, FR9, FR12 |
| [UseCase2](Use%20Case%20Diagram%201%20Vehicle%20Management.png) | View Vehicle List | FR10, FR29, NFR7 |
| [UseCase3](Use%20Case%20Diagram%201%20Vehicle%20Management.png) | View Vehicle Details | FR11, FR21 |
| [UseCase4](Use%20Case%20Diagram%201%20Vehicle%20Management.png) | Edit Vehicle | FR13, FR14 |
| [UseCase5](Use%20Case%20Diagram%201%20Vehicle%20Management.png) | Delete Vehicle | FR15 |
| [UseCase6](Use%20Case%20Diagram%202%20Maintenance%20Management.png) | Add Maintenance Record | FR16, FR17, FR20 |
| [UseCase7](Use%20Case%20Diagram%202%20Maintenance%20Management.png) | Select Vehicle | FR16 |
| [UseCase8](Use%20Case%20Diagram%202%20Maintenance%20Management.png) | View Maintenance History | FR18, FR22 |
| [UseCase9](Use%20Case%20Diagram%202%20Maintenance%20Management.png) | Edit Maintenance Record | FR19 |
| [UseCase10](Use%20Case%20Diagram%202%20Maintenance%20Management.png) | Delete Maintenance Record | FR19 |
| [UseCase11](Use%20Case%20Diagram%202%20Maintenance%20Management.png) | View Upcoming Maintenance | FR25, FR28 |
| [UseCase12](Use%20Case%20Diagram%202%20Maintenance%20Management.png) | Set Next Maintenance Reminder | FR23, FR24, FR27, FR30 |
| [UseCase13](Use%20Case%20Diagram%202%20Maintenance%20Management.png) | Mark Maintenance Complete | FR26, FR27, NFR18 |

## Class Diagram Traceability

The [final class and object diagrams](Class%20and%20Object%20Diagrams.pdf) model the classes as they were built. The earlier [midterm class diagram](Vehicle%20%26%20Boat%20Maintenance%20Tracker.png) and [CRC card](CRC%20Card%20-%20Vehicle.png) are included because the User class appears only there.

| Artifact Name | Requirement ID |
| :-------------: | :----------: |
| [classVehicle](Class%20and%20Object%20Diagrams.pdf) | FR7, FR8, FR9, FR11, FR12, FR13, FR14, FR15, NFR19 |
| [classMaintenanceRecord](Class%20and%20Object%20Diagrams.pdf) | FR16, FR17, FR18, FR19, FR20, FR21 |
| [classMaintenanceReminder](Class%20and%20Object%20Diagrams.pdf) | FR23, FR24, FR25, FR26, FR27, FR30, NFR9 |
| [classGarageStore](Class%20and%20Object%20Diagrams.pdf) | FR10, FR16, FR19, FR20, FR26, FR28, FR29, NFR7, NFR18 |
| [classSessionStore](Class%20and%20Object%20Diagrams.pdf) | FR3, FR5, NFR13 |
| [classVehicleRepository](Class%20and%20Object%20Diagrams.pdf) | FR13, NFR14 |
| [objectDiagram](Class%20and%20Object%20Diagrams.pdf) | FR8, FR10, FR16, FR23, FR26, NFR13, NFR14 |
| [classUser (midterm class diagram)](Vehicle%20%26%20Boat%20Maintenance%20Tracker.png) | FR1, FR2, FR3, FR4, FR5, FR6, NFR12, NFR13, NFR14 |
| [crcVehicle](CRC%20Card%20-%20Vehicle.png) | FR7, FR8, FR13, FR18, FR19, FR25 |

## Activity Diagram Traceability

| Artifact ID | Artifact Name | Requirement ID |
| :-------------: | :----------: | :----------: |
| [Activity Diagram 1 Add a Vehicle.png](Activity%20Diagram%201%20Add%20a%20Vehicle.png) | Add a Vehicle | FR7, FR8, FR9, FR10, NFR21 |
| [Activity Diagram 2 Add a Maintenance Record.png](Activity%20Diagram%202%20Add%20a%20Maintenance%20Record.png) | Add a Maintenance Record | FR16, FR17, FR18, FR20 |

## Requirements Not Yet Linked to a Diagram

These requirements are implemented and tested (see the [test plan](testing.md)), but no diagram shows them yet.

| Requirement ID | Artifact |
| :-------------: | :----------: |
| FR31, FR32, FR33, FR34, FR35, FR36 | TBD |
| NFR1, NFR2, NFR3, NFR4, NFR5, NFR6 | TBD |
| NFR8, NFR10, NFR11 | TBD |
| NFR15, NFR16, NFR17 | TBD |
| NFR20, NFR22, NFR23 | TBD |

# Software Artifacts

This section links to every artifact created for the project, from the first proposal through the finished app and its test results.

**Planning and requirements**

* [Project Proposal](proposal-template.md)
* [Midterm Software Requirements Specification](software_requirements_specification.md)
* [Final Software Requirements Specification](software_requirements_specification_final.md) (this document)

**Use case diagrams**

* [Use Case Diagram 1: Vehicle Management](Use%20Case%20Diagram%201%20Vehicle%20Management.png)
* [Use Case Diagram 2: Maintenance Management](Use%20Case%20Diagram%202%20Maintenance%20Management.png)

**Activity diagrams**

* [Activity Diagram 1: Add a Vehicle](Activity%20Diagram%201%20Add%20a%20Vehicle.png)
* [Activity Diagram 2: Add a Maintenance Record](Activity%20Diagram%202%20Add%20a%20Maintenance%20Record.png)

**Structural modeling**

* [CRC Card: Vehicle](CRC%20Card%20-%20Vehicle.png)
* [Midterm Class Diagram](Vehicle%20%26%20Boat%20Maintenance%20Tracker.png)
* [Final Class and Object Diagrams, with Method Contracts](Class%20and%20Object%20Diagrams.pdf)

**Implementation and testing**

* [Source Code (iOS app)](../src/MaintenanceTracker)
* [Database Schema and Security Rules](../supabase/migrations)
* [Test Plan and Results](testing.md)
* [Setup and Run Instructions](../README.md)
