import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:tomathics_design_system/tomathics_design_system.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import '../../core/di/service_locator.dart';
import '../../core/viewmodel/recipe_editor_viewmodel.dart';

/// Screen for creating or editing a recipe (MVVM pattern)
class RecipeEditorScreen extends StatelessWidget {
  const RecipeEditorScreen({
    required this.recipeId,
    super.key,
  });

  final String? recipeId;

  bool get isEditing => recipeId != null;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecipeEditorViewModel>(
      create: (_) => context.services.createRecipeEditorViewModel(recipeId: recipeId)
        ..initialize(),
      child: const _RecipeEditorView(),
    );
  }
}

class _RecipeEditorView extends StatelessWidget {
  const _RecipeEditorView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RecipeEditorViewModel>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(viewModel.isEditing ? 'Editar Receita' : 'Nova Receita'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/recipes'),
        ),
        actions: [
          if (viewModel.isEditing)
            IconButton(
              tooltip: 'Excluir',
              icon: Icon(Icons.delete_outline_rounded, color: colorScheme.error),
              onPressed: () => _confirmDelete(context, viewModel),
            ),
        ],
      ),
      body: viewModel.isLoadingRecipe
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(TomathicsSpacing.md),
                children: [
                  // Name field
                  TomathicsTextField(
                    label: 'Nome da Receita *',
                    hint: 'Ex: Backup Diário do Banco de Dados',
                    controller: viewModel.nameController,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icon(Icons.title_rounded, color: colorScheme.onSurfaceVariant),
                    errorText: viewModel.nameError,
                    onChanged: (_) => viewModel.clearErrors(),
                  ),
                  const SizedBox(height: TomathicsSpacing.md),

                  // Description field
                  TomathicsTextField(
                    label: 'Descrição',
                    hint: 'Descreva o que esta automação faz...',
                    controller: viewModel.descriptionController,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icon(Icons.description_rounded, color: colorScheme.onSurfaceVariant),
                    maxLines: 3,
                  ),
                  const SizedBox(height: TomathicsSpacing.md),

                  // Target ID field
                  TomathicsTextField(
                    label: 'Target ID *',
                    hint: 'Identificador do destino da automação',
                    controller: viewModel.targetIdController,
                    textInputAction: TextInputAction.done,
                    prefixIcon: Icon(Icons.computer_rounded, color: colorScheme.onSurfaceVariant),
                    errorText: viewModel.targetIdError,
                    onChanged: (_) => viewModel.clearErrors(),
                  ),
                  const SizedBox(height: TomathicsSpacing.xxl),

                  // Graph editor section
                  TomathicsPanel(
                    padding: const EdgeInsets.all(TomathicsSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.account_tree_rounded,
                              color: colorScheme.primary,
                              size: 24,
                            ),
                            const SizedBox(width: TomathicsSpacing.sm),
                            Text(
                              'Editor de Automação (Visual)',
                              style: TomathicsTypography.titleMedium.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: TomathicsSpacing.md),
                        Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: TomathicsRadius.mdAll,
                            border: Border.all(color: colorScheme.outlineVariant),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 48,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(height: TomathicsSpacing.md),
                                Text(
                                  'Editor Visual de Fluxo',
                                  style: TomathicsTypography.titleMedium.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: TomathicsSpacing.xs),
                                Text(
                                  'Arraste e solte nós para construir a automação',
                                  style: TomathicsTypography.bodyMedium.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: TomathicsSpacing.lg),
                                TomathicsButton(
                                  label: 'Abrir Editor Visual',
                                  variant: TomathicsButtonVariant.outline,
                                  onPressed: () {
                                    // TODO: Navigate to visual editor
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Editor visual será implementado em breve'),
                                      ),
                                    );
                                  },
                                  icon: Icons.open_in_new_rounded,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: TomathicsSpacing.md),
                        if (viewModel.existingRecipe != null) ...[
                          Text(
                            'Nós atuais: ${viewModel.existingRecipe!.graph.nodes.length}',
                            style: TomathicsTypography.bodySmall.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: TomathicsSpacing.xxl),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: TomathicsButton(
                          label: 'Cancelar',
                          variant: TomathicsButtonVariant.outline,
                          onPressed: viewModel.isLoading ? null : () => context.go('/recipes'),
                        ),
                      ),
                      const SizedBox(width: TomathicsSpacing.md),
                      Expanded(
                        child: TomathicsButton(
                          label: viewModel.isEditing ? 'Salvar Alterações' : 'Criar Receita',
                          variant: TomathicsButtonVariant.primary,
                          onPressed: viewModel.isLoading ? null : () => _saveRecipe(context, viewModel),
                          icon: Icons.save_rounded,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  final _formKey = GlobalKey<FormState>();

  Future<void> _saveRecipe(BuildContext context, RecipeEditorViewModel viewModel) async {
    final recipe = await viewModel.saveRecipe();
    if (context.mounted) {
      if (recipe != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(viewModel.isEditing
                ? 'Receita atualizada com sucesso'
                : 'Receita criada com sucesso'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
        context.go('/recipes');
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

  void _confirmDelete(BuildContext context, RecipeEditorViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Receita'),
        content: const Text('Tem certeza que deseja excluir esta receita? Esta ação não pode ser desfeita.'),
        actions: [
          TomathicsButton(
            label: 'Cancelar',
            variant: TomathicsButtonVariant.quiet,
            onPressed: () => Navigator.of(context).pop(),
          ),
          TomathicsButton(
            label: 'Excluir',
            variant: TomathicsButtonVariant.danger,
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteRecipe(context, viewModel);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _deleteRecipe(BuildContext context, RecipeEditorViewModel viewModel) async {
    final success = await viewModel.deleteRecipe();
    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Receita arquivada com sucesso')),
        );
        context.go('/recipes');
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