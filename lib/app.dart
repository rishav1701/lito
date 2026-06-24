import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_strings.dart';
import 'presentation/shell/main_shell.dart';
import 'presentation/dashboard/dashboard_screen.dart';
import 'presentation/tasks/tasks_screen.dart';
import 'presentation/tasks/task_detail_screen.dart';
import 'presentation/habits/habits_screen.dart';
import 'presentation/analytics/analytics_screen.dart';

import 'presentation/firebase_setup/firebase_setup_screen.dart';

/// Route path constants.
abstract final class AppRoutes {
  static const String dashboard = '/dashboard';
  static const String tasks = '/tasks';
  static const String taskDetail = '/tasks/:id';
  static const String habits = '/habits';
  static const String analytics = '/analytics';
}

/// GoRouter configuration with a ShellRoute for bottom navigation.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.dashboard,
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DashboardScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.tasks,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: TasksScreen(),
          ),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) {
                final id = state.pathParameters['id'] ?? '';
                return TaskDetailScreen(taskId: id);
              },
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.habits,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HabitsScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.analytics,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: AnalyticsScreen(),
          ),
        ),
      ],
    ),
  ],
);

/// The root app widget.
class LitoApp extends StatelessWidget {
  const LitoApp({super.key, required this.isFirebaseConfigured});

  final bool isFirebaseConfigured;

  @override
  Widget build(BuildContext context) {
    if (!isFirebaseConfigured) {
      return MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const FirebaseSetupScreen(),
      );
    }
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
