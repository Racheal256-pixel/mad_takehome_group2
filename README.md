# Skooly — Student Task Manager

**Skooly** is a Flutter mobile app built by **Group 2** to help students organize their academic tasks, track their completion progress, and manage their student profile.

## Features

- **Tasks Tab:** View academic tasks, add new tasks with **categories**, **priorities**, **due dates**, and **notes**, **search** and filter tasks, mark tasks as completed, delete tasks, view live Total & Completed counters, and see an empty-state message when no tasks remain.
- **Progress Tab:** Classic black, red, and white dashboard showing **Total**, **Completed**, and **Pending** task counts, an overall `LinearProgressIndicator` with percentage and milestones, priority/category breakdowns, and dynamic status messages.
- **Profile Tab:** Student profile view powered by a Dart `Map` *(customization and automated tests pending on `feat/profile-and-tests`)*.
- **Custom Theme & Shell:** Skooly branding, black/red/white `AppTheme`, and a 3-tab bottom navigation bar with a pending-task badge.

## How to Run

Make sure Flutter is installed, then run:

```bash
flutter pub get
flutter run
```

To run automated widget tests:

```bash
flutter test
```

## Screenshots

### Tasks Tab
![Tasks tab](screenshots/Tasks.png)

### Progress Tab
![Progress tab](screenshots/Progress.png)

### Progress Tab (Phone View)
![Progress Phone](screenshots/Progress-Phone.png)

### Profile Tab
![Profile tab](screenshots/Profile.png)

### Team Profile Screenshots
| Racheal | Jenipher | Vanessa |
|---------|----------|---------|
| ![Profile Racheal](screenshots/Profile-racheal.png) | ![Profile Jenipher](screenshots/Profile-jenipher.png) | ![Profile Van](screenshots/Profile-Van.png) |

## Group 2 Members & Contributions

| Name | Reg. No. | GitHub Username | Contribution |
|---|---|---|---|
| **Nalweyiso Racheal** *(Group Leader)* | `2025/DSC/0013/SS` | `@Racheal256-pixel` | Repository setup, Skooly branding & black/red/white `AppTheme`, navigation shell & shared task state (`feat/theme-and-shell`), Progress page classic UI polish (`feat/progress-page`), PR merges & README |
| **Namukwaya Vanessa** | `2025/DSC/0019/SS` | `@namukwayavanessa-hub` | Dynamic Progress dashboard with Total/Completed/Pending cards, `LinearProgressIndicator`, encouraging messages, and progress screenshot (`feat/progress-page`) |
| **Orishaba Jenipher** | `2025/DSC/0014/SS` | `@jenipherorishaba2-ship-it` | Tasks page upgrades: delete button, live Total & Completed counters, empty-state message, and Tasks screenshot (`feat/tasks-page`) |
| **Jimia** | `2024/DSC/0014/SS` | `@Jimia18` | Student Profile page using a `Map` with avatar & inline editing (`feat/profile-and-tests`) |
