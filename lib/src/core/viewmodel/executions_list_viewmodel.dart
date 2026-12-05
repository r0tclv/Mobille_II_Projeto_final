/// ViewModel for the Executions List screen.
/// Handles execution listing, filtering, and navigation to monitor execution.

import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import 'base_viewmodel.dart';

/// ViewModel for managing the executions list screen state.
/// Separates business logic from the UI layer following MVVM pattern.
class ExecutionsListViewModel extends BaseViewModel with ListViewModelMixin<Execution> {
  ExecutionsListViewModel({required TomathicsRepository repository}) : _repository = repository;

  final TomathicsRepository _repository;
  String _searchQuery = '';

  String get searchQuery => _searchQuery;

  /// Loader function for executions with search filtering.
  Future<List<Execution>> _executionsLoader(int offset, int limit) async {
    final result = await _repository.listExecutions(offset: offset, limit: limit);
    if (_searchQuery.isEmpty) {
      return result.data;
    }
    final query = _searchQuery.toLowerCase();
    return result.data.where((e) =>
      e.id.toLowerCase().contains(query) ||
      e.recipeId.toLowerCase().contains(query) ||
      e.status.name.toLowerCase().contains(query)
    ).toList();
  }

  /// Load executions with current filter and search query.
  Future<void> loadExecutions() async {
    await loadFirstPage(_executionsLoader);
  }

  /// Load more executions (pagination).
  Future<void> loadMoreExecutions() async {
    await loadNextPage(_executionsLoader);
  }

  /// Refresh the executions list.
  Future<void> refreshData() async {
    await refresh(_executionsLoader);
  }

  /// Update search query and reload.
  void setSearchQuery(String query) {
    _searchQuery = query;
    loadExecutions();
  }
}