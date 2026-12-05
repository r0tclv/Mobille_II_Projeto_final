/// Base ViewModel class for the MVVM architecture.
/// Provides common functionality like loading states, error handling, and disposal.
library tomathics_app.core.viewmodel.base_viewmodel;

import 'package:flutter/foundation.dart';

/// Base class for all ViewModels in the application.
/// Handles loading state, error state, and provides a consistent API.
abstract class BaseViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  /// Whether the ViewModel is currently performing an async operation.
  bool get isLoading => _isLoading;

  /// Current error message, if any.
  String? get error => _error;

  /// Whether the ViewModel has an error.
  bool get hasError => _error != null;

  /// Whether the ViewModel has been disposed.
  bool get isDisposed => _disposed;

  /// Set loading state and notify listeners.
  @protected
  void setLoading(bool value) {
    if (_disposed) return;
    _isLoading = value;
    notifyListeners();
  }

  /// Set error message and notify listeners.
  @protected
  void setError(String? message) {
    if (_disposed) return;
    _error = message;
    notifyListeners();
  }

  /// Clear error message and notify listeners.
  @protected
  void clearError() {
    if (_disposed) return;
    _error = null;
    notifyListeners();
  }

  /// Execute an async operation with automatic loading and error handling.
  /// Returns the result of the operation or null if an error occurred.
  @protected
  Future<T?> execute<T>(Future<T> Function() operation) async {
    if (_disposed) return null;

    setLoading(true);
    clearError();

    try {
      final result = await operation();
      if (!_disposed) {
        setLoading(false);
      }
      return result;
    } catch (e) {
      if (!_disposed) {
        setError(e.toString());
        setLoading(false);
      }
      return null;
    }
  }

  /// Execute an async operation that doesn't return a value.
  @protected
  Future<void> executeVoid(Future<void> Function() operation) async {
    await execute<void>(() async {
      await operation();
      return null;
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Mixin for ViewModels that need to handle list data with pagination.
mixin ListViewModelMixin<T> on BaseViewModel {
  List<T> _items = [];
  int _offset = 0;
  int _limit = 20;
  int _total = 0;
  bool _hasMore = true;

  List<T> get items => List.unmodifiable(_items);
  int get offset => _offset;
  int get limit => _limit;
  int get total => _total;
  bool get hasMore => _hasMore;
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  /// Load the first page of items.
  Future<void> loadFirstPage(Future<List<T>> Function(int offset, int limit) loader) async {
    _offset = 0;
    _items = [];
    await _loadPage(loader);
  }

  /// Load the next page of items.
  Future<void> loadNextPage(Future<List<T>> Function(int offset, int limit) loader) async {
    if (!_hasMore || isLoading) return;
    _offset += _limit;
    await _loadPage(loader, append: true);
  }

  /// Refresh the current page.
  Future<void> refresh(Future<List<T>> Function(int offset, int limit) loader) async {
    _offset = 0;
    _items = [];
    await _loadPage(loader);
  }

  Future<void> _loadPage(
    Future<List<T>> Function(int offset, int limit) loader, {
    bool append = false,
  }) async {
    await executeVoid(() async {
      final newItems = await loader(_offset, _limit);
      if (!_disposed) {
        if (append) {
          _items.addAll(newItems);
        } else {
          _items = newItems;
        }
        _total = _items.length; // In a real app, this would come from the API
        _hasMore = newItems.length >= _limit;
        notifyListeners();
      }
    });
  }

  /// Clear all items.
  void clearItems() {
    _items.clear();
    _offset = 0;
    _total = 0;
    _hasMore = true;
    notifyListeners();
  }
}