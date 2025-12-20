import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:pixie_habit/core/constants/app_assets.dart';
import 'package:pixie_habit/presentation/viewmodels/theme_viewmodel.dart';

class HabitDeletedScreen extends ConsumerStatefulWidget {
  const HabitDeletedScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _HabitDeletedScreenState();
}

class _HabitDeletedScreenState extends ConsumerState<HabitDeletedScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeModeProvider);
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Lottie.asset(
            themeState.isDarkMode ? lottieGreyBadCat : lottieBlackBadCat,
            width: double.infinity,
            height: 200,
          ),
          Text(
            'Habit deleted successfully',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
