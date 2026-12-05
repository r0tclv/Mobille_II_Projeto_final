/// ViewModel for the Login screen.
/// Handles demo authentication and session management.

import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import 'base_viewmodel.dart';

/// ViewModel for managing the login screen state.
/// Handles demo sign-in and session management.
class LoginViewModel extends BaseViewModel {
  LoginViewModel({required TomathicsRepository repository}) : _repository = repository;

  final TomathicsRepository _repository;

  DemoSession? _session;

  /// Current demo session.
  DemoSession? get session => _session;

  /// Whether user is signed in.
  bool get isSignedIn => _session != null;

  /// Sign in with demo credentials.
  Future<DemoSession?> signInDemo() async {
    final result = await execute<DemoSession>(() async {
      final session = await _repository.signInDemo();
      _session = session;
      notifyListeners();
      return session;
    });
    return result;
  }

  /// Check for existing session.
  Future<void> checkSession() async {
    await executeVoid(() async {
      _session = await _repository.currentDemoSession();
      notifyListeners();
    });
  }

  /// Sign out.
  Future<void> signOut() async {
    await executeVoid(() async {
      await _repository.signOutDemo();
      _session = null;
      notifyListeners();
    });
  }
}