import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import 'providers/app_state.dart';
import 'screens/login_screen.dart';
import 'screens/recipes_list_screen.dart';
import 'screens/recipe_detail_screen.dart';
import 'screens/recipe_editor_screen.dart';
import 'screens/execution_monitor_screen.dart';
import 'screens/executions_list_screen.dart';
import 'screens/profile_screen.dart';
import 'widgets/main_scaffold.dart';

/// Creates the app router with all routes configured (MVVM pattern)
GoRouter createRouter(
  AppState appState,
  InMemoryTomathicsRepository mockRepository,
  VoidCallback onThemeToggle,
  ThemeMode themeMode,
) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // Check if user is authenticated for protected routes
      final isLoggedIn = appState.currentSession != null;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }

      if (isLoggedIn && isLoggingIn) {
        return '/recipes';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => LoginScreen(
          onSignIn: appState.signInDemo,
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => MainScaffold(
          currentRoute: state.matchedLocation,
          onThemeToggle: onThemeToggle,
          themeMode: themeMode,
          currentSession: appState.currentSession,
          onSignOut: appState.signOutDemo,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            redirect: (context, state) => '/recipes',
          ),
          GoRoute(
            path: '/recipes',
            name: 'recipes',
            builder: (context, state) => const RecipesListScreen(),
          ),
          // Specific routes MUST come before parameterized routes
          GoRoute(
            path: '/recipes/new',
            name: 'recipe-new',
            builder: (context, state) => const RecipeEditorScreen(recipeId: null),
          ),
          GoRoute(
            path: '/recipes/:id/edit',
            name: 'recipe-edit',
            builder: (context, state) {
              final recipeId = state.pathParameters['id']!;
              return RecipeEditorScreen(recipeId: recipeId);
            },
          ),
          GoRoute(
            path: '/recipes/:id',
            name: 'recipe-detail',
            builder: (context, state) {
              final recipeId = state.pathParameters['id']!;
              return RecipeDetailScreen(recipeId: recipeId);
            },
          ),
          GoRoute(
            path: '/executions',
            name: 'executions',
            builder: (context, state) => const ExecutionsListScreen(),
          ),
          GoRoute(
            path: '/executions/:id',
            name: 'execution-monitor',
            builder: (context, state) {
              final executionId = state.pathParameters['id']!;
              return ExecutionMonitorScreen(executionId: executionId);
            },
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => ProfileScreen(
              currentSession: appState.currentSession!,
              onSignOut: appState.signOutDemo,
            ),
          ),
        ],
      ),
    ],
  );
}