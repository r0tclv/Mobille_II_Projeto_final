import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tomathics_design_system/tomathics_design_system.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

/// Screen showing the list of executions with pull-to-refresh
class ExecutionsListScreen extends StatefulWidget {
  const ExecutionsListScreen({
    required this.repository,
    super.key,
  });

  final TomathicsRepository repository;

  @override
  State<ExecutionsListScreen> createState() => _ExecutionsListScreenState();
}

class _ExecutionsListScreenState extends State<ExecutionsListScreen> {
  late Future<ExecutionPage> _executionsFuture;
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadExecutions();
  }

  void _loadExecutions() {
    setState(() {
      _executionsFuture = widget.repository.listExecutions();
    });
  }

  Future<void> _onRefresh() async {
    _loadExecutions();
    await _executionsFuture;
  }

  List<Execution> _filterExecutions(List<Execution> executions) {
    if (_filterStatus == 'all') return executions;
    return executions.where((e) => e.status.name == _filterStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          slivers: [
            // Filter bar
            SliverPersistentHeader(
              pinned: true,
              delegate: _FilterBarDelegate(
                filterStatus: _filterStatus,
                onFilterChanged: (value) => setState(() => _filterStatus = value),
              ),
            ),

            // Executions list
            FutureBuilder<ExecutionPage>(
              future: _executionsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return SliverFillRemaining(
                    child: _buildErrorState(snapshot.error.toString()),
                  );
                }

                final executions = _filterExecutions(snapshot.data?.data ?? []);

                if (executions.isEmpty) {
                  return SliverFillRemaining(
                    child: _buildEmptyState(),
                  );
                }

                return _buildListView(executions);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListView(List<Execution> executions) {
    return SliverList.separated(
      itemCount: executions.length,
      separatorBuilder: (_, _) => const SizedBox(height: TomathicsSpacing.sm),
      itemBuilder: (context, index) {
        final execution = executions[index];
        return _ExecutionListTile(
          execution: execution,
          onTap: () => context.go('/executions/${execution.id}'),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.play_circle_outline_rounded,
            size: 64,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: TomathicsSpacing.md),
          Text(
            _filterStatus == 'all' ? 'Nenhuma execução encontrada' : 'Nenhuma execução com status "$_filterStatus"',
            style: TomathicsTypography.titleMedium.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: TomathicsSpacing.xs),
          Text(
            'Execute uma receita para ver o histórico aqui',
            style: TomathicsTypography.bodyMedium.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 64,
            color: colorScheme.error,
          ),
          const SizedBox(height: TomathicsSpacing.md),
          Text(
            'Erro ao carregar execuções',
            style: TomathicsTypography.titleMedium.copyWith(
              color: colorScheme.error,
            ),
          ),
          const SizedBox(height: TomathicsSpacing.xs),
          Text(
            error,
            style: TomathicsTypography.bodyMedium.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: TomathicsSpacing.lg),
          TomathicsButton(
            label: 'Tentar novamente',
            variant: TomathicsButtonVariant.primary,
            onPressed: _loadExecutions,
          ),
        ],
      ),
    );
  }
}

class _FilterBarDelegate extends SliverPersistentHeaderDelegate {
  _FilterBarDelegate({
    required this.filterStatus,
    required this.onFilterChanged,
  });

  final String filterStatus;
  final ValueChanged<String> onFilterChanged;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final colors = Theme.of(context).colorScheme;
    final opacity = (shrinkOffset / maxExtent).clamp(0.0, 1.0);

    return Container(
      color: colors.surface.withValues(alpha: 0.9 + opacity * 0.1),
      padding: const EdgeInsets.fromLTRB(
        TomathicsSpacing.md,
        TomathicsSpacing.md,
        TomathicsSpacing.md,
        TomathicsSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', 'Todas', colors),
                  const SizedBox(width: TomathicsSpacing.sm),
                  _buildFilterChip('queued', 'Na fila', colors),
                  const SizedBox(width: TomathicsSpacing.sm),
                  _buildFilterChip('running', 'Executando', colors),
                  const SizedBox(width: TomathicsSpacing.sm),
                  _buildFilterChip('waiting', 'Aguardando', colors),
                  const SizedBox(width: TomathicsSpacing.sm),
                  _buildFilterChip('paused', 'Pausado', colors),
                  const SizedBox(width: TomathicsSpacing.sm),
                  _buildFilterChip('completed', 'Concluído', colors),
                  const SizedBox(width: TomathicsSpacing.sm),
                  _buildFilterChip('failed', 'Falhou', colors),
                  const SizedBox(width: TomathicsSpacing.sm),
                  _buildFilterChip('cancelled', 'Cancelado', colors),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label, ColorScheme colors) {
    final isSelected = filterStatus == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onFilterChanged(value),
      selectedColor: colors.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected ? colors.onPrimaryContainer : colors.onSurfaceVariant,
      ),
      side: BorderSide(
        color: isSelected ? colors.primary : colors.outlineVariant,
      ),
    );
  }

  @override
  double get maxExtent => 80;

  @override
  double get minExtent => 80;

  @override
  bool shouldRebuild(covariant _FilterBarDelegate oldDelegate) {
    return oldDelegate.filterStatus != filterStatus;
  }
}

class _ExecutionListTile extends StatelessWidget {
  const _ExecutionListTile({
    required this.execution,
    required this.onTap,
  });

  final Execution execution;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = _getStatusColor(execution.status, colorScheme);
    final statusIcon = _getStatusIcon(execution.status);

    return InkWell(
      onTap: onTap,
      borderRadius: TomathicsRadius.mdAll,
      child: TomathicsPanel(
        padding: const EdgeInsets.all(TomathicsSpacing.md),
        child: Row(
          children: [
            // Status indicator
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.2),
                borderRadius: TomathicsRadius.mdAll,
              ),
              child: Icon(
                statusIcon,
                color: statusColor,
                size: 24,
              ),
            ),
            const SizedBox(width: TomathicsSpacing.md),

            // Execution info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Execução #${execution.id.substring(0, 8)}',
                          style: TomathicsTypography.titleMedium.copyWith(
                            color: colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TomathicsStatusBadge(
                        status: _mapExecutionStatus(execution.status),
                        label: _getStatusLabel(execution.status),
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: TomathicsSpacing.xs),
                  Text(
                    'Receita: ${execution.recipeId}',
                    style: TomathicsTypography.bodySmall.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: TomathicsSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: TomathicsSpacing.xs),
                      Text(
                        _formatDateTime(execution.createdAt),
                        style: TomathicsTypography.bodySmall.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (execution.status == ExecutionStatus.completed ||
                          execution.status == ExecutionStatus.failed ||
                          execution.status == ExecutionStatus.cancelled) ...[
                        const SizedBox(width: TomathicsSpacing.md),
                        Icon(
                          Icons.timer_rounded,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: TomathicsSpacing.xs),
                        Text(
                          _formatDuration(execution.updatedAt.difference(execution.createdAt)),
                          style: TomathicsTypography.bodySmall.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Progress indicator for running executions
            if (execution.status == ExecutionStatus.running ||
                execution.status == ExecutionStatus.waiting ||
                execution.status == ExecutionStatus.paused) ...[
              const SizedBox(width: TomathicsSpacing.md),
              SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  value: execution.progress,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                ),
              ),
            ],
          ],
        ),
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
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays > 0) {
      return '${diff.inDays}d atrás';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h atrás';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}min atrás';
    }
    return 'Agora';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    } else if (minutes > 0) {
      return '${minutes}min ${seconds}s';
    }
    return '${seconds}s';
  }
}