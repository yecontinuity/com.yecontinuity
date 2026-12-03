// lib/ui/feature/auth/register_screen.dart
import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/routing/router.dart';
import 'package:yecontinuity/ui/feature/auth/models/register_request.dart';
import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';
import 'package:yecontinuity/ui/feature/auth/widgets/auth_widgets.dart';

/// Same fields as the web form, split into 4 short steps (onboarding style):
///   1. Name        2. E-mail        3. Password        4. Country + terms
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  static const _stepCount = 4;
  static const _stepDuration = Duration(milliseconds: 320);

  // Extend / replace with the countries your API supports.
  static const _countries = <({String code, String name})>[
    (code: 'PT', name: 'Portugal'),
    (code: 'BR', name: 'Brasil'),
    (code: 'AO', name: 'Angola'),
    (code: 'MZ', name: 'Moçambique'),
    (code: 'CV', name: 'Cabo Verde'),
    (code: 'GW', name: 'Guiné-Bissau'),
    (code: 'ST', name: 'São Tomé e Príncipe'),
    (code: 'TL', name: 'Timor-Leste'),
    (code: 'ES', name: 'Espanha'),
    (code: 'FR', name: 'França'),
    (code: 'GB', name: 'Reino Unido'),
    (code: 'US', name: 'Estados Unidos'),
  ];

  // Adjust to match your backend / web rules.
  static final _passwordRules = <_PasswordRule>[
    _PasswordRule('Pelo menos 8 caracteres', (v) => v.length >= 8),
    _PasswordRule('Uma letra maiúscula', (v) => RegExp(r'[A-Z]').hasMatch(v)),
    _PasswordRule('Uma letra minúscula', (v) => RegExp(r'[a-z]').hasMatch(v)),
    _PasswordRule('Um número', (v) => RegExp(r'\d').hasMatch(v)),
  ];

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _pageController = PageController();
  final _formKeys = List.generate(_stepCount, (_) => GlobalKey<FormState>());

  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _nickname = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  String _countryCode = 'PT';
  bool _acceptedTerms = false;
  bool _termsError = false;

  int _step = 0;
  bool _loading = false;

  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () {
      // TODO: open the terms and conditions page / URL.
    };

  @override
  void dispose() {
    _pageController.dispose();
    _firstName.dispose();
    _lastName.dispose();
    _nickname.dispose();
    _email.dispose();
    _password.dispose();
    _termsTap.dispose();
    super.dispose();
  }

  // ------------------------------ navigation ------------------------------

  void _goTo(int step) {
    _pageController.animateToPage(
      step,
      duration: _stepDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    FocusScope.of(context).unfocus();

    final valid = _formKeys[_step].currentState?.validate() ?? false;

    if (_step == _stepCount - 1) {
      setState(() => _termsError = !_acceptedTerms);
      if (!valid || !_acceptedTerms) return;
      _submit();
      return;
    }

    if (!valid) return;
    HapticFeedback.selectionClick();
    _goTo(_step + 1);
  }

  void _back() {
    FocusScope.of(context).unfocus();
    if (_step > 0) {
      _goTo(_step - 1);
    } else if (context.canPop()) {
      context.pop();
    } else {
      const LoginRoute().go(context);
    }
  }

  // -------------------------------- submit --------------------------------

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      final nickname = _nickname.text.trim();

      // ASSUMED API: adjust to your AuthNotifier if the signature differs.
      await ref
          .read(authProvider.notifier)
          .register(
            RegisterRequest(
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              nickname: nickname.isEmpty ? null : nickname,
              email: _email.text.trim(),
              password: _password.text,
              countryCode: _countryCode,
            ),
          );
      // On success the router redirect takes the user to the app.
    } catch (e) {
      if (!mounted) return;

      final emailTaken = e is DioException && e.response?.statusCode == 409;
      if (emailTaken) _goTo(1);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              emailTaken
                  ? 'Este e-mail já está registado.'
                  : 'Não foi possível criar a conta. Tenta novamente.',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // --------------------------------- UI -----------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _step == _stepCount - 1;

    return PopScope(
      // System back / swipe-back goes to the previous step first.
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _Header(
                step: _step,
                stepCount: _stepCount,
                onBack: _back,
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  // Only the buttons move between steps (validation gate).
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (i) => setState(() => _step = i),
                  children: [
                    _StepPage(
                      formKey: _formKeys[0],
                      title: 'Como te chamas?',
                      subtitle: 'Vamos começar pelo teu nome.',
                      children: [
                        AuthTextField(
                          controller: _firstName,
                          label: 'Primeiro nome',
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.givenName],
                          validator: _required('Indica o teu primeiro nome.'),
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _lastName,
                          label: 'Último nome',
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.familyName],
                          validator: _required('Indica o teu último nome.'),
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _nickname,
                          label: 'Nome alternativo para o chat (opcional)',
                          helper: 'É o nome que as outras pessoas vão ver nas conversas.',
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _next(),
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: TextButton(
                            onPressed: () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                const LoginRoute().go(context);
                              }
                            },
                            child: const Text('Já tens conta? Entrar'),
                          ),
                        ),
                      ],
                    ),
                    _StepPage(
                      formKey: _formKeys[1],
                      title: 'Qual é o teu e-mail?',
                      subtitle: 'Vais usá-lo para entrar na tua conta.',
                      children: [
                        AuthTextField(
                          controller: _email,
                          label: 'E-mail',
                          hint: 'nome@email.com',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.email],
                          onSubmitted: (_) => _next(),
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            if (value.isEmpty) return 'Indica o teu e-mail.';
                            if (!_emailRegex.hasMatch(value)) {
                              return 'E-mail inválido.';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                    _StepPage(
                      formKey: _formKeys[2],
                      title: 'Protege a tua conta',
                      subtitle: 'Escolhe uma palavra-passe segura.',
                      children: [
                        AuthTextField(
                          controller: _password,
                          label: 'Palavra-passe',
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _next(),
                          validator: (v) {
                            final value = v ?? '';
                            if (value.isEmpty) {
                              return 'Escolhe uma palavra-passe.';
                            }
                            final ok = _passwordRules.every(
                              (r) => r.test(value),
                            );
                            return ok
                                ? null
                                : 'A palavra-passe não cumpre os requisitos.';
                          },
                        ),
                        const SizedBox(height: 8),
                        Theme(
                          // Removes the default divider lines of the tile.
                          data: theme.copyWith(
                            dividerColor: Colors.transparent,
                          ),
                          child: ExpansionTile(
                            initiallyExpanded: true,
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(
                              4,
                              0,
                              4,
                              8,
                            ),
                            title: Text(
                              'Requisitos para palavra-passe',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            children: [
                              for (final rule in _passwordRules)
                                _RuleRow(
                                  label: rule.label,
                                  met: rule.test(_password.text),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    _StepPage(
                      formKey: _formKeys[3],
                      title: 'Quase lá!',
                      subtitle: 'Diz-nos de onde és e aceita os termos.',
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _countryCode,
                          isExpanded: true,
                          decoration: authInputDecoration(
                            context,
                            label: 'País',
                          ),
                          items: [
                            for (final c in _countries)
                              DropdownMenuItem(
                                value: c.code,
                                child: Text(c.name),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _countryCode = v);
                          },
                        ),
                        const SizedBox(height: 20),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => setState(() {
                            _acceptedTerms = !_acceptedTerms;
                            _termsError = false;
                          }),
                          child: Row(
                            children: [
                              Checkbox(
                                value: _acceptedTerms,
                                onChanged: (v) => setState(() {
                                  _acceptedTerms = v ?? false;
                                  _termsError = false;
                                }),
                              ),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    text: 'Aceito os ',
                                    children: [
                                      TextSpan(
                                        text: 'termos e as condições',
                                        recognizer: _termsTap,
                                        style: TextStyle(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_termsError)
                          Padding(
                            padding: const EdgeInsets.only(left: 12, top: 4),
                            child: Text(
                              'Tens de aceitar os termos para continuar.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Pinned above the keyboard (Scaffold resizes for it).
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: AuthPrimaryButton(
                      label: isLast ? 'Criar conta' : 'Continuar',
                      loading: _loading,
                      onPressed: _next,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? Function(String?) _required(String message) {
    return (v) => (v == null || v.trim().isEmpty) ? message : null;
  }
}

// ===========================================================================
// Pieces
// ===========================================================================

/// Back arrow + animated progress bar + "Passo X de N".
class _Header extends StatelessWidget {
  const _Header({
    required this.step,
    required this.stepCount,
    required this.onBack,
  });

  final int step;
  final int stepCount;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 24, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Voltar',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: (step + 1) / stepCount),
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: colors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${step + 1}/$stepCount',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// One scrollable page of the flow: title, subtitle and its form fields.
class _StepPage extends StatelessWidget {
  const _StepPage({
    required this.formKey,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordRule {
  const _PasswordRule(this.label, this.test);

  final String label;
  final bool Function(String) test;
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = met ? colors.primary : colors.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
