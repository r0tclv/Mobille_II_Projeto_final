import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:tomathics_design_system/tomathics_design_system.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import '../core/di/service_locator.dart';
import '../core/viewmodel/recipes_list_viewmodel.dart';

/// Screen showing the list of recipes with pull-to-refresh and search (MVVM pattern)
class RecipesListScreen extends StatelessWidget {
  const RecipesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecipesListViewModel>(
      create: (_) => context.services.createRecipesListViewModel()..loadRecipes(),
      child: const _RecipesListView(),
    );
  }
}

class _RecipesListView extends StatefulWidget {
  const _RecipesListView();

  @override
  State<_RecipesListView> createState() => _RecipesListViewState();
}

class _RecipesListViewState extends State<_RecipesListView> {
  String _searchQuery = '';
  bool _isGridView = false;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RecipesListViewModel>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => viewModel.refreshData(),
        child: CustomScrollView(
          slivers: [
            // Search bar
            SliverPersistentHeader(
              pinned: true,
              delegate: _SearchBarDelegate(
                searchQuery: _searchQuery,
                onSearchChanged: (value) {
                  setState(() => _searchQuery = value);
                  viewModel.setSearchQuery(value);
                },
                onViewToggle: () => setState(() => _isGridView = !_isGridView),
                isGridView: _isGridView,
              ),
            ),

            // Recipes list/grid
            _buildRecipesList(viewModel),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/recipes/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova Receita'),
      ),
    );
  }

  Widget _buildRecipesList(RecipesListViewModel viewModel) {
    if (viewModel.isLoading && viewModel.items.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (viewModel.error != null && viewModel.items.isEmpty) {
      return SliverFillRemaining(
        child: _buildErrorState(viewModel.error!),
      );
    }

    if (viewModel.items.isEmpty) {
      return SliverFillRemaining(
        child: _buildEmptyState(),
      );
    }

    if (_isGridView) {
      return _buildGridView(viewModel.items, viewModel);
    }
    return _buildListView(viewModel.items, viewModel);
  }

  Widget _buildListView(List<Recipe> recipes, RecipesListViewModel viewModel) {
    return SliverList.separated(
      itemCount: recipes.length + (viewModel.hasMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: TomathicsSpacing.sm),
      itemBuilder: (context, index) {
        if (index >= recipes.length) {
          // Load more indicator
          if (viewModel.hasMore && !viewModel.isLoading) {
            viewModel.loadMoreRecipes();
          }
          return const Padding(
            padding: EdgeInsets.all(TomathicsSpacing.md),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final recipe = recipes[index];
        return _RecipeListTile(
          recipe: recipe,
          onTap: () => context.go('/recipes/${recipe.id}'),
          onEdit: () => context.go('/recipes/${recipe.id}/edit'),
          onExecute: () => _executeRecipe(recipe.id),
          onDuplicate: () => _duplicateRecipe(recipe.id, viewModel),
          onDelete: () => _deleteRecipe(recipe.id, viewModel),
        );
      },
    );
  }

  Widget _buildGridView(List<Recipe> recipes, RecipesListViewModel viewModel) {
    return SliverPadding(
      padding: const EdgeInsets.all(TomathicsSpacing.md),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 360,
          mainAxisSpacing: TomathicsSpacing.md,
          crossAxisSpacing: TomathicsSpacing.md,
          childAspectRatio: 1.1,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index >= recipes.length) {
              if (viewModel.hasMore && !viewModel.isLoading) {
                viewModel.loadMoreRecipes();
              }
              return const Center(child: CircularProgressIndicator());
            }
            final recipe = recipes[index];
            return _RecipeGridCard(
              recipe: recipe,
              onTap: () => context.go('/recipes/${recipe.id}'),
              onExecute: () => _executeRecipe(recipe.id),
            );
          },
          childCount: recipes.length + (viewModel.hasMore ? 1 : 0),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 64,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: TomathicsSpacing.md),
          Text(
            _searchQuery.isEmpty ? 'Nenhuma receita encontrada' : 'Nenhum resultado para "$_searchQuery"',
            style: TomathicsTypography.titleMedium.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: TomathicsSpacing.xs),
          Text(
            _searchQuery.isEmpty
                ? 'Crie sua primeira receita de automação'
                : 'Tente outro termo de busca',
            style: TomathicsTypography.bodyMedium.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (_searchQuery.isEmpty) ...[
            const SizedBox(height: TomathicsSpacing.lg),
            TomathicsButton(
              label: 'Criar Receita',
              variant: TomathicsButtonVariant.primary,
              icon: TomathicsIcons.actions.forward,
              onPressed: () => context.go('/recipes/new'),
            ),
          ],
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
            'Erro ao carregar receitas',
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
            onPressed: () => context.read<RecipesListViewModel>().refreshData(),
          ),
        ],
      ),
    );
  }

  Future<void> _executeRecipe(String recipeId) async {
    try {
      final viewModel = context.read<RecipesListViewModel>();
      final execution = await viewModel.startExecution(recipeId);
      if (mounted) {
        context.go('/executions/${execution.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao executar: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _duplicateRecipe(String recipeId, RecipesListViewModel viewModel) async {
    final success = await viewModel.duplicateRecipe(recipeId);
    if (mounted) {
      if (!success && viewModel.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(viewModel.error!)),
        );
      }
    }
  }

  Future<void> _deleteRecipe(String recipeId, RecipesListViewModel viewModel) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir receita'),
        content: const Text('Tem certeza que deseja excluir esta receita?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TomathicsButton(
            label: 'Excluir',
            variant: TomathicsButtonVariant.danger,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await viewModel.deleteRecipe(recipeId);
      if (mounted) {
        if (!success && viewModel.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(viewModel.error!)),
          );
        }
      }
    }
  }
}

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  _SearchBarDelegate({
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onViewToggle,
    required this.isGridView,
  });

  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onViewToggle;
  final bool isGridView;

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
            child: TomathicsTextField(
              label: 'Buscar receitas',
              hint: 'Nome, descrição ou tags...',
              prefixIcon: Icon(Icons.search_rounded, size: 20, color: colors.onSurfaceVariant),
              onChanged: onSearchChanged,
            ),
          ),
          const SizedBox(width: TomathicsSpacing.sm),
          IconButton(
            tooltip: isGridView ? 'Visualização em lista' : 'Visualização em grade',
            icon: Icon(isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded),
            onPressed: onViewToggle,
          ),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 100;

  @override
  double get minExtent => 100;

  @override
  bool shouldRebuild(covariant _SearchBarDelegate oldDelegate) {
    return oldDelegate.searchQuery != searchQuery ||
        oldDelegate.isGridView != isGridView;
  }
}

class _RecipeListTile extends StatelessWidget {
  const _RecipeListTile({
    required this.recipe,
    required this.onTap,
    required this.onEdit,
    required this.onExecute,
    required this.onDuplicate,
    required this.onDelete,
  });

  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onExecute;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: TomathicsRadius.mdAll,
      child: TomathicsPanel(
        padding: const EdgeInsets.all(TomathicsSpacing.md),
        child: Row(
          children: [
            // Recipe icon/category
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: TomathicsRadius.mdAll,
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                color: colorScheme.onPrimaryContainer,
                size: 24,
              ),
            ),
            const SizedBox(width: TomathicsSpacing.md),

            // Recipe info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          recipe.name,
                          style: TomathicsTypography.titleMedium.copyWith(
                            color: colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TomathicsSpacing.xs),
                  Text(
                    recipe.description,
                    style: TomathicsTypography.bodySmall.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: TomathicsSpacing.xs),
                  Wrap(
                    spacing: TomathicsSpacing.xs,
                    runSpacing: TomathicsSpacing.xs,
                    children: [
                      if (recipe.graph.nodes.isNotEmpty)
                        TomathicsStatusBadge(
                          status: TomathicsStatus.idle,
                          label: '${recipe.graph.nodes.length} nós',
                        ),
                      TomathicsStatusBadge(
                        status: TomathicsStatus.idle,
                        label: _formatDate(recipe.updatedAt),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Actions
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    onEdit();
                    break;
                  case 'execute':
                    onExecute();
                    break;
                  case 'duplicate':
                    onDuplicate();
                    break;
                  case 'delete':
                    onDelete();
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'execute',
                  child: Row(
                    children: [
                      Icon(Icons.play_arrow_rounded, size: 20, color: colorScheme.primary),
                      const SizedBox(width: TomathicsSpacing.sm),
                      const Text('Executar'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_rounded, size: 20, color: colorScheme.onSurface),
                      const SizedBox(width: TomathicsSpacing.sm),
                      const Text('Editar'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'duplicate',
                  child: Row(
                    children: [
                      Icon(Icons.content_copy_rounded, size: 20, color: colorScheme.onSurface),
                      const SizedBox(width: TomathicsSpacing.sm),
                      const Text('Duplicar'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, size: 20, color: colorScheme.error),
                      const SizedBox(width: TomathicsSpacing.sm),
                      Text('Excluir', style: TextStyle(color: colorScheme.error)),
                    ],
                  ),
                ),
              ],
              child: Icon(Icons.more_vert_rounded, color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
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
}

class _RecipeGridCard extends StatelessWidget {
  const _RecipeGridCard({
    required this.recipe,
    required this.onTap,
    required this.onExecute,
  });

  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onExecute;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: TomathicsRadius.mdAll,
      child: TomathicsPanel(
        padding: const EdgeInsets.all(TomathicsSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: TomathicsRadius.mdAll,
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: colorScheme.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: TomathicsSpacing.sm),
                Expanded(
                  child: Text(
                    recipe.name,
                    style: TomathicsTypography.titleSmall.copyWith(
                      color: colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: TomathicsSpacing.sm),
            Text(
              recipe.description,
              style: TomathicsTypography.bodySmall.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Wrap(
              spacing: TomathicsSpacing.xs,
              runSpacing: TomathicsSpacing.xs,
              children: [
                if (recipe.graph.nodes.isNotEmpty)
                  TomathicsStatusBadge(
                    status: TomathicsStatus.idle,
                    label: '${recipe.graph.nodes.length} nós',
                  ),
              ],
            ),
            const SizedBox(height: TomathicsSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: TomathicsButton(
                    label: 'Executar',
                    variant: TomathicsButtonVariant.primary,
                    compact: true,
                    onPressed: onExecute,
                    icon: Icons.play_arrow_rounded,
                  ),
                ),
                const SizedBox(width: TomathicsSpacing.sm),
                TomathicsButton(
                  label: '',
                  variant: TomathicsButtonVariant.outline,
                  compact: true,
                  onPressed: onTap,
                  icon: Icons.open_in_new_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}