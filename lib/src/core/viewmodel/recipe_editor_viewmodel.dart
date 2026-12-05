/// ViewModel for the Recipe Editor screen (Create/Edit).
/// Handles form validation, recipe loading, and saving.
library tomathics_app.core.viewmodel.recipe_editor_viewmodel;

import 'package:flutter/material.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import 'base_viewmodel.dart';

/// ViewModel for managing the recipe editor screen state.
/// Handles both creation and editing of recipes.
class RecipeEditorViewModel extends BaseViewModel {
  RecipeEditorViewModel({
    required TomathicsRepository repository,
    this.recipeId,
  }) : _repository = repository;

  final TomathicsRepository _repository;
  final String? recipeId;

  // Form controllers
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final targetIdController = TextEditingController();

  // State
  Recipe? _existingRecipe;
  bool _isLoadingRecipe = false;
  String? _nameError;
  String? _targetIdError;

  /// Whether we're editing an existing recipe.
  bool get isEditing => recipeId != null;

  /// The existing recipe being edited (if any).
  Recipe? get existingRecipe => _existingRecipe;

  /// Whether the recipe is currently loading.
  bool get isLoadingRecipe => _isLoadingRecipe;

  /// Name field error message.
  String? get nameError => _nameError;

  /// Target ID field error message.
  String? get targetIdError => _targetIdError;

  /// Initialize the ViewModel - load recipe if editing.
  Future<void> initialize() async {
    if (isEditing) {
      await _loadRecipe();
    } else {
      // Default values for new recipe
      targetIdController.text = 'default-target';
    }
  }

  /// Load existing recipe data.
  Future<void> _loadRecipe() async {
    _isLoadingRecipe = true;
    notifyListeners();

    try {
      _existingRecipe = await _repository.getRecipe(recipeId!);
      nameController.text = _existingRecipe!.name;
      descriptionController.text = _existingRecipe!.description;
      targetIdController.text = _existingRecipe!.targetId;
    } catch (e) {
      setError('Erro ao carregar receita: $e');
    } finally {
      _isLoadingRecipe = false;
      notifyListeners();
    }
  }

  /// Validate the form fields.
  bool validateForm() {
    bool isValid = true;

    if (nameController.text.trim().isEmpty) {
      _nameError = 'Nome é obrigatório';
      isValid = false;
    } else if (nameController.text.trim().length < 3) {
      _nameError = 'Nome deve ter pelo menos 3 caracteres';
      isValid = false;
    } else {
      _nameError = null;
    }

    if (targetIdController.text.trim().isEmpty) {
      _targetIdError = 'Target ID é obrigatório';
      isValid = false;
    } else {
      _targetIdError = null;
    }

    notifyListeners();
    return isValid;
  }

  /// Clear validation errors.
  void clearErrors() {
    _nameError = null;
    _targetIdError = null;
    clearError();
    notifyListeners();
  }

  /// Save the recipe (create or update).
  Future<Recipe?> saveRecipe() async {
    if (!validateForm()) return null;

    return await execute<Recipe>(() async {
      final draft = RecipeDraft(
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        targetId: targetIdController.text.trim(),
        graph: _existingRecipe?.graph ?? AutomationGraph(nodes: [], edges: []),
      );

      if (isEditing) {
        return await _repository.updateRecipe(recipeId!, draft);
      } else {
        return await _repository.createRecipe(draft);
      }
    });
  }

  /// Delete the recipe (archive).
  Future<bool> deleteRecipe() async {
    if (!isEditing) return false;

    return await execute<bool>(() async {
      await _repository.archiveRecipe(recipeId!);
      return true;
    }) ?? false;
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    targetIdController.dispose();
    super.dispose();
  }
}