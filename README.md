# Flutter Task Manager - CRUD dengan Hive Database

Aplikasi Task Manager modern dengan fitur CRUD lengkap menggunakan Flutter dan Hive.

## Fitur

- Create, Read, Update, Delete tasks
- Search tasks
- Statistics dashboard  
- Dark mode support
- Offline storage dengan Hive

## Cara Menggunakan

```bash
# 1. Extract ZIP ke folder project Flutter
# 2. Install dependencies
cd flutter_hive_crud
flutter pub get

# 3. Jalankan aplikasi
flutter run
```

## Struktur Project

```
lib/
├── main.dart
├── models/
│   ├── task_model.dart
│   └── task_model.g.dart
├── services/
│   └── task_service.dart
├── screens/
│   ├── home_screen.dart
│   └── task_form_screen.dart
└── widgets/
    ├── task_card.dart
    ├── stats_card.dart
    └── empty_state.dart
```

## Dependencies

- hive: ^2.2.3
- hive_flutter: ^1.1.0  
- uuid: ^4.2.1

Made with Flutter & Hive
