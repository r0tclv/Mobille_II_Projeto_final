import 'package:flutter/material.dart';
import 'package:tomathics_design_system/tomathics_design_system.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

/// Profile screen showing user info and settings
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    required this.repository,
    required this.currentSession,
    required this.onSignOut,
    super.key,
  });

  final TomathicsRepository repository;
  final DemoSession currentSession;
  final VoidCallback onSignOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _displayName = '';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _displayName = widget.currentSession.displayName;
    _email = widget.currentSession.email;
    _darkModeEnabled = _getCurrentThemeMode() == ThemeMode.dark;
  }

  ThemeMode _getCurrentThemeMode() {
    // This would come from the app state in a real implementation
    return ThemeMode.system;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Profile header
          SliverToBoxAdapter(
            child: _buildProfileHeader(colorScheme),
          ),

          // Settings sections
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(TomathicsSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Conta'),
                  _buildAccountSettings(),
                  const SizedBox(height: TomathicsSpacing.lg),

                  _buildSectionTitle('Aparência'),
                  _buildAppearanceSettings(),
                  const SizedBox(height: TomathicsSpacing.lg),

                  _buildSectionTitle('Notificações'),
                  _buildNotificationSettings(),
                  const SizedBox(height: TomathicsSpacing.lg),

                  _buildSectionTitle('Sobre'),
                  _buildAboutSection(),
                  const SizedBox(height: TomathicsSpacing.xl),

                  // Sign out button
                  SizedBox(
                    width: double.infinity,
                    child: TomathicsButton(
                      label: 'Sair da conta',
                      variant: TomathicsButtonVariant.danger,
                      icon: Icons.logout_rounded,
                      onPressed: _confirmSignOut,
                    ),
                  ),
                  const SizedBox(height: TomathicsSpacing.xl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        TomathicsSpacing.lg,
        TomathicsSpacing.lg + kToolbarHeight,
        TomathicsSpacing.lg,
        TomathicsSpacing.lg,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.primaryContainer,
            colorScheme.surface,
          ],
        ),
      ),
      child: Column(
        children: [
          // Avatar
          CircleAvatar(
            radius: 56,
            backgroundColor: colorScheme.primary,
            child: Text(
              _displayName.isNotEmpty ? _displayName[0].toUpperCase() : '?',
              style: TomathicsTypography.headlineLarge.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: TomathicsSpacing.md),

          // Name
          Text(
            _displayName.isNotEmpty ? _displayName : 'Usuário Demo',
            style: TomathicsTypography.headlineSmall.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: TomathicsSpacing.xs),

          // Email
          Text(
            _email,
            style: TomathicsTypography.bodyMedium.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: TomathicsSpacing.sm),

          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: TomathicsSpacing.md,
              vertical: TomathicsSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              borderRadius: TomathicsRadius.pillAll,
            ),
            child: Text(
              'Conta Demo',
              style: TomathicsTypography.labelSmall.copyWith(
                color: colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: TomathicsSpacing.sm),
      child: Text(
        title,
        style: TomathicsTypography.labelLarge.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildAccountSettings() {
    final colorScheme = Theme.of(context).colorScheme;
    return TomathicsPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSettingsTile(
            icon: Icons.person_outline_rounded,
            title: 'Nome de exibição',
            subtitle: _displayName,
            trailing: TomathicsButton(
              label: 'Editar',
              variant: TomathicsButtonVariant.outline,
              compact: true,
              onPressed: _editDisplayName,
            ),
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.email_outlined,
            title: 'E-mail',
            subtitle: _email,
            trailing: const Icon(Icons.lock_outline_rounded, size: 20),
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.lock_outline_rounded,
            title: 'Alterar senha',
            subtitle: 'Atualizar credenciais de acesso',
            onTap: _changePassword,
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.delete_outline_rounded,
            title: 'Excluir conta',
            subtitle: 'Remover permanentemente seus dados',
            titleColor: colorScheme.error,
            iconColor: colorScheme.error,
            onTap: _confirmDeleteAccount,
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceSettings() {
    return TomathicsPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSettingsTile(
            icon: Icons.dark_mode_outlined,
            title: 'Modo escuro',
            subtitle: 'Alternar entre tema claro e escuro',
            trailing: Switch(
              value: _darkModeEnabled,
              onChanged: _toggleDarkMode,
            ),
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.palette_outlined,
            title: 'Cor do tema',
            subtitle: 'Personalizar cores do aplicativo',
            onTap: _selectThemeColor,
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.text_fields_outlined,
            title: 'Tamanho do texto',
            subtitle: 'Ajustar escala de fonte',
            onTap: _adjustFontSize,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return TomathicsPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notificações push',
            subtitle: 'Receber alertas de execuções',
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: (value) => setState(() => _notificationsEnabled = value),
            ),
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.schedule_outlined,
            title: 'Lembretes de execução',
            subtitle: 'Notificar quando execução iniciar/terminar',
            onTap: _configureExecutionReminders,
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.error_outline_rounded,
            title: 'Alertas de erro',
            subtitle: 'Ser avisado quando execução falhar',
            onTap: _configureErrorAlerts,
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    return TomathicsPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSettingsTile(
            icon: Icons.info_outline_rounded,
            title: 'Versão do aplicativo',
            subtitle: '1.0.0 (build 1)',
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.description_outlined,
            title: 'Termos de uso',
            subtitle: 'Política de privacidade e termos',
            onTap: _showTerms,
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Política de privacidade',
            subtitle: 'Como usamos seus dados',
            onTap: _showPrivacy,
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.code_outlined,
            title: 'Licenças de código aberto',
            subtitle: 'Bibliotecas e dependências usadas',
            onTap: _showLicenses,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    Color? titleColor,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(TomathicsSpacing.md),
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: iconColor ?? colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: TomathicsSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TomathicsTypography.titleSmall.copyWith(
                      color: titleColor ?? colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TomathicsTypography.bodySmall.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing == null && onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 56,
      endIndent: TomathicsSpacing.md,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }

  // Action methods
  void _editDisplayName() {
    final controller = TextEditingController(text: _displayName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar nome'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nome de exibição',
            hintText: 'Digite seu nome',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TomathicsButton(
            label: 'Salvar',
            variant: TomathicsButtonVariant.primary,
            onPressed: () {
              setState(() => _displayName = controller.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Nome atualizado')),
              );
            },
          ),
        ],
      ),
    );
  }

  void _changePassword() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Alterar senha'),
        content: const Text(
          'Esta é uma conta demo. A alteração de senha não está disponível no modo demonstração.',
        ),
        actions: [
          TomathicsButton(
            label: 'Entendido',
            variant: TomathicsButtonVariant.primary,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Excluir conta',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        content: const Text(
          'Esta ação é irreversível. Todos os seus dados, receitas e histórico de execuções serão permanentemente removidos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TomathicsButton(
            label: 'Excluir',
            variant: TomathicsButtonVariant.danger,
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Conta excluída (simulação)'),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _toggleDarkMode(bool value) {
    setState(() => _darkModeEnabled = value);
    // In a real app, this would notify the app state to change theme
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? 'Modo escuro ativado' : 'Modo claro ativado'),
      ),
    );
  }

  void _selectThemeColor() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Seletor de cor em desenvolvimento')),
    );
  }

  void _adjustFontSize() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ajuste de fonte em desenvolvimento')),
    );
  }

  void _configureExecutionReminders() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configuração de lembretes em desenvolvimento')),
    );
  }

  void _configureErrorAlerts() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configuração de alertas em desenvolvimento')),
    );
  }

  void _showTerms() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Termos de uso em desenvolvimento')),
    );
  }

  void _showPrivacy() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Política de privacidade em desenvolvimento')),
    );
  }

  void _showLicenses() {
    showLicensePage(context: context, applicationName: 'Tomathics', applicationVersion: '1.0.0');
  }

  void _confirmSignOut() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta'),
        content: const Text('Tem certeza que deseja sair?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TomathicsButton(
            label: 'Sair',
            variant: TomathicsButtonVariant.danger,
            onPressed: () {
              Navigator.pop(context);
              widget.onSignOut();
            },
          ),
        ],
      ),
    );
  }
}