import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Cores estimadas a partir da imagem da tela de login.
/// Ajuste aqui se o design oficial tiver valores diferentes.
class SheftColors {
  SheftColors._();

  static const background = Color(0xFFF5F7FC);
  static const navy = Color(0xFF13264B);
  static const primary = Color(0xFF2B6CCB);
  static const brandBlue = Color(0xFF1A6FE0);
  static const textMuted = Color(0xFF8A94A8);
  static const icon = Color(0xFF7A869A);
  static const border = Color(0xFFD5DAE3);
  static const error = Color(0xFFD64545);

  // Faixas decorativas (canto superior direito)
  static const barBlue = Color(0xFF2B6CCB);
  static const barTeal = Color(0xFF55B5B5);
  static const barPurple = Color(0xFF9B9BD2);

  // Faixas decorativas (canto inferior esquerdo)
  static const barBlueSoft = Color(0xFFB7C8E8);
  static const barTealSoft = Color(0xFFB8DEDC);
  static const barPurpleSoft = Color(0xFFC8C8E8);
}

/// Tela de login do SheftGrid.
///
/// [onLogin] recebe e-mail e senha já validados. Se lançar uma exceção, a
/// mensagem é exibida em um SnackBar. [onForgotPassword] é chamado ao tocar
/// em "Esqueceu sua senha?".
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.onLogin, this.onForgotPassword});

  final Future<void> Function(String email, String password)? onLogin;
  final VoidCallback? onForgotPassword;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _loading = false;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Informe seu e-mail';
    if (!_emailPattern.hasMatch(email)) return 'Digite um e-mail válido';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Informe sua senha';
    return null;
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await widget.onLogin?.call(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível entrar: $error')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: SheftColors.textMuted, fontSize: 14),
      prefixIcon: Icon(icon, size: 20, color: SheftColors.icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      enabledBorder: border(SheftColors.border),
      focusedBorder: border(SheftColors.primary, 1.6),
      errorBorder: border(SheftColors.error),
      focusedErrorBorder: border(SheftColors.error, 1.6),
      errorStyle: const TextStyle(color: SheftColors.error, fontSize: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SheftColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _BarsPainter())),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(0.0, constraints.maxHeight - 32),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: _buildCard(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    const labelStyle = TextStyle(
      color: SheftColors.navy,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14102A5C),
            blurRadius: 40,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: _SheftGridLogo()),
              const SizedBox(height: 12),
              const _BrandTitle(),
              const SizedBox(height: 14),
              // A quebra de linha é explícita para evitar a palavra "organizar"
              // sozinha em uma linha, como aparece na imagem de referência.
              const Text(
                'Uma única plataforma para organizar\n'
                'sua vida, seu trabalho e seus estudos.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: SheftColors.textMuted,
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 28),
              const Text('E-mail', style: labelStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                enableSuggestions: false,
                validator: _validateEmail,
                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                decoration: _decoration(
                  hint: 'Digite seu e-mail',
                  icon: Icons.mail_outline,
                ),
              ),
              const SizedBox(height: 20),
              const Text('Senha', style: labelStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _passwordController,
                focusNode: _passwordFocus,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                autocorrect: false,
                enableSuggestions: false,
                validator: _validatePassword,
                onFieldSubmitted: (_) => _submit(),
                decoration: _decoration(
                  hint: 'Digite sua senha',
                  icon: Icons.lock_outline,
                  suffix: IconButton(
                    tooltip:
                        _obscurePassword ? 'Mostrar senha' : 'Ocultar senha',
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: SheftColors.icon,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SheftColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFF8FB0E3),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Entrar'),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: _loading ? null : widget.onForgotPassword,
                  style: TextButton.styleFrom(
                    foregroundColor: SheftColors.primary,
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  child: const Text('Esqueceu sua senha?'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nome da marca: "Sheft" em azul-marinho e "Grid" em azul.
class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Sheft', style: TextStyle(color: SheftColors.navy)),
          TextSpan(text: 'Grid', style: TextStyle(color: SheftColors.brandBlue)),
        ],
        style: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Logotipo: grade 2x2 de quadrados arredondados.
/// Para usar o arquivo de logo real, troque este widget por
/// `Image.asset('assets/logo.png', width: 70)`.
class _SheftGridLogo extends StatelessWidget {
  const _SheftGridLogo();

  static const double _tile = 32;
  static const double _gap = 6;

  Widget _square({
    required List<Color> colors,
    required Color borderColor,
    List<BoxShadow> shadows = const [],
  }) {
    return Container(
      width: _tile,
      height: _tile,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: shadows,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const softBorder = Color(0xFFD6E4F8);
    const softFill = [Color(0xFFF4F8FE), Color(0xFFE6EFFB)];
    const glow = [
      BoxShadow(color: Color(0x332B7BE8), blurRadius: 10, offset: Offset(0, 4)),
    ];

    return Semantics(
      label: 'Logotipo do SheftGrid',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _square(
                colors: const [Color(0xFFB4D4FA), Color(0xFF8DBBF6)],
                borderColor: const Color(0xFFDCEAFC),
                shadows: glow,
              ),
              const SizedBox(width: _gap),
              _square(colors: softFill, borderColor: softBorder),
            ],
          ),
          const SizedBox(height: _gap),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _square(
                colors: const [Color(0xFF6DAFFA), Color(0xFF4A92F0)],
                borderColor: const Color(0xFFBFD9FA),
                shadows: glow,
              ),
              const SizedBox(width: _gap),
              _square(colors: softFill, borderColor: softBorder),
            ],
          ),
        ],
      ),
    );
  }
}

/// Faixas diagonais decorativas do fundo (canto superior direito e canto
/// inferior esquerdo). As posições são relativas aos cantos e são reduzidas
/// em telas estreitas para não cobrir o formulário.
class _BarsPainter extends CustomPainter {
  const _BarsPainter();

  // Direção das faixas: para cima e para a direita / para baixo e para a esquerda.
  static const double _towardTopRight = -math.pi / 4;
  static const double _towardBottomLeft = 3 * math.pi / 4;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // 1.0 em telas de ~1200 px de largura; diminui em telas menores.
    final s = (w / 1200).clamp(0.45, 1.0).toDouble();
    final thickness = 64 * s;
    final length = 520 * s;

    void bar(Offset tip, double angle, Color color) {
      canvas.save();
      canvas.translate(tip.dx, tip.dy);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, -thickness / 2, length, thickness),
          Radius.circular(22 * s),
        ),
        Paint()..color = color,
      );
      canvas.restore();
    }

    // Canto superior direito
    bar(Offset(w - 300 * s, 160 * s), _towardTopRight, SheftColors.barBlue);
    bar(Offset(w - 168 * s, 185 * s), _towardTopRight, SheftColors.barTeal);
    bar(Offset(w - 98 * s, 265 * s), _towardTopRight, SheftColors.barPurple);

    // Canto inferior esquerdo
    bar(Offset(110 * s, h - 285 * s), _towardBottomLeft,
        SheftColors.barBlueSoft);
    bar(Offset(160 * s, h - 165 * s), _towardBottomLeft,
        SheftColors.barTealSoft);
    bar(Offset(235 * s, h - 85 * s), _towardBottomLeft,
        SheftColors.barPurpleSoft);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}