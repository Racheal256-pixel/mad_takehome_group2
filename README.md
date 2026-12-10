# StudyFlow — Student Task Manager

**StudyFlow** is a Flutter mobile app built by **Group 2** to help students organize their academic tasks, track their completion progress, and manage their student profile.

## Features

- **Tasks Tab:** View academic tasks, add new tasks, and mark tasks as completed *(task deletion, live task counters, and empty-state message in progress on `feat/tasks-page`)*.
- **Progress Tab:** Responsive green-and-white frosted-glass dashboard showing **Total**, **Completed**, and **Pending** task counts, a `LinearProgressIndicator` with completion percentage, and dynamic encouraging messages.
- **Profile Tab:** Student profile displaying Name, Student ID, Course, and Year of Study using a Dart `Map`, with information cards, icons, Edit Profile functionality, and an optional avatar image URL.
- **Custom Theme & Shell:** StudyFlow branding, green-and-white `AppTheme`, and a 3-tab bottom navigation bar with a pending-task badge.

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

### Progress Tab
![Progress tab](screenshots/progress.png)

*(Screenshots for `screenshots/tasks.png` and `screenshots/profile.png` will be added once their feature branches are merged.)*

## Group 2 Members & Contributions

| Name | Reg. No. | GitHub Username | Contribution |
|---|---|---|---|
| **Nalweyiso Racheal** *(Group Leader)* | `2025/DSC/0013/SS` | `@Racheal256-pixel` | Repository setup, StudyFlow branding & green/white `AppTheme`, navigation shell & shared task state (`feat/theme-and-shell`), Progress page glassmorphism polish (`feat/progress-page`), PR merges & README |
| **Namukwaya Vanessa** | `2025/DSC/0019/SS` | `@namukwayavanessa-hub` | Dynamic Progress dashboard with Total/Completed/Pending cards, `LinearProgressIndicator`, encouraging messages, and progress screenshot (`feat/progress-page`) |
| **Orishaba Jenipher** | `2025/DSC/0014/SS` | `@jenipherorishaba2-ship-it` | Tasks page upgrades: delete button, live Total & Completed counters, empty-state message, and Tasks screenshot (`feat/tasks-page`) |
| **Jimia Kideni** | `2024/dsc/0041/ss` | `@Jimia18` | Student Profile page using a Dart `Map`, profile information cards with icons, Edit Profile functionality, optional avatar image URL, widget tests in `test/widget_test.dart`, and Profile screenshot (`feat/profile-and-tests`) |