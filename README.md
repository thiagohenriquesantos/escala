# Escala

#### Video Demo: [Add the YouTube URL after recording the demo]

**Author:** Thiago Henrique de Araújo Colman Santos  
**GitHub:** [thiagohenriquesantos](https://github.com/thiagohenriquesantos)  
**Repository:** https://github.com/thiagohenriquesantos/escala

## Description

Escala is a native iOS application for organizing people, community activities, and volunteer responsibilities. It is designed for small communities, volunteer groups, associations, and organizations that need a straightforward way to coordinate events and know who is responsible for each task.

Small groups often coordinate activities through spreadsheets, messaging applications, and informal notes. As information becomes spread across different places, it can be difficult to keep participant details current, see upcoming activities, avoid assigning the same person twice, or review who participated in a completed event. Escala brings these tasks together in one application.

The app is built with Swift and SwiftUI and stores its data locally with SwiftData. Its core features do not require an account, a remote server, or an internet connection. The initial release is intended for one organizer using one iOS device; cloud synchronization and multi-user collaboration are outside the current scope.

## Features

### People

The People section supports creating, viewing, editing, searching, filtering, activating, deactivating, and deleting community members. A person's name is required. Email and phone number are optional, and a supplied email address is validated before saving. Deactivating a person preserves the person's existing participation records while preventing new assignments.

### Activities

The Activities section lets an organizer create and manage events. Each activity has a title, optional description and location, a start date and time, an end date and time, and a status. Activities can be Scheduled, Completed, or Cancelled. The app requires a title and verifies that the end date and time are later than the start date and time.

### Assignments

Assignments connect a Person to an Activity and record the person's role, such as Coordinator, Reception, or Support. A person can participate in multiple activities, but the same person cannot be assigned more than once to the same activity. Only active people and scheduled activities can receive new assignments. Assignments for completed or cancelled activities are retained for historical reference and are protected from modification or deletion by the assignment rules.

### Dashboard

The Dashboard calculates an overview from the existing records. It displays the number of active people, upcoming scheduled activities, activities in the current calendar week, and upcoming activities that do not yet have assignments. It also shows a short list of upcoming activities and items that may need the organizer's attention.

### History

The History section presents completed activities. It supports All Time, Last 30 Days, Last 90 Days, and This Year filters, plus search by activity title, description, or location. Summary metrics include completed activities, total participations, and unique participants. Opening a completed activity displays its date, time, location, description, participants, and their assigned roles.

## Technology and Requirements

- Swift (the Xcode project is configured for Swift language mode 5.0).
- SwiftUI for the native user interface.
- SwiftData for local data persistence and relationships.
- XCTest and XCUITest for automated unit and UI tests.
- Xcode on macOS.
- iOS 17.6 or later for the application target.

The project has no external package dependencies, API keys, environment variables, or backend service requirements. It is configured for iPhone and iPad. A simulator or a compatible physical device can be used to run the app.

## Setup and Running

1. Clone the repository:

   ```bash
   git clone https://github.com/thiagohenriquesantos/escala.git
   ```

2. Move into the project directory:

   ```bash
   cd escala
   ```

3. Open the Xcode project:

   ```bash
   open Escala.xcodeproj
   ```

4. In Xcode, select the `Escala` scheme and choose an iPhone or iPad simulator running iOS 17.6 or later.

5. Build the application with **Product > Build** or `Command + B`.

6. Run the application with **Product > Run** or `Command + R`.

On its first launch, Escala opens with its main tab navigation. The app does not include a preloaded community or sample account; the organizer can start by adding people and activities.

## Using the Application

Start in **People** and add the members who may take part in community activities. Add a name and, when available, an email address or phone number. Keep a member active to make that person available for new assignments; deactivate the member when they should no longer be scheduled.

Open **Activities** to create an event. Enter its title, optional description and location, and the start and end date and time. Leave the status as Scheduled when the activity is being organized. Once the event has taken place, change its status to Completed so it can be reviewed in History. Use Cancelled when the event will not take place.

Open **Assignments** to connect an active person to a scheduled activity and enter the responsibility they will perform. The app prevents duplicate person/activity assignments and validates the selection before saving. An assignment can be edited or deleted while its activity is scheduled. When an activity is completed or cancelled, its assignments remain available for historical consultation.

Use **Dashboard** to review the current state of the community and identify upcoming activities without assigned people. Use **History** to review completed events, filter them by period, search for a specific activity, and inspect the people and roles recorded for that event.

## Architecture and Data Model

Escala uses a lightweight Model-View-ViewModel organization. SwiftUI views present the interface, view models coordinate presentation operations and filtering, and service types contain reusable validation, assignment, and statistics rules. The SwiftData model container is configured in `EscalaApp.swift`.

The persistent model has three entities:

- `Person` stores member contact information, active status, creation date, and its assignments.
- `Activity` stores event information, schedule, status, creation date, and its assignments.
- `Assignment` links one person to one activity and stores the assigned role and creation date.

The `Assignment` entity represents the many-to-many relationship between people and activities. SwiftData relationships use cascade deletion so that permanently deleting a person or activity also removes the dependent assignments. Deactivation is available when the organizer wants to retain a person's history instead of deleting that person.

## Project Structure

- `Escala/EscalaApp.swift` configures the app entry point and SwiftData model container.
- `Escala/Models/Person.swift`, `Activity.swift`, and `Assignment.swift` define the persistent entities.
- `Escala/Services/ValidationService.swift` validates people and activity input; `AssignmentService.swift` enforces assignment rules; `StatisticsService.swift` calculates dashboard and history summaries.
- `Escala/ViewModels/` contains `PeopleViewModel.swift`, `ActivitiesViewModel.swift`, `AssignmentViewModel.swift`, `DashboardViewModel.swift`, and `HistoryViewModel.swift`.
- `Escala/Views/RootTabView.swift` defines the five main tabs.
- `Escala/Views/People/` contains the people list and person form.
- `Escala/Views/Activities/` contains the activities list and activity form.
- `Escala/Views/Assignments/` contains the assignment list and assignment form.
- `Escala/Views/Dashboard/DashboardView.swift` displays the dashboard.
- `Escala/Views/History/` contains the completed activity history and detail screen.
- `Escala/Views/Components/` contains reusable rows, metric cards, and placeholder UI.
- `EscalaTests/` contains unit tests for validation, assignment rules, statistics, and SwiftData persistence.
- `EscalaUITests/` contains UI tests for app launch and tab navigation.
- `Escala.xcodeproj/` contains the Xcode project configuration.

## Testing

In Xcode, select the `Escala` scheme and run **Product > Test** or press `Command + U`. The unit test target covers input validation, assignment constraints, dashboard and history calculations, and SwiftData relationships and cascade deletion. The UI test target checks that the app launches and that the main tabs can be opened. The tests use an in-memory SwiftData container where persistence tests need an isolated store, so they do not modify the app's regular local data.

## AI Assistance

ChatGPT was used as a development assistant during this project. It helped brainstorm and scope the idea, discuss the SwiftUI and SwiftData architecture, draft and explain parts of the implementation, suggest validation and test cases, interpret Xcode errors, and prepare documentation. I integrated the suggestions into the project, ran the application and tests in Xcode, and made decisions about the final scope and behavior. Some implementation and test code was substantially AI-assisted; this assistance is acknowledged in source-code comments where applicable. I am responsible for the final project and for understanding the code I submit.

## Future Improvements

Possible future improvements include exporting schedules, adding optional notifications, supporting multiple organizers, and synchronizing data across devices. These features were intentionally left out of this first version to keep the application focused on its core offline workflow.
