# Problem Solver Coach

A Flutter app that walks you through solving a problem step by step, then helps you track your progress until it is solved.

## How it works

1. **Describe** the problem.
2. **Find the causes** and list each one.
3. **Compare solutions.** For each idea you rate how much it helps and how hard it is. The app scores it and marks the best one.
4. **Make an action plan.** Pick a solution and break it into small steps.
5. **Track progress.** Tick off steps, then mark the problem as solved and write down what you learned.

## Features

- Guided 4-step form built with Flutter's `Stepper`
- Solution scoring (impact divided by effort)
- Progress bar and checklist for each action plan
- Open / Solved filter and summary stats
- Swipe to delete, with an undo option
- Data saved on the device, so it is still there when you reopen the app
- Light and dark mode that follow the phone settings
- Unit tests for the scoring, progress, and save/load logic

## Built with

- Flutter and Dart
- `shared_preferences` for local storage
- `ChangeNotifier` and `ListenableBuilder` for state management

## Project structure

```
lib/
  main.dart                    App start and theme
  models/problem.dart          Problem, Solution, and ActionStep classes
  services/problem_store.dart  Saves, loads, and updates problems
  screens/                     Home, new problem, and detail screens
  widgets/problem_card.dart    Card shown in the list
test/problem_test.dart         Unit tests
pubspec.yaml                   Project settings and packages
setup.bat                      One-time setup for Windows
```

## Run it

1. Install Flutter: https://docs.flutter.dev/get-started/install
2. Clone or download this repository.
3. On Windows, double-click `setup.bat` once. It creates the platform folders, downloads the packages, and runs the tests.
   On Mac or Linux, run these commands instead:
   ```
   flutter create --platforms=android,web .
   flutter pub get
   flutter test
   ```
4. Open the folder in VS Code and press F5, or run `flutter run`.

## What I learned

- Splitting an app into models, services, and screens
- Managing state without a large package
- Saving data locally with JSON
- Building forms with validation

## Next steps

- Edit an existing problem
- Reminders for unfinished action steps
- Export a solved problem as a summary

## Live Demo
https://popomompe.github.io/problem-solver-coach/

## Screenshots
<img width="1920" height="1080" alt="Screenshot (200)" src="https://github.com/user-attachments/assets/c2b38d3c-770f-4c95-85e4-0b555d3fba58" />
<img width="1920" height="1080" alt="Screenshot (199)" src="https://github.com/user-attachments/assets/9a4ea299-a592-4928-8f41-32df10886cd9" />
<img width="1920" height="1080" alt="Screenshot (197)" src="https://github.com/user-attachments/assets/ad1a79fc-5434-4c02-9b18-3018f707cfb1" />



