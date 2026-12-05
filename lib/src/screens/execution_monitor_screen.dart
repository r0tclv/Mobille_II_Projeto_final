import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tomathics_design_system/tomathics_design_system.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

/// Screen showing real-time execution monitoring
class ExecutionMonitorScreen extends StatefulWidget {
  const ExecutionMonitorScreen({
    required this.repository,
    required this.executionId,
    super.key,
  });

  final TomathicsRepository repository;
  final String executionId;

  @override
  State<ExecutionMonitorScreen> createState() => _ExecutionMonitorScreenState();
}

class _ExecutionMonitorScreenState extends State<ExecutionMonitorScreen> {
  late Future<Execution> _executionFuture;
  late Future<ExecutionEventPage> _eventsFuture;
  Timer? _pollTimer;
  bool _isPolling = false;

  @override
  void initState() {
    super.initState();
    _loadExecution();
    _startPolling();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadExecution() async {
    setState(() {
      _executionFuture = widget.repository.getExecution(widget.executionId);
      _eventsFuture = widget.repository.listExecutionEvents(widget.executionId);
    });
  }

  void _startPolling() {
    _isPolling = true;
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_isPolling) {
        _loadExecution();
      }
    });
  }

  void _stopPolling() {
    _isPolling = false;
    _pollTimer?.cancel();
  }

  Future<void> _onRefresh() async {
    await _loadExecution();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitorar Execução'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/executions'),
        ),
        actions: [
          IconButton(
            tooltip: _isPolling ? 'Pausar atualização' : 'Retomar atualização',
            icon: Icon(_isPolling ? Icons.pause_circle_rounded : Icons.play_circle_rounded),
            onPressed: () => setState(() {
              if (_isPolling) {
                _stopPolling();
              } else {
                _startPolling();
              }
            }),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: FutureBuilder<Execution>(
          future: _executionFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _buildErrorState(snapshot.error.toString());
            }

            final execution = snapshot.data!;
            return _buildExecutionView(execution);
          },
        ),
      ),
    );
  }

  Widget _buildExecutionView(Execution execution) {
    final colors = Theme.of(context).colorScheme;
    final isRunning = execution.status == ExecutionStatus.running ||
        execution.status == ExecutionStatus.waiting ||
        execution.status == ExecutionStatus.paused;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(TomathicsSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status header
          TomathicsPanel(
            padding: const EdgeInsets.all(TomathicsSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _getStatusColor(execution.status, colors).withValues(alpha: 0.2),
                        borderRadius: TomathicsRadius.mdAll,
                      ),
                      child: Icon(
                        _getStatusIcon(execution.status),
                        color: _getStatusColor(execution.status, colors),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: TomathicsSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Execução #${execution.id.substring(0, 8)}',
                            style: TomathicsTypography.titleLarge.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: TomathicsSpacing.xs),
                          TomathicsStatusBadge(
                            status: _mapExecutionStatus(execution.status),
                            label: _getStatusLabel(execution.status),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TomathicsSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoColumn('Iniciado em', _formatDateTime(execution.createdAt)),
                    ),
                    if (execution.status == ExecutionStatus.completed ||
                        execution.status == ExecutionStatus.failed ||
                        execution.status == ExecutionStatus.cancelled)
                      Expanded(
                        child: _buildInfoColumn('Finalizado em', _formatDateTime(execution.updatedAt)),
                      ),
                    if (execution.status == ExecutionStatus.completed ||
                        execution.status == ExecutionStatus.failed ||
                        execution.status == ExecutionStatus.cancelled)
                      Expanded(
                        child: _buildInfoColumn(
                          'Duração',
                          _formatDuration(execution.updatedAt.difference(execution.createdAt)),
                        ),
                      ),
                  ],
                ),
                if (execution.recipeId.isNotEmpty) ...[
                  const SizedBox(height: TomathicsSpacing.md),
                  _buildInfoColumn('Receita', execution.recipeId),
                ],
              ],
            ),
          ),

          const SizedBox(height: TomathicsSpacing.lg),

          // Progress indicator for running executions
          if (isRunning) ...[
            TomathicsPanel(
              padding: const EdgeInsets.all(TomathicsSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Progresso',
                    style: TomathicsTypography.titleMedium.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: TomathicsSpacing.md),
                  LinearProgressIndicator(
                    borderRadius: TomathicsRadius.smAll,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                    value: execution.progress,
                  ),
                  const SizedBox(height: TomathicsSpacing.sm),
                  Text(
                    'Executando automação... ${(execution.progress * 100).toInt()}%',
                    style: TomathicsTypography.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TomathicsSpacing.lg),
          ],

          // Events log
          Text(
            'Log de Eventos',
            style: TomathicsTypography.titleMedium.copyWith(
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: TomathicsSpacing.md),
          _buildEventsList(),

          const SizedBox(height: TomathicsSpacing.lg),

          // Failure message
          if (execution.failureMessage != null && execution.failureMessage!.isNotEmpty) ...[
            Text(
              'Erro',
              style: TomathicsTypography.titleMedium.copyWith(
                color: colors.error,
              ),
            ),
            const SizedBox(height: TomathicsSpacing.md),
            TomathicsMessageBanner(
              title: 'Erro na execução',
              message: execution.failureMessage!,
              tone: TomathicsBannerTone.danger,
            ),
            const SizedBox(height: TomathicsSpacing.lg),
          ],

          // Action buttons for completed executions
          if (!isRunning) ...[
            Row(
              children: [
                Expanded(
                  child: TomathicsButton(
                    label: 'Voltar às Execuções',
                    variant: TomathicsButtonVariant.outline,
                    onPressed: () => context.go('/executions'),
                    icon: Icons.arrow_back_rounded,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEventsList() {
    return FutureBuilder<ExecutionEventPage>(
      future: _eventsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return TomathicsPanel(
            padding: const EdgeInsets.all(TomathicsSpacing.lg),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: TomathicsSpacing.md),
                  Text(
                    'Carregando eventos...',
                    style: TomathicsTypography.bodyMedium.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return TomathicsPanel(
            padding: const EdgeInsets.all(TomathicsSpacing.lg),
            child: Center(
              child: Text(
                'Erro ao carregar eventos',
                style: TomathicsTypography.bodyMedium.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          );
        }

        final events = snapshot.data?.data ?? [];

        if (events.isEmpty) {
          return TomathicsPanel(
            padding: const EdgeInsets.all(TomathicsSpacing.lg),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: TomathicsSpacing.md),
                  Text(
                    'Nenhum evento registrado',
                    style: TomathicsTypography.bodyMedium.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return TomathicsPanel(
          padding: const EdgeInsets.all(TomathicsSpacing.md),
          child: Column(
            children: events.reversed.map((event) => _buildEventTile(event)).toList(),
          ),
        );
      },
    );
  }

  Widget _buildEventTile(ExecutionEvent event) {
    final colors = Theme.of(context).colorScheme;
    final isError = event.status == ExecutionStatus.failed;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TomathicsSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6, right: TomathicsSpacing.sm),
            decoration: BoxDecoration(
              color: isError ? colors.error : colors.primary,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      event.type,
                      style: TomathicsTypography.labelMedium.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: TomathicsSpacing.sm),
                    Text(
                      _formatDateTime(event.createdAt),
                      style: TomathicsTypography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (isError) ...[
                      const SizedBox(width: TomathicsSpacing.sm),
                      TomathicsStatusBadge(
                        status: TomathicsStatus.attention,
                        label: 'ERRO',
                        compact: true,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: TomathicsSpacing.xs),
                Text(
                  event.message,
                  style: TomathicsTypography.bodyMedium.copyWith(
                    color: isError ? colors.error : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TomathicsTypography.labelSmall.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: TomathicsSpacing.xs),
        Text(
          value,
          style: TomathicsTypography.bodyMedium.copyWith(
            color: colors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(String error) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 64,
            color: colors.error,
          ),
          const SizedBox(height: TomathicsSpacing.md),
          Text(
            'Erro ao carregar execução',
            style: TomathicsTypography.titleMedium.copyWith(
              color: colors.error,
            ),
          ),
          const SizedBox(height: TomathicsSpacing.xs),
          Text(
            error,
            style: TomathicsTypography.bodyMedium.copyWith(
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: TomathicsSpacing.lg),
          TomathicsButton(
            label: 'Tentar novamente',
            variant: TomathicsButtonVariant.primary,
            onPressed: _onRefresh,
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(ExecutionStatus status, ColorScheme colors) {
    switch (status) {
      case ExecutionStatus.queued:
        return colors.tertiary;
      case ExecutionStatus.running:
        return colors.primary;
      case ExecutionStatus.waiting:
        return colors.tertiary;
      case ExecutionStatus.paused:
        return colors.secondary;
      case ExecutionStatus.completed:
        return colors.secondary;
      case ExecutionStatus.failed:
        return colors.error;
      case ExecutionStatus.cancelled:
        return colors.outline;
    }
  }

  IconData _getStatusIcon(ExecutionStatus status) {
    switch (status) {
      case ExecutionStatus.queued:
        return Icons.schedule_rounded;
      case ExecutionStatus.running:
        return Icons.play_circle_rounded;
      case ExecutionStatus.waiting:
        return Icons.pause_circle_rounded;
      case ExecutionStatus.paused:
        return Icons.pause_circle_rounded;
      case ExecutionStatus.completed:
        return Icons.check_circle_rounded;
      case ExecutionStatus.failed:
        return Icons.error_rounded;
      case ExecutionStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }

  TomathicsStatus _mapExecutionStatus(ExecutionStatus status) {
    switch (status) {
      case ExecutionStatus.queued:
        return TomathicsStatus.waiting;
      case ExecutionStatus.running:
        return TomathicsStatus.running;
      case ExecutionStatus.waiting:
        return TomathicsStatus.waiting;
      case ExecutionStatus.paused:
        return TomathicsStatus.paused;
      case ExecutionStatus.completed:
        return TomathicsStatus.completed;
      case ExecutionStatus.failed:
        return TomathicsStatus.failed;
      case ExecutionStatus.cancelled:
        return TomathicsStatus.blocked;
    }
  }

  String _getStatusLabel(ExecutionStatus status) {
    switch (status) {
      case ExecutionStatus.queued:
        return 'Na fila';
      case ExecutionStatus.running:
        return 'Executando';
      case ExecutionStatus.waiting:
        return 'Aguardando';
      case ExecutionStatus.paused:
        return 'Pausado';
      case ExecutionStatus.completed:
        return 'Concluído';
      case ExecutionStatus.failed:
        return 'Falhou';
      case ExecutionStatus.cancelled:
        return 'Cancelado';
    }
  }

  String _formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}min ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}min ${seconds}s';
    }
    return '${seconds}s';
  }
}