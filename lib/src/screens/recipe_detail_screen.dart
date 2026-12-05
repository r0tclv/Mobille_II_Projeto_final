import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:tomathics_design_system/tomathics_design_system.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import '../../core/di/service_locator.dart';
import '../../core/viewmodel/recipe_detail_viewmodel.dart';

/// Screen showing detailed view of a recipe (MVVM pattern)
class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({
    required this.recipeId,
    super.key,
  });

  final String recipeId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecipeDetailViewModel>(
      create: (_) => context.services.createRecipeDetailViewModel(recipeId)
        ..loadRecipe(),
      child: const _RecipeDetailView(),
    );
  }
}

class _RecipeDetailView extends StatelessWidget {
  const _RecipeDetailView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RecipeDetailViewModel>();
    final colorScheme = Theme.of(context).colorScheme;
    final recipe = viewModel.recipe;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da Receita'),
        actions: [
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => context.go('/recipes/${viewModel.recipeId}/edit'),
          ),
        ],
      ),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : viewModel.error != null
              ? _buildErrorState(viewModel.error!)
              : recipe == null
                  ? const Center(child: Text('Receita não encontrada'))
                  : _buildRecipeDetail(recipe),
      floatingActionButton: (viewModel.isLoading || viewModel.error != null || recipe == null)
          ? const SizedBox.shrink()
          : FloatingActionButton.extended(
              onPressed: viewModel.isExecuting ? null : () => _executeRecipe(context, viewModel),
              icon: viewModel.isExecuting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow_rounded),
              label: Text(viewModel.isExecuting ? 'Executando...' : 'Executar'),
            ),
    );
  }

  Widget _buildRecipeDetail(Recipe recipe) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(TomathicsSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          TomathicsPanel(
            padding: const EdgeInsets.all(TomathicsSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: TomathicsRadius.mdAll,
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: colorScheme.onPrimaryContainer,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: TomathicsSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recipe.name,
                            style: TomathicsTypography.titleLarge.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: TomathicsSpacing.xs),
                          Wrap(
                            spacing: TomathicsSpacing.xs,
                            runSpacing: TomathicsSpacing.xs,
                            children: [
                              TomathicsStatusBadge(
                                status: recipe.status == RecipeStatus.active
                                    ? TomathicsStatus.idle
                                    : TomathicsStatus.stale,
                                label: recipe.status == RecipeStatus.active ? 'Ativo' : 'Arquivado',
                              ),
                              TomathicsStatusBadge(
                                status: TomathicsStatus.idle,
                                label: '${recipe.graph.nodes.length} nós',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TomathicsSpacing.md),
                Text(
                  recipe.description.isEmpty ? 'Sem descrição' : recipe.description,
                  style: TomathicsTypography.bodyMedium.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: TomathicsSpacing.lg),

          // Graph nodes
          Text(
            'Nós da Automação',
            style: TomathicsTypography.titleMedium.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: TomathicsSpacing.md),

          if (recipe.graph.nodes.isEmpty) ...[
            TomathicsPanel(
              padding: const EdgeInsets.all(TomathicsSpacing.lg),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.add_circle_outline_rounded,
                      size: 48,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: TomathicsSpacing.md),
                    Text(
                      'Nenhum nó configurado',
                      style: TomathicsTypography.titleMedium.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: TomathicsSpacing.xs),
                    Text(
                      'Edite a receita para adicionar nós de automação',
                      style: TomathicsTypography.bodyMedium.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recipe.graph.nodes.length,
              separatorBuilder: (_, _) => const SizedBox(height: TomathicsSpacing.sm),
              itemBuilder: (context, index) {
                final node = recipe.graph.nodes[index];
                return _buildNodeCard(node, colorScheme);
              },
            ),
          ],

          const SizedBox(height: TomathicsSpacing.lg),

          // Edges
          if (recipe.graph.edges.isNotEmpty) ...[
            Text(
              'Conexões',
              style: TomathicsTypography.titleMedium.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: TomathicsSpacing.md),
            TomathicsPanel(
              padding: const EdgeInsets.all(TomathicsSpacing.md),
              child: Column(
                children: recipe.graph.edges.map((edge) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: TomathicsSpacing.xs),
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: TomathicsSpacing.sm),
                        Expanded(
                          child: Text(
                            '${_getNodeTitle(recipe, edge.source)} → ${_getNodeTitle(recipe, edge.target)}',
                            style: TomathicsTypography.bodyMedium.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: TomathicsSpacing.lg),
          ],

          // Metadata
          TomathicsPanel(
            padding: const EdgeInsets.all(TomathicsSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Metadados',
                  style: TomathicsTypography.titleSmall.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: TomathicsSpacing.md),
                _buildMetadataRow('ID', recipe.id),
                _buildMetadataRow('Criado em', _formatDateTime(recipe.createdAt)),
                _buildMetadataRow('Atualizado em', _formatDateTime(recipe.updatedAt)),
                _buildMetadataRow('Target ID', recipe.targetId),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNodeCard(AutomationNode node, ColorScheme colorScheme) {
    return TomathicsPanel(
      padding: const EdgeInsets.all(TomathicsSpacing.md),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getNodeColor(node.type, colorScheme).withValues(alpha: 0.2),
              borderRadius: TomathicsRadius.mdAll,
            ),
            child: Icon(
              _getNodeIcon(node.type),
              color: _getNodeColor(node.type, colorScheme),
              size: 20,
            ),
          ),
          const SizedBox(width: TomathicsSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  node.title,
                  style: TomathicsTypography.titleSmall.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: TomathicsSpacing.xs),
                Text(
                  node.type.name,
                  style: TomathicsTypography.labelSmall.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (node.config.values.isNotEmpty)
            TomathicsStatusBadge(
              status: TomathicsStatus.idle,
              label: '${node.config.values.length} config.',
              compact: true,
            ),
        ],
      ),
    );
  }

  Widget _buildMetadataRow(String label, String value) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TomathicsSpacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TomathicsTypography.bodySmall.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TomathicsTypography.bodyMedium.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getNodeTitle(Recipe recipe, String nodeId) {
    final node = recipe.graph.nodes.where((n) => n.id == nodeId).firstOrNull;
    return node?.title ?? nodeId;
  }

  Color _getNodeColor(AutomationNodeType type, ColorScheme colorScheme) {
    switch (type) {
      case AutomationNodeType.trigger:
        return colorScheme.primary;
      case AutomationNodeType.action:
        return colorScheme.secondary;
      case AutomationNodeType.condition:
        return colorScheme.tertiary;
      case AutomationNodeType.scene:
        return colorScheme.error;
      case AutomationNodeType.observe:
        return Colors.orange;
      case AutomationNodeType.wait:
        return Colors.purple;
      case AutomationNodeType.repeat:
        return Colors.teal;
    }
  }

  IconData _getNodeIcon(AutomationNodeType type) {
    switch (type) {
      case AutomationNodeType.trigger:
        return Icons.play_circle_rounded;
      case AutomationNodeType.action:
        return Icons.bolt_rounded;
      case AutomationNodeType.condition:
        return Icons.rule_rounded;
      case AutomationNodeType.scene:
        return Icons.theaters_rounded;
      case AutomationNodeType.observe:
        return Icons.visibility_rounded;
      case AutomationNodeType.wait:
        return Icons.timer_rounded;
      case AutomationNodeType.repeat:
        return Icons.repeat_rounded;
    }
  }

  String _formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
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
            'Erro ao carregar receita',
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
            onPressed: () => context.read<RecipeDetailViewModel>().loadRecipe(),
          ),
        ],
      ),
    );
  }

  Future<void> _executeRecipe(BuildContext context, RecipeDetailViewModel viewModel) async {
    final execution = await viewModel.startExecution();
    if (context.mounted) {
      if (execution != null) {
        context.go('/executions/${execution.id}');
      } else if (viewModel.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(viewModel.error!),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}