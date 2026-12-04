import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_theme.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import 'auth_controller.dart';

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
  String? _inlineError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _inlineError = null);

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _inlineError = 'MASUKKAN EMAIL DAN PASSWORD UNTUK MELANJUTKAN.';
      });
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    await ref.read(authControllerProvider.notifier).login(
          email: email,
          password: password,
        );

    if (!mounted) return;
    final authState = ref.read(authControllerProvider);
    if (authState.hasError) {
      setState(() {
        _inlineError = authState.error.toString().toUpperCase();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: c.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _BauhausLoginBackdropPainter(colors: c),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Theme Mode quick switcher in top-right corner
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () =>
                              ref.read(themeModeProvider.notifier).toggle(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: c.surfaceCard,
                              border: Border.all(color: c.border, width: 2),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  themeMode == ThemeMode.dark
                                      ? Icons.light_mode
                                      : Icons.dark_mode,
                                  size: 16,
                                  color: c.ink,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  themeMode == ThemeMode.dark
                                      ? 'LIGHT'
                                      : 'DARK',
                                  style: theme.textTheme.labelSmall
                                      ?.copyWith(color: c.ink),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Brand Header Card (matching onboarding_login mockup)
                      BauhausCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: c.primaryRed,
                                    border:
                                        Border.all(color: c.border, width: 3),
                                  ),
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: c.secondaryYellow,
                                      border:
                                          Border.all(color: c.border, width: 2),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'KRONO',
                                        style: theme.textTheme.displayLarge
                                            ?.copyWith(
                                          color: c.ink,
                                          height: 1.0,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          _ColorDot(color: c.primaryRed),
                                          const SizedBox(width: 6),
                                          _ColorDot(color: c.secondaryYellow),
                                          const SizedBox(width: 6),
                                          _ColorDot(color: c.tertiaryBlue),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              height: 2,
                              width: double.infinity,
                              color: c.border,
                              margin: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            Text(
                              'GEOMETRIC CLARITY FOR YOUR FINANCES.',
                              style: theme.textTheme.labelMedium
                                  ?.copyWith(color: c.ink),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Login Form Card (ONLY Email & Password — NO Register Button!)
                      BauhausCard(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: c.border,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'MEMBER ACCESS',
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(color: c.ink),
                                    ),
                                    const BauhausBadge(label: 'VAULT 01'),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (_inlineError != null) ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: c.primaryRed,
                                    border:
                                        Border.all(color: c.border, width: 2),
                                  ),
                                  child: Text(
                                    _inlineError!,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(color: c.onPrimaryRed),
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                              BauhausInput(
                                label: 'EMAIL ADDRESS',
                                controller: _emailController,
                                hintText: 'user@bauhausfin.test',
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                validator: (value) {
                                  if (value == null ||
                                      !value.trim().contains('@')) {
                                    return 'Masukkan alamat email yang valid';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              BauhausInput(
                                label: 'PASSWORD',
                                controller: _passwordController,
                                hintText: '••••••••••••',
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                onSubmitted: (_) => _submit(),
                                suffixWidget: InkWell(
                                  onTap: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  child: Container(
                                    height: 48,
                                    width: 48,
                                    decoration: BoxDecoration(
                                      color: c.surfaceContainer,
                                      border: Border(
                                        left: BorderSide(
                                          color: c.border,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: c.ink,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              BauhausButton(
                                label: 'SIGN IN',
                                trailingIcon: Icons.arrow_forward,
                                isLoading: isLoading,
                                onPressed: isLoading ? null : _submit,
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'AKUN DIKELOLA OLEH ADMIN MELALUI PORTAL KRONO.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: c.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Geometric Footer Strip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: c.surfaceCard,
                          border: Border.all(color: c.border, width: 2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: c.tertiaryBlue,
                                    shape: BoxShape.circle,
                                    border:
                                        Border.all(color: c.border, width: 1.5),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'SANCTUM TOKEN LEDGER',
                                  style: theme.textTheme.labelSmall
                                      ?.copyWith(color: c.ink),
                                ),
                              ],
                            ),
                            Text(
                              'INC 1.0',
                              style: theme.textTheme.labelSmall
                                  ?.copyWith(color: c.inkMuted),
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
        ],
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      color: color,
    );
  }
}

class _BauhausLoginBackdropPainter extends CustomPainter {
  const _BauhausLoginBackdropPainter({required this.colors});

  final BauhausColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = colors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Top-right blue rectangle
    final topRightRect = Rect.fromLTWH(size.width * 0.68, -12, size.width * 0.36, 148);
    canvas.drawRect(topRightRect, Paint()..color = colors.tertiaryBlue);
    canvas.drawRect(topRightRect, stroke);

    // Top-left red circle
    final topLeftCircle = Offset(size.width * 0.11, 84);
    canvas.drawCircle(topLeftCircle, 60, Paint()..color = colors.primaryRed);
    canvas.drawCircle(topLeftCircle, 60, stroke);

    // Mid-right mustard triangle
    final triangle = Path()
      ..moveTo(size.width, size.height * 0.32)
      ..lineTo(size.width * 0.72, size.height * 0.50)
      ..lineTo(size.width, size.height * 0.53)
      ..close();
    canvas.drawPath(triangle, Paint()..color = colors.secondaryYellow);
    canvas.drawPath(triangle, stroke);

    // Bottom-left yellow square
    final bottomLeftSquare = Rect.fromLTWH(-12, size.height * 0.78, 76, 76);
    canvas.drawRect(bottomLeftSquare, Paint()..color = colors.secondaryYellow);
    canvas.drawRect(bottomLeftSquare, stroke);

    // Bottom-right blue vertical bar
    final bottomRightRect = Rect.fromLTWH(size.width * 0.84, size.height * 0.81, 70, 160);
    canvas.drawRect(bottomRightRect, Paint()..color = colors.tertiaryBlue);
    canvas.drawRect(bottomRightRect, stroke);

    // Bottom-left red circle
    final bottomCircle = Offset(size.width * 0.22, size.height * 0.96);
    canvas.drawCircle(bottomCircle, 52, Paint()..color = colors.primaryRed);
    canvas.drawCircle(bottomCircle, 52, stroke);

    // Structural Mondrian lines
    canvas.drawLine(const Offset(0, 136), Offset(size.width, 136), stroke);
    canvas.drawLine(
      Offset(size.width * 0.68, 0),
      Offset(size.width * 0.68, 136),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _BauhausLoginBackdropPainter oldDelegate) =>
      oldDelegate.colors != colors;
}
