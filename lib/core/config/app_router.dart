import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pixie_habit/presentation/views/habits/habit_deleted_screen.dart';
import '../../presentation/views/home/home_screen.dart';
import '../../presentation/views/habits/habits_list_screen.dart';
import '../../presentation/views/habits/habit_form_screen.dart';
import '../../presentation/views/pomodoro/pomodoro_screen.dart';

class AppRouter {
  static const String home = '/';
  static const String habitsList = '/habits';
  static const String habitAdd = '/habits/add';
  static const String habitDeleted = '/habits/deleted';
  static const String habitEdit = '/habits/:id/edit';
  static const String pomodoro = '/pomodoro';

  static final GoRouter router = GoRouter(
    initialLocation: home,
    routes: [
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: habitsList,
        name: 'habitsList',
        builder: (context, state) => const HabitsListScreen(),
      ),
      GoRoute(
        path: habitAdd,
        name: 'habitAdd',
        builder: (context, state) => const HabitFormScreen(),
      ),
      GoRoute(
        path: habitDeleted,
        name: 'habitDeleted',
        builder: (context, state) => const HabitDeletedScreen(),
      ),
      GoRoute(
        path: habitEdit,
        name: 'habitEdit',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return HabitFormScreen(habitId: id);
        },
      ),
      GoRoute(
        path: pomodoro,
        name: 'pomodoro',
        builder: (context, state) {
          final habitId = state.uri.queryParameters['habitId'];
          return PomodoroScreen(
            habitId: habitId != null ? int.parse(habitId) : null,
          );
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri.path}'),
      ),
    ),
  );
}
