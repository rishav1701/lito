# Lito — Personal Productivity App

Lito is a premium, dark-themed productivity workspace designed to help users organize their daily routines and build long-term consistency. The core idea is to combine fluid task management, habit building (with streak mechanics), and detailed productivity analytics into a single cohesive, high-performance local application.

Built using Flutter, Lito adopts **Clean Architecture** patterns, **Riverpod** for robust state management, and **Drift (sqlite)** for offline-first local persistence.

---

## Architecture

```
┌─────────────────────────────────────────────────┐
│                 Presentation                     │
│   Screens · Widgets · Providers (Riverpod)       │
├─────────────────────────────────────────────────┤
│                   Domain                         │
│      Models · Enums · Business Logic             │
├─────────────────────────────────────────────────┤
│                    Data                          │
│   Repositories · DAOs · Drift Database           │
├─────────────────────────────────────────────────┤
│                    Core                          │
│  Theme · Utils · Widgets · Services              │
└─────────────────────────────────────────────────┘
```

## Features

### Task Management
- Full CRUD with modal bottom sheet form
- Priority levels (High / Medium / Low) with colored badges
- Due date picker with overdue highlighting
- Reminder scheduling via local notifications
- Swipe-to-delete and swipe-to-archive
- Filter chips: All / Pending / Completed / Overdue
- Animated circular checkbox with strikethrough

### Habit Tracking
- Daily and weekly habit frequencies
- One-tap completion with animated feedback
- Streak calculation (current + longest)
- Consistency percentage tracking
- 24 icon options + 8 color presets
- Color-accented habit cards with progress rings

### Dashboard
- Time-based greeting header
- Summary cards: Due Today, Habits Done, Active Streaks, Overdue
- Horizontal scroll for today's focus tasks
- Quick habit check-in section
- Quick Add FAB (Task or Habit)

### Analytics
- 30-day task completion bar chart (fl_chart)
- Priority breakdown donut chart
- Average completion time metric
- Per-habit GitHub-style contribution heatmap (CustomPainter)
- Streak and consistency stats per habit

---

## Folder Structure

```
lib/
├── main.dart                              # App entry point
├── app.dart                               # GoRouter + MaterialApp
│
├── core/
│   ├── theme/
│   │   ├── app_theme.dart                 # Material 3 dark theme
│   │   ├── app_colors.dart                # Color palette
│   │   └── app_typography.dart            # Inter font type scale
│   ├── utils/
│   │   ├── app_strings.dart               # All user-facing strings
│   │   ├── date_utils.dart                # Date formatting helpers
│   │   └── streak_calculator.dart         # Pure streak functions
│   ├── widgets/
│   │   ├── priority_badge.dart            # Colored priority pill
│   │   ├── progress_ring.dart             # CustomPainter arc ring
│   │   └── empty_state_widget.dart        # Reusable empty state
│   └── services/
│       └── notification_service.dart      # Local notifications
│
├── data/
│   ├── database/
│   │   ├── app_database.dart              # Drift DB + DAOs
│   │   ├── app_database.g.dart            # (generated)
│   │   ├── tables/
│   │   │   ├── tasks_table.dart           # Tasks schema
│   │   │   └── habits_table.dart          # Habits schema
│   │   └── daos/
│   │       ├── tasks_dao.dart             # Task queries
│   │       ├── tasks_dao.g.dart           # (generated)
│   │       ├── habits_dao.dart            # Habit queries
│   │       └── habits_dao.g.dart          # (generated)
│   └── repositories/
│       ├── task_repository.dart            # Task DB ↔ domain mapping
│       └── habit_repository.dart          # Habit DB ↔ domain mapping
│
├── domain/
│   ├── models/
│   │   ├── task.dart                      # Task data class
│   │   └── habit.dart                     # Habit data class
│   └── enums/
│       ├── priority.dart
│       ├── habit_frequency.dart
│       └── task_status.dart
│
└── presentation/
    ├── shell/
    │   └── main_shell.dart                # Bottom nav shell
    ├── dashboard/
    │   ├── dashboard_screen.dart          # Main dashboard tab
    │   └── dashboard_provider.dart        # Dashboard state
    ├── tasks/
    │   ├── tasks_screen.dart              # Task list with filters
    │   ├── task_detail_screen.dart        # Task detail view
    │   ├── add_edit_task_sheet.dart        # Task creation/edit modal
    │   └── tasks_provider.dart            # Task state + actions
    ├── habits/
    │   ├── habits_screen.dart             # Habit list
    │   ├── add_edit_habit_sheet.dart       # Habit creation/edit modal
    │   └── habits_provider.dart           # Habit state + actions
    └── analytics/
        ├── analytics_screen.dart          # Charts + heatmaps
        └── analytics_provider.dart        # Analytics computations
```

---

## Setup & Run

### 1. Install Dependencies
Install all required package dependencies:
```bash
flutter pub get
```

### 2. Generate Drift Database Code
Generate local database helpers and schemas:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. Configure API Keys & Secrets
To keep Firebase API keys secure and excluded from version control, they are loaded dynamically at compile time:
1. **App Secrets**: Copy the secrets template and replace the placeholder values with your Firebase Project API keys:
   ```bash
   cp secrets.json.example secrets.json
   ```
2. **Android Configuration**: Copy the Android Firebase template and replace the placeholder API key and project info:
   ```bash
   cp android/app/google-services.json.example android/app/google-services.json
   ```

### 4. Run the Application
* **Command Line**:
  Pass the secrets file using the `--dart-define-from-file` parameter:
  ```bash
  flutter run --dart-define-from-file=secrets.json
  ```
* **VS Code**:
  Open the project and press `F5` or go to the debug panel. The preconfigured `.vscode/launch.json` will automatically supply the secrets configuration.
* **Android Studio / IntelliJ**:
  Select the configured `main.dart` run configuration from the dropdown and run/debug. The arguments are automatically passed.

---

## Code Generation

The following files are **auto-generated** and must **not** be manually edited:

| File | Generator |
|------|-----------|
| `app_database.g.dart` | `drift_dev` |
| `tasks_dao.g.dart` | `drift_dev` |
| `habits_dao.g.dart` | `drift_dev` |

Run `dart run build_runner build --delete-conflicting-outputs` after any changes to:
- Table definitions (`*_table.dart`)
- DAO classes (`*_dao.dart`)
- Database class (`app_database.dart`)

---

## Database Migrations

Drift uses `schemaVersion` in `app_database.dart` to track schema changes:

```dart
@override
int get schemaVersion => 1;

@override
MigrationStrategy get migration {
  return MigrationStrategy(
    onCreate: (Migrator m) async => await m.createAll(),
    onUpgrade: (Migrator m, int from, int to) async {
      // Add migration steps here when bumping schemaVersion
    },
  );
}
```

When adding columns or tables:
1. Increment `schemaVersion`
2. Add migration logic in `onUpgrade`
3. Re-run code generation

---

## Notification Setup

### Android

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

### iOS

Add to `ios/Runner/Info.plist`:

```xml
<key>UIBackgroundModes</key>
<array>
  <string>fetch</string>
  <string>remote-notification</string>
</array>
```

---

## Known Limitations & Roadmap

### Current Limitations
- Data is stored locally only (no cloud sync)
- No home screen widgets
- No data export/import
- Single user (no authentication)

### Roadmap
- [ ] Cloud sync (Firebase / Supabase)
- [ ] Home screen widgets (Android + iOS)
- [ ] Data export (CSV / JSON)
- [ ] Light theme option
- [ ] Pomodoro timer integration
- [ ] Habit categories and grouping
- [ ] Weekly/monthly review summaries
- [ ] iCalendar integration
