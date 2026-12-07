# Section C: Group Practical Project

## Student Task Manager: a Flutter mobile application (40 marks)

| | |
|---|---|
| **Project type** | Group practical project |
| **Technology** | Dart and Flutter |
| **Development environment** | Visual Studio Code |
| **Submission** | One GitHub repository link per group. The Readme Should contain a list of all your Group members and their registration numbers |
| **Total marks** | 40 |
| **Submission date** | 11th December 2026 5:00 pm |

---

## 1. Project description

Your group has been given a starter Flutter application called **Student Task Manager**. It helps students organise their academic work.

The starter app already works. It:

- shows three sample academic tasks
- has a text field and an **Add Task** button for adding new tasks
- lets you tick a checkbox to mark a task as completed
- has three tabs at the bottom of the screen: **Tasks**, **Progress** and **Profile**

As a group, you will get the starter project from GitHub, run it, understand how the code works, and then improve it by adding the required features and customising the app to make it your own.

The code is organised into folders, like a standard Flutter project (see [section 7](#7-project-structure)). Look for the `TODO` comments in each file, which mark where your new features go.

## 2. Concepts you must demonstrate

| Concept | Where it appears in the app |
|---|---|
| Variables and data types | Task names (`String`), counts (`int`), completion status (`bool`) |
| Lists and Maps | Storing tasks (List) and profile details (Map) |
| Functions | Adding, completing, deleting and counting tasks |
| If statements and loops | Checking whether tasks are completed; displaying and counting tasks |
| Classes | The `Task` class in `lib/models/task.dart` |
| Widgets and StatefulWidget | Building the pages and updating them when tasks change |
| Organising code | Separate files and folders for models, pages and widgets |
| TextField, buttons, Checkbox, navigation tabs | Entering, adding, deleting and completing tasks; moving between pages |

## 3. Group organisation

1. Work in your existing class Groups.
2. Choose a **group leader**, who will fork the starter repository and add every other member as a **collaborator** on GitHub.
3. Share out the work so that **every member writes code** and makes commits from their own GitHub account. A suggested split:

   | Area | Suggested responsibility |
   |---|---|
   | Tasks tab | Delete button and empty task message |
   | Progress tab | Task counters, progress bar and progress messages |
   | Profile tab | The user's profile using a Map |
   | Design and testing | Colours, spacing, icons, testing and screenshots |
   | Documentation | README.md and group contribution table |

4. Meet regularly, help each other, and review each other's code before it is merged.

---

## 4. Tasks

### Task 1: Set up the project

1. The group leader opens the starter repository on GitHub and **forks** it.
2. The group leader adds all members as collaborators (**Settings → Collaborators**).
3. Every member **clones** the group repository to their own computer and opens it in VS Code:
   ```bash
   git clone https://github.com/<leader-username>/student-task-manager.git
   ```
4. Every member runs the app:
   ```bash
   flutter pub get
   flutter run
   ```
5. Explore the app and read the code together, starting with `lib/main.dart` and `lib/pages/home_page.dart`.

### Task 2: Required features

1. **Delete tasks:** add a delete button to each task so users can remove tasks they no longer need.
2. **Task counter:** display the total number of tasks.
3. **Completed tasks:** display the number of completed tasks.
4. **Empty task message:** when there are no tasks, display a message such as *"No tasks available. Add a new task!"*

### Task 3: Customise the tabs

| Tab | What it is now | What you should do |
|---|---|---|
| **Tasks** | The working task list | Add the features from Task 2 |
| **Progress** | A simple starter page | Make it a useful progress page, for example with task counts, tasks remaining, a progress bar (`LinearProgressIndicator`) and a message when all tasks are done |
| **Profile** | The profile of the person using the app (the account owner), stored in a `Map` | Show the user's own details, for example name, student ID, course and year of study. You could add a profile picture or let the user edit their details |

**Optional:** add an extra tab of your own, for example a Timetable, Notes or Deadlines tab. Create it as a new file in `lib/pages/` and follow the steps in the `TODO` in `home_page.dart`. If you build a piece of interface you use more than once, put it in `lib/widgets/`.

### Task 4: Improve the user interface

Make the app attractive and easy to use with suitable colours, spacing, icons, fonts and styling. Be creative: your app should look different from the starter app and from other groups' apps.

### Task 5: Test the application

Check that:

- [ ] Users can add new tasks and mark them as completed
- [ ] Users can delete tasks
- [ ] The task counters update correctly after adding, completing and deleting
- [ ] The empty task message appears when all tasks are deleted
- [ ] Every tab opens and displays correctly
- [ ] The automated tests pass:
  ```bash
  flutter test
  ```

### Task 6: GitHub collaboration and submission

1. Commit regularly, with clear messages, for example `Add delete button to task list`.
2. Every member must commit from their **own** GitHub account. Your commit history is used to check each member's contribution.
3. Push all work to the group repository before the submission date.
4. Replace this README with your own. It must include:
   - the app name and a short description
   - a list of features, including what you added
   - how to run the app
   - at least **three screenshots** (for example the Tasks, Progress and Profile tabs), saved in the `screenshots/` folder:
     ```markdown
     ![Tasks tab](screenshots/tasks.png)
     ```
   - a **group contribution table** listing each member's name, GitHub username and what they did
5. Submit **one** GitHub repository link per group.

---

## 5. Assessment rubric (40 marks)

| Assessment area | What we look for | Marks |
|---|---|:---:|
| Project setup | Repository forked, collaborators added, app runs | 3 |
| Delete task feature | Each task can be deleted and the list updates correctly | 5 |
| Task counters | Total and completed counts are correct and update instantly | 5 |
| Empty task message | A clear message appears when there are no tasks | 3 |
| Tab customisation | Progress and Profile tabs are useful, complete and go beyond the starter pages | 6 |
| User interface | Good use of colour, spacing, icons and styling; app looks original | 5 |
| Functionality and testing | No errors or crashes; all features work; tests pass | 4 |
| GitHub collaboration | Regular, clear commits from every member | 5 |
| README documentation | Complete README with screenshots and contribution table | 4 |
| **Total** | | **40** |

> **Individual contribution:** this is a group project, but each member is expected to contribute fairly. Commit history and contribution table will be used to determine individual marks.

## 6. Expected deliverables

- A working Flutter application with all required features
- Updated Dart source code in the group repository
- A complete README.md with at least three screenshots and a group contribution table
- One GitHub repository link per group

## 7. Project structure

```
student-task-manager/
├── lib/
│   ├── main.dart              <- where the app starts
│   ├── models/
│   │   └── task.dart          <- the Task class (title + isCompleted)
│   ├── pages/
│   │   ├── home_page.dart     <- holds the task list and the bottom tabs
│   │   ├── tasks_page.dart    <- Tab 1: task list and Add Task form
│   │   ├── progress_page.dart <- Tab 2: progress (starter page)
│   │   └── profile_page.dart  <- Tab 3: user profile (starter page)
│   └── widgets/
│       └── task_tile.dart     <- one task card, reused for every task
├── assets/                <- images or icons you may add
├── screenshots/           <- your app screenshots
├── test/
│   └── widget_test.dart   <- automated tests
├── pubspec.yaml
├── README.md
└── .gitignore
```
