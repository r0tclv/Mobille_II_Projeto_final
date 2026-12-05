/// ViewModel for the Execution Monitor screen.
/// Handles real-time execution monitoring, event polling, and control actions.

import 'dart:async';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import 'base_viewmodel.dart';

/// ViewModel for managing the execution monitor screen state.
/// Handles loading execution details, polling events, and control actions.
class ExecutionMonitorViewModel extends BaseViewModel {
  ExecutionMonitorViewModel({
    required TomathicsRepository repository,
    required this.executionId,
  }) : _repository = repository;

  final TomathicsRepository _repository;
  final String executionId;

  Execution? _execution;
  final List<ExecutionEvent> _events = [];
  Timer? _pollTimer;
  bool _isPolling = false;

  /// The current execution being monitored.
  Execution? get execution => _execution;

  /// List of execution events.
  List<ExecutionEvent> get events => List.unmodifiable(_events);

  /// Whether we're actively polling for events.
  bool get isPolling => _isPolling;

  /// Whether the execution is in a terminal state.
  bool get isTerminal => _isTerminalStatus(_execution?.status);

  /// Load the execution details.
  Future<void> loadExecution() async {
    await executeVoid(() async {
      _execution = await _repository.getExecution(executionId);
      notifyListeners();
    });
  }

  /// Start polling for execution events.
  Future<void> startPolling({Duration interval = const Duration(seconds: 2)}) async {
    if (_isPolling) return;

    _isPolling = true;
    notifyListeners();

    _pollTimer = Timer.periodic(interval, (_) async {
      if (!_isPolling || isDisposed) return;

      await executeVoid(() async {
        final eventPage = await _repository.listExecutionEvents(
          executionId,
          offset: _events.length,
          limit: 50,
        );
        if (eventPage.data.isNotEmpty && !isDisposed) {
          _events.addAll(eventPage.data);
          _events.sort((a, b) => a.createdAt.compareTo(b.createdAt));
          notifyListeners();
        }

        // Check if execution is complete
        if (isTerminal) {
          stopPolling();
        }
      });
    });

    // Initial load
    await loadExecution();
    if (!_isTerminalStatus(_execution?.status)) {
      await _pollOnce();
    }
  }

  /// Single poll for events.
  Future<void> _pollOnce() async {
    await executeVoid(() async {
      final eventPage = await _repository.listExecutionEvents(
        executionId,
        offset: _events.length,
        limit: 50,
      );
      if (eventPage.data.isNotEmpty && !isDisposed) {
        _events.addAll(eventPage.data);
        _events.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        notifyListeners();
      }
    });
  }

  /// Stop polling for events.
  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _isPolling = false;
    notifyListeners();
  }

  /// Cancel the execution.
  Future<bool> cancelExecution() async {
    return await execute<bool>(() async {
      await _repository.cancelExecution(executionId);
      return true;
    }) ?? false;
  }

  /// Refresh execution status.
  Future<void> refreshExecution() async {
    await loadExecution();
    await _pollOnce();
  }

  static bool _isTerminalStatus(ExecutionStatus? status) {
    return status == ExecutionStatus.completed ||
           status == ExecutionStatus.failed ||
           status == ExecutionStatus.cancelled;
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}