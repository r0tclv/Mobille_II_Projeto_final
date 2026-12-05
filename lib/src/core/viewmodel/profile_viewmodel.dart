/// ViewModel for the Profile screen.
/// Handles user profile display and settings.

import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import 'base_viewmodel.dart';

/// ViewModel for managing the profile screen state.
/// Handles user profile and app settings.
class ProfileViewModel extends BaseViewModel {
  ProfileViewModel({required TomathicsRepository repository}) : _repository = repository;

  final TomathicsRepository _repository;

  DemoSession? _session;
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _language = 'pt_BR';

  /// Current demo session.
  DemoSession? get session => _session;

  /// Whether notifications are enabled.
  bool get notificationsEnabled => _notificationsEnabled;

  /// Whether dark mode is enabled.
  bool get darkModeEnabled => _darkModeEnabled;

  /// Current language.
  String get language => _language;

  /// Load user session.
  Future<void> loadSession() async {
    await executeVoid(() async {
      _session = await _repository.currentDemoSession();
      notifyListeners();
    });
  }

  /// Toggle notifications.
  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    notifyListeners();
  }

  /// Toggle dark mode.
  Future<void> setDarkModeEnabled(bool enabled) async {
    _darkModeEnabled = enabled;
    notifyListeners();
  }

  /// Set language.
  Future<void> setLanguage(String lang) async {
    _language = lang;
    notifyListeners();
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