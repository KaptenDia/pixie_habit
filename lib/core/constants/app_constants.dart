/// App Constants
class AppConstants {
  // App Info
  static const String appName = 'Pixie Habit';
  static const String appVersion = '1.0.0';

  // Pomodoro Defaults
  static const int defaultPomodoroDuration = 25; // minutes
  static const int defaultShortBreak = 5; // minutes
  static const int defaultLongBreak = 15; // minutes
  static const int defaultCyclesBeforeLongBreak = 4;

  // Habit Defaults
  static const int defaultHabitTargetDays = 21; // 21 days to form a habit
  static const int maxHabitNameLength = 50;
  static const int maxHabitDescriptionLength = 200;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double largePadding = 24.0;
  static const double smallPadding = 8.0;
  static const double defaultBorderRadius = 12.0;
  static const double largeBorderRadius = 20.0;

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // Local Storage Keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyFirstLaunch = 'first_launch';
  static const String keyNotificationsEnabled = 'notifications_enabled';

  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String displayDateFormat = 'dd MMM yyyy';
}

/// Habit Icon Options - Emoji/Character based
class HabitIcons {
  static const List<String> icons = [
    '📚', // Reading
    '🏃', // Running
    '💪', // Exercise
    '🧘', // Meditation
    '💧', // Drinking water
    '🥗', // Healthy eating
    '😴', // Sleep
    '✍️', // Writing
    '🎨', // Art
    '🎵', // Music
    '📝', // Planning
    '🧹', // Cleaning
    '💻', // Coding
    '📱', // Digital detox
    '🌱', // Gardening
    '🎯', // Goals
    '⭐', // Daily task
    '🔥', // Streak
    '💎', // Habit
    '🌟', // Achievement
  ];
}
