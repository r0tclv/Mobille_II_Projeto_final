/// Service Locator for Dependency Injection
/// Provides factory patterns for creating repositories, view models, and services.
library tomathics_app.core.di.service_locator;

import 'package:flutter/material.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import '../../providers/app_state.dart';
import '../viewmodel/recipes_list_viewmodel.dart';
import '../viewmodel/recipe_editor_viewmodel.dart';
import '../viewmodel/recipe_detail_viewmodel.dart';
import '../viewmodel/executions_list_viewmodel.dart';
import '../viewmodel/execution_monitor_viewmodel.dart';
import '../viewmodel/login_viewmodel.dart';
import '../viewmodel/profile_viewmodel.dart';

/// Centralized service locator using factory pattern for dependency creation.
/// This enables easy testing, mocking, and configuration changes.
class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator _instance = ServiceLocator._();

  /// Global accessor for the service locator instance.
  static ServiceLocator get instance => _instance;

  // Repository factories
  TomathicsRepository? _repository;
  AppState? _appState;

  /// Initialize the service locator with required dependencies.
  /// Call this once at app startup.
  Future<void> initialize() async {
    _repository = InMemoryTomathicsRepository();
    _appState = AppState(repository: _repository!);
    await _appState!.initialize();
  }

  /// Get the repository instance (singleton).
  TomathicsRepository get repository {
    _repository ??= InMemoryTomathicsRepository();
    return _repository!;
  }

  /// Get the app state instance (singleton).
  AppState get appState {
    _appState ??= AppState(repository: repository);
    return _appState!;
  }

  /// Create a new [RecipesListViewModel] instance.
  RecipesListViewModel createRecipesListViewModel() =>
      RecipesListViewModel(repository: repository);

  /// Create a new [RecipeEditorViewModel] instance.
  RecipeEditorViewModel createRecipeEditorViewModel({String? recipeId}) =>
      RecipeEditorViewModel(repository: repository, recipeId: recipeId);

  /// Create a new [RecipeDetailViewModel] instance.
  RecipeDetailViewModel createRecipeDetailViewModel(String recipeId) =>
      RecipeDetailViewModel(repository: repository, recipeId: recipeId);

  /// Create a new [ExecutionsListViewModel] instance.
  ExecutionsListViewModel createExecutionsListViewModel() =>
      ExecutionsListViewModel(repository: repository);

  /// Create a new [ExecutionMonitorViewModel] instance.
  ExecutionMonitorViewModel createExecutionMonitorViewModel(String executionId) =>
      ExecutionMonitorViewModel(repository: repository, executionId: executionId);

  /// Create a new [LoginViewModel] instance.
  LoginViewModel createLoginViewModel() => LoginViewModel(repository: repository);

  /// Create a new [ProfileViewModel] instance.
  ProfileViewModel createProfileViewModel() =>
      ProfileViewModel(repository: repository);

  /// Reset all cached instances (useful for testing).
  void reset() {
    _repository = null;
    _appState?.dispose();
    _appState = null;
  }
}

/// Extension for convenient access to service locator from BuildContext.
extension ServiceLocatorExtension on BuildContext {
  /// Access the global service locator.
  ServiceLocator get services => ServiceLocator.instance;
}