# Sudoku

A Sudoku game built with Flutter.

## Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) ≥ 3.0.0

### Running the app

```bash
flutter pub get
flutter run
```

### Running tests

```bash
flutter test
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── sudoku_board.dart     # Puzzle generation, validation and game logic
├── screens/
│   └── game_screen.dart      # Main game screen
└── widgets/
    ├── sudoku_grid.dart       # 9×9 interactive grid
    └── number_pad.dart        # Digit input pad (1–9 + erase)
test/
└── sudoku_board_test.dart     # Unit tests for game logic
```

## Features

- Randomly generated Sudoku puzzles
- Cell selection with row/column/box highlighting
- Real-time conflict detection (errors shown in red)
- Number pad for digit entry and erase
- Victory dialog with option to start a new game