import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/core/widgets/brand_mark.dart';
import 'package:beeact_mobile/core/widgets/hexagon_background.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isRegisterMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              BrandTheme.night,
              Color(0xFF0C1823),
              BrandTheme.panelSoft,
            ],
          ),
        ),
        child: Stack(
          children: [
            const Align(
              alignment: Alignment.topCenter,
              child: HexagonBackground(height: 300),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight - 48),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Card(
                            elevation: 8,
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Center(child: BrandMark()),
                                  const SizedBox(height: 16),
                                  Text(
                                    'BeeACT',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: BrandTheme.text,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    _isRegisterMode
                                        ? l10n.createAccount
                                        : l10n.welcomeBack,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      height: 1.08,
                                      letterSpacing: -0.8,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.connectBackend,
                                    style: theme.textTheme.bodyMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 24),
                                  if (_isRegisterMode) ...[
                                    TextField(
                                      controller: _nameController,
                                      decoration:
                                          InputDecoration(labelText: l10n.name),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  TextField(
                                    controller: _emailController,
                                    decoration:
                                        InputDecoration(labelText: l10n.email),
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _passwordController,
                                    decoration: InputDecoration(
                                        labelText: l10n.password),
                                    obscureText: true,
                                  ),
                                  const SizedBox(height: 20),
                                  FilledButton(
                                    onPressed:
                                        widget.appState.isBusy ? null : _submit,
                                    child: Text(_isRegisterMode
                                        ? l10n.register
                                        : l10n.login),
                                  ),
                                  const SizedBox(height: 12),
                                  TextButton(
                                    onPressed: widget.appState.isBusy
                                        ? null
                                        : () => setState(
                                              () => _isRegisterMode =
                                                  !_isRegisterMode,
                                            ),
                                    child: Text(
                                      _isRegisterMode
                                          ? l10n.alreadyHaveAccount
                                          : l10n.needAccount,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: BrandTheme.cyan
                                          .withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: BrandTheme.cyan
                                            .withValues(alpha: 0.18),
                                      ),
                                    ),
                                    child: Text(
                                      l10n.secureNetworkBadge,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: BrandTheme.mint,
                                        letterSpacing: 0.5,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  if (widget.appState.errorMessage != null) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      widget.appState.errorMessage!,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: theme.colorScheme.error,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    try {
      if (_isRegisterMode) {
        await widget.appState.register(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          name: _nameController.text.trim(),
          country: 'RO',
        );
      } else {
        await widget.appState.login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(widget.appState.errorMessage ??
                context.l10n.authenticationFailed)),
      );
    }
  }
}
