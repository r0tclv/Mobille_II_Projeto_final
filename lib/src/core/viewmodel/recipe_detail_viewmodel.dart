/// ViewModel for the Recipe Detail screen.
/// Handles recipe loading, execution starting, and navigation.
library tomathics_app.core.viewmodel.recipe_detail_viewmodel;

import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import 'base_viewmodel.dart';

/// ViewModel for managing the recipe detail screen state.
/// Handles loading recipe details and starting executions.
class RecipeDetailViewModel extends BaseViewModel {
  RecipeDetailViewModel({
    required TomathicsRepository repository,
    required this.recipeId,
  }) : _repository = repository;

  final TomathicsRepository _repository;
  final String recipeId;

  Recipe? _recipe;
  bool _isExecuting = false;

  /// The loaded recipe.
  Recipe? get recipe => _recipe;

  /// Whether an execution is being started.
  bool get isExecuting => _isExecuting;

  /// Load the recipe details.
  Future<void> loadRecipe() async {
    await executeVoid(() async {
      _recipe = await _repository.getRecipe(recipeId);
      notifyListeners();
    });
  }

  /// Start an execution for this recipe.
  Future<Execution?> startExecution({
    ExecutionScenario scenario = ExecutionScenario.success,
  }) async {
    return await execute<Execution>(() async {
      _isExecuting = true;
      notifyListeners();
      try {
        return await _repository.startExecution(recipeId, scenario: scenario);
      } finally {
        _isExecuting = false;
        notifyListeners();
      }
    });
  }

  /// Duplicate the recipe.
  Future<Recipe?> duplicateRecipe() async {
    if (_recipe == null) return null;
    return await execute<Recipe>(() async {
      return await _repository.duplicateRecipe(_recipe!.id);
    });
  }

  /// Archive the recipe.
  Future<bool> archiveRecipe() async {
    if (_recipe == null) return false;
    return await execute<bool>(() async {
      await _repository.archiveRecipe(_recipe!.id);
      return true;
    }) ?? false;
  }
}