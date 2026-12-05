import 'package:flutter/material.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

/// Application state that holds the repository and current session
class AppState extends ChangeNotifier {
  AppState({required this._repository});

  final TomathicsRepository _repository;
  TomathicsRepository get repository => _repository;

  DemoSession? _currentSession;
  DemoSession? get currentSession => _currentSession;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> signInDemo() async {
    _currentSession = await _repository.signInDemo();
    notifyListeners();
  }

  Future<void> signOutDemo() async {
    await _repository.signOutDemo();
    _currentSession = null;
    notifyListeners();
  }
}