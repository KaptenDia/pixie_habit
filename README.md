# 🌟 Pixie Habit# pixie_habit

<p align="center">A new Flutter project.

  <img src="https://img.shields.io/badge/Flutter-3.24.0-02569B?logo=flutter" alt="Flutter Version">

<img src="https://img.shields.io/badge/Dart-3.5.4-0175C2?logo=dart" alt="Dart Version">## Getting Started

  <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License">

</p>This project is a starting point for a Flutter application.

**Pixie Habit** adalah aplikasi Habit Tracker yang cute dan powerful dengan fitur Pomodoro Technique. Dibangun menggunakan Flutter dengan arsitektur MVVM, Riverpod state management, dan SQLite local storage.A few resources to get you started if this is your first Flutter project:

## ✨ Features- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)

- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

### 🎯 Habit Tracking

- ✅ Buat, edit, dan hapus habits dengan mudahFor help getting started with Flutter development, view the

- 📊 Track daily progress dan completion[online documentation](https://docs.flutter.dev/), which offers tutorials,

- 🔥 Streak counter untuk motivasisamples, guidance on mobile development, and a full API reference.

- 📈 Statistik dan analytics
- 🎨 Customizable icon dan color untuk setiap habit
- 📅 Flexible frequency (Daily, Weekly, Custom)

### ⏱️ Pomodoro Technique

- 🍅 Customizable Pomodoro timer (default 25 menit)
- ☕ Short break dan long break
- 🔄 Multiple cycles tracking
- 📝 Link pomodoro session ke specific habit
- 📊 Session history dan statistics

### 🎨 UI/UX Features

- ⚫⚪ **Black & White Minimalist Theme** - Pure monochrome design
- 🎯 Zero color distractions - Maximum focus on habits
- ✨ Timeless & professional minimalist aesthetic
- 🌙 **Dark Mode** support (True Black OLED optimized)
- 📱 Perfect readability with 21:1 contrast ratio
- ♿ WCAG AAA accessibility compliance
- 🔋 Battery efficient on OLED screens
- ✨ Smooth animations
- 🎭 Lottie animations support
- 📱 Responsive design untuk berbagai screen size

## 🏗️ Architecture

Aplikasi ini menggunakan **MVVM (Model-View-ViewModel)** architecture dengan struktur yang clean dan scalable:

```
lib/
├── core/
│   ├── config/          # App configuration (Router, Providers)
│   ├── constants/       # App constants
│   ├── theme/          # App theme (Colors, Typography)
│   └── utils/          # Utility functions
├── data/
│   ├── models/         # Data models (Habit, PomodoroSession)
│   ├── repositories/   # Repository pattern implementation
│   └── services/       # Services (Database, Notifications)
├── presentation/
│   ├── viewmodels/     # Business logic dengan Riverpod
│   ├── views/          # UI Screens
│   └── widgets/        # Reusable widgets
└── main.dart           # Entry point
```

## 🛠️ Tech Stack

- **Framework**: Flutter 3.24.0
- **Language**: Dart 3.5.4
- **State Management**: Riverpod (flutter_riverpod ^2.5.1)
- **Local Database**: SQLite (sqflite ^2.3.3+1)
- **Navigation**: GoRouter (go_router ^14.2.7)
- **Animations**: Lottie (lottie ^3.1.2)
- **Typography**: Google Fonts - Poppins

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.24.0 atau lebih tinggi
- Dart SDK 3.5.4 atau lebih tinggi
- FVM (Flutter Version Management) - Recommended

### Installation dengan FVM

1. **Clone repository**

   ```bash
   git clone https://github.com/yourusername/pixie_habit.git
   cd pixie_habit
   ```

2. **Install FVM (jika belum)**

   ```bash
   dart pub global activate fvm
   ```

3. **Install Flutter version dengan FVM**

   ```bash
   fvm install 3.24.0
   fvm use 3.24.0
   ```

4. **Install dependencies**

   ```bash
   fvm flutter pub get
   ```

5. **Run the app**
   ```bash
   fvm flutter run
   ```

## 🎨 Assets & Animations

### Lottie Animations (Pixelated Theme)

Download dan tempatkan di `assets/lottie/`:

**Rekomendasi Sumber:**

- 🌟 [LottieFiles](https://lottiefiles.com/) - Search "pixel" atau "8-bit"
- 🎮 [Pixelated Character Animations](https://lottiefiles.com/search?q=pixel%20character)
- 🌱 [Cute Pixel Art](https://lottiefiles.com/search?q=cute%20pixel)

**Suggested Animations:**

- `success.json` - Celebration animation untuk completed habit
- `loading.json` - Loading indicator
- `empty.json` - Empty state animation
- `pomodoro.json` - Pomodoro timer animation

## 🗄️ Database Schema

### Habits Table

```sql
CREATE TABLE habits (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT,
  icon TEXT NOT NULL,
  color TEXT NOT NULL,
  frequency TEXT NOT NULL,
  target_days INTEGER NOT NULL DEFAULT 21,
  reminder_time TEXT,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
)
```

### Habit Logs Table

```sql
CREATE TABLE habit_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  habit_id INTEGER NOT NULL,
  completed_date TEXT NOT NULL,
  notes TEXT,
  created_at TEXT NOT NULL,
  FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE
)
```

### Pomodoro Sessions Table

```sql
CREATE TABLE pomodoro_sessions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  habit_id INTEGER,
  task_name TEXT NOT NULL,
  duration_minutes INTEGER NOT NULL,
  break_duration_minutes INTEGER NOT NULL DEFAULT 5,
  completed_cycles INTEGER NOT NULL DEFAULT 0,
  target_cycles INTEGER NOT NULL DEFAULT 4,
  status TEXT NOT NULL,
  started_at TEXT NOT NULL,
  completed_at TEXT,
  notes TEXT,
  FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE SET NULL
)
```

## 🎯 Usage

### Creating a Habit

1. Tap tombol "+" atau "Add Habit"
2. Isi nama habit dan deskripsi
3. Pilih icon dan color favorit
4. Set frequency (Daily/Weekly/Custom)
5. Set target days
6. Tap "Create Habit"

### Tracking Daily Progress

1. Buka halaman Habits
2. Tap checkbox untuk mark habit as completed
3. View streak dan progress

### Using Pomodoro Timer

1. Tap "Start Pomodoro" dari home atau habits
2. Masukkan task name
3. (Optional) Link ke specific habit
4. Tap "Start" dan fokus!
5. Break time akan dimulai otomatis

## 📝 Future Enhancements

- [ ] Cloud sync dengan Firebase
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Widget untuk home screen
- [ ] Habit templates
- [ ] Social features (share progress)
- [ ] Advanced analytics dan insights
- [ ] Reminder notifications
- [ ] Export data (PDF, CSV)

## 📄 License

This project is licensed under the MIT License.

---

Made with ❤️ using Flutter

**#FlutterDev #HabitTracker #PomodoroTechnique #ProductivityApp**
