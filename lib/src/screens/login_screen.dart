import 'package:flutter/material.dart';
import 'package:tomathics_design_system/tomathics_design_system.dart';

/// Login screen with demo authentication
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    required this.onSignIn,
    super.key,
  });

  final Future<void> Function() onSignIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'demo@tomathics.local');
  final _passwordController = TextEditingController(text: 'demo');
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.onSignIn();
      if (mounted) {
        // Navigation handled by router redirect
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Falha ao entrar. Tente novamente.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Card(
            margin: const EdgeInsets.all(TomathicsSpacing.screen),
            child: Padding(
              padding: const EdgeInsets.all(TomathicsSpacing.xxl),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Logo/Title
                    Icon(
                      TomathicsIcons.nodes.flow,
                      size: 64,
                      color: colors.primary,
                    ),
                    const SizedBox(height: TomathicsSpacing.lg),
                    Text(
                      'Tomathics',
                      style: TomathicsTypography.display.copyWith(
                        color: colors.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: TomathicsSpacing.xs),
                    Text(
                      'Plataforma de Automação Visual',
                      style: TomathicsTypography.bodyMedium.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: TomathicsSpacing.xxl),

                    // Error message
                    if (_errorMessage != null) ...[
                      TomathicsMessageBanner(
                        title: 'Erro',
                        message: _errorMessage!,
                        tone: TomathicsBannerTone.danger,
                        onDismiss: () => setState(() => _errorMessage = null),
                      ),
                      const SizedBox(height: TomathicsSpacing.md),
                    ],

                    // Email field
                    TomathicsTextField(
                      label: 'E-mail',
                      hint: 'seu@email.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icon(TomathicsIcons.actions.search, size: 20),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'E-mail é obrigatório';
                        }
                        if (!value.contains('@')) {
                          return 'E-mail inválido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: TomathicsSpacing.md),

                    // Password field
                    TomathicsTextField(
                      label: 'Senha',
                      hint: '••••••••',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      prefixIcon: Icon(TomathicsIcons.actions.more, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? TomathicsIcons.actions.visibilityOff
                              : TomathicsIcons.actions.visibility,
                          size: 20,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Senha é obrigatória';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: TomathicsSpacing.md),

                    // Remember me & Forgot password
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          onChanged: (value) =>
                              setState(() => _rememberMe = value ?? false),
                        ),
                        Flexible(
                          child: Text(
                            'Manter conectado',
                            style: TomathicsTypography.bodyMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            // TODO: Implement forgot password
                          },
                          child: const Text('Esqueci a senha'),
                        ),
                      ],
                    ),
                    const SizedBox(height: TomathicsSpacing.lg),

                    // Sign in button
                    TomathicsButton(
                      label: 'Entrar',
                      onPressed: _isLoading ? null : _handleSignIn,
                      variant: TomathicsButtonVariant.primary,
                      icon: TomathicsIcons.actions.forward,
                    ),
                    const SizedBox(height: TomathicsSpacing.lg),

                    // Demo notice
                    Container(
                      padding: const EdgeInsets.all(TomathicsSpacing.md),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: TomathicsRadius.mdAll,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: TomathicsSpacing.sm),
                              Expanded(
                                child: Text(
                                  'Modo demonstração: use qualquer credencial',
                                  style: TomathicsTypography.bodySmall.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: TomathicsSpacing.xs),
                          Text(
                            'E-mail: demo@tomathics.local\nSenha: demo',
                            style: TomathicsTypography.code.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  }
}