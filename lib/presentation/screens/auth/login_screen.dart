import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:poc/core/localization/app_localizations.dart';

import '../../../application/auth/auth_provider.dart';
import '../../../application/core/locale_provider.dart';
import '../../../application/core/theme_provider.dart';
import '../../../core/utils/validators.dart';

/// Modern login screen with Material 3 design, proper validation, and advanced UI.
///
/// Architecture Note: This screen follows Clean Architecture by only accessing
/// providers from the application layer. All business logic is handled by use cases
/// and repositories through Riverpod providers.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    // Validate form first
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Get trimmed values
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // Additional validation check
    final emailError = Validators.validateEmail(email);
    final passwordError = Validators.validatePassword(password);
    
    if (emailError != null || passwordError != null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(emailError ?? passwordError ?? l10n.loginError),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(authProvider.notifier).login(email, password);
      // Navigation will be handled by the listener when state updates
      // Don't reset loading here - let the listener handle it
    } catch (e) {
      // If we catch an error here, the listener should also catch it
      // But ensure loading state is reset as a fallback
      if (mounted && _isLoading) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = ref.watch(localeProvider);
    final authState = ref.watch(authProvider);

    // Listen for authentication state changes
    ref.listen(authProvider, (prev, next) {
      // Handle successful login
      if (next.hasValue && next.value!.isAuthenticated) {
        // Reset loading state - router will handle navigation automatically
        if (mounted && _isLoading) {
          setState(() => _isLoading = false);
        }
      }
      // Handle errors - show error message if login fails
      else if (next.hasError) {
        // Only show error if we're currently loading (i.e., login attempt failed)
        if (mounted && _isLoading) {
          final l10n = AppLocalizations.of(context)!;
          final errorMessage = next.error.toString();
          
          setState(() => _isLoading = false);
          
          // Show user-friendly error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                errorMessage.contains('Invalid credentials') ||
                        errorMessage.contains('Email') ||
                        errorMessage.contains('Password') ||
                        errorMessage.contains('Failed to save')
                    ? errorMessage
                        .replaceAll('Exception: ', '')
                        .replaceAll('Invalid credentials: ', '')
                    : l10n.loginError,
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              // App Logo/Icon
              Icon(
                Icons.shopping_bag_outlined,
                size: 80,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 24),
              // Welcome Text
              Text(
                l10n.loginTitle,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.loginSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              // Login Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Email Field
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          enabled: !_isLoading,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: InputDecoration(
                            labelText: l10n.emailLabel,
                            hintText: 'example@email.com',
                            prefixIcon: Icon(
                              Icons.email_outlined,
                              color: colorScheme.primary,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            filled: true,
                            fillColor: colorScheme.surfaceContainerHighest,
                            errorMaxLines: 2,
                          ),
                          validator: (value) {
                            final trimmed = value?.trim() ?? '';
                            if (trimmed.isEmpty) {
                              return l10n.emailRequired;
                            }
                            // Validate email format
                            final emailRegex = RegExp(
                              r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                            );
                            if (!emailRegex.hasMatch(trimmed)) {
                              return l10n.emailInvalid;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        // Password Field
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          enabled: !_isLoading,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          onFieldSubmitted: (_) => _handleLogin(),
                          decoration: InputDecoration(
                            labelText: l10n.passwordLabel,
                            hintText: '••••••••',
                            prefixIcon: Icon(
                              Icons.lock_outlined,
                              color: colorScheme.primary,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            filled: true,
                            fillColor: colorScheme.surfaceContainerHighest,
                            errorMaxLines: 2,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.passwordRequired;
                            }
                            // Validate password length (minimum 6 characters)
                            if (value.length < 6) {
                              return l10n.passwordMinLength;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 32),
                        // Login Button
                        FilledButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: _isLoading
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      colorScheme.onPrimary,
                                    ),
                                  ),
                                )
                              : Text(
                                  l10n.loginButton,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Settings Row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Theme Selector
                  IconButton(
                    icon: Icon(
                      theme.brightness == Brightness.dark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    tooltip: l10n.themeSystem,
                    onPressed: () {
                      final currentMode = ref.read(themeProvider);
                      final newMode = currentMode == ThemeMode.light
                          ? ThemeMode.dark
                          : ThemeMode.light;
                      ref.read(themeProvider.notifier).updateTheme(newMode);
                    },
                  ),
                  const SizedBox(width: 8),
                  // Language Selector
                  PopupMenuButton<Locale>(
                    icon: Icon(
                      Icons.language,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    tooltip: l10n.language,
                    initialValue: locale,
                    onSelected: (value) {
                      ref.read(localeProvider.notifier).updateLocale(value);
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: Locale('en'),
                        child: Row(
                          children: [
                            Text('🇬🇧'),
                            SizedBox(width: 8),
                            Text('English'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: Locale('hi'),
                        child: Row(
                          children: [
                            Text('🇮🇳'),
                            SizedBox(width: 8),
                            Text('हिंदी'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: Locale('fr'),
                        child: Row(
                          children: [
                            Text('🇫🇷'),
                            SizedBox(width: 8),
                            Text('Français'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: Locale('es'),
                        child: Row(
                          children: [
                            Text('🇪🇸'),
                            SizedBox(width: 8),
                            Text('Español'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: Locale('de'),
                        child: Row(
                          children: [
                            Text('🇩🇪'),
                            SizedBox(width: 8),
                            Text('Deutsch'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Register Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.dontHaveAccount,
                    style: theme.textTheme.bodyMedium,
                  ),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            context.go('/register');
                          },
                    child: Text(l10n.signUp),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Info Text
              Text(
                'Use valid email format and password (min 6 chars)',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
