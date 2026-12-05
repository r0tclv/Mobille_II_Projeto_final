/// ViewModel for the Recipes List screen.
/// Handles recipe listing, searching, and navigation to create/edit recipes.
library tomathics_app.core.viewmodel.recipes_list_viewmodel;

import 'package:flutter/foundation.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import 'base_viewmodel.dart';

/// ViewModel for managing the recipes list screen state.
/// Separates business logic from the UI layer following MVVM pattern.
class RecipesListViewModel extends BaseViewModel with ListViewModelMixin<Recipe> {
  RecipesListViewModel({required TomathicsRepository repository}) : _repository = repository;

  final TomathicsRepository _repository;
  String _searchQuery = '';
  RecipeFilter _filter = const RecipeFilter();

  String get searchQuery => _searchQuery;
  RecipeFilter get filter => _filter;

  /// Load recipes with current filter and search query.
  Future<void> loadRecipes() async {
    await loadFirstPage((offset, limit) async {
      final result = await _repository.listRecipes(
        filter: _filter.copyWith(search: _searchQuery.isEmpty ? null : _searchQuery),
        offset: offset,
        limit: limit,
      );
      return result.data;
    });
  }

  /// Load more recipes (pagination).
  Future<void> loadMoreRecipes() async {
    await loadNextPage((offset, limit) async {
      final result = await _repository.listRecipes(
        filter: _filter.copyWith(search: _searchQuery.isEmpty ? null : _searchQuery),
        offset: offset,
        limit: limit,
      );
      return result.data;
    });
  }

  /// Refresh the recipes list.
  Future<void> refreshRecipes() async {
    await loadFirstPage((offset, limit) async {
      final result = await _repository.listRecipes(
        filter: _filter.copyWith(search: _searchQuery.isEmpty ? null : _searchQuery),
        offset: offset,
        limit: limit,
      );
      return result.data;
    });
  }

  /// Update search query and reload.
  void setSearchQuery(String query) {
    _searchQuery = query;
    loadRecipes();
  }

  /// Update filter and reload.
  void setFilter(RecipeFilter filter) {
    _filter = filter;
    loadRecipes();
  }

  /// Toggle archive status of a recipe.
  Future<bool> toggleArchiveStatus(Recipe recipe) async {
    return await execute<bool>(() async {
      if (recipe.status == RecipeStatus.archived) {
        await _repository.restoreRecipe(recipe.id);
      } else {
        await _repository.archiveRecipe(recipe.id);
      }
      return true;
    }) ?? false;
  }

  /// Duplicate a recipe.
  Future<Recipe?> duplicateRecipe(Recipe recipe) async {
    return await execute<Recipe>(() async {
      return await _repository.duplicateRecipe(recipe.id);
    });
  }

  /// Delete (archive) a recipe.
  Future<bool> deleteRecipe(Recipe recipe) async {
    return await execute<bool>(() async {
      await _repository.archiveRecipe(recipe.id);
      return true;
    }) ?? false;
  }
}