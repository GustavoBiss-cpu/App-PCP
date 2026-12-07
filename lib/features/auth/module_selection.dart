import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Módulos disponíveis para o usuário escolher depois do login.
enum SheftModule { business, personal, studies }

/// Tela de seleção de módulo do SheftGrid.
///
/// Não depende de nenhum outro arquivo do projeto. Exemplo de uso:
///
/// ```dart
/// ModuleSelectionScreen(
///   userName: 'Lucas Silva',
///   userAvatar: const NetworkImage('https://...'),
///   onModuleSelected: (module) {
///     switch (module) {
///       case SheftModule.business: /* Navigator.push(...) */ break;
///       case SheftModule.personal: break;
///       case SheftModule.studies: break;
///     }
///   },
/// )
/// ```
class ModuleSelectionScreen extends StatelessWidget {
  const ModuleSelectionScreen({
    super.key,
    required this.userName,
    required this.onModuleSelected,
    this.userAvatar,
    this.onUserTap,
    this.onSettingsTap,
  });

  final String userName;
  final ImageProvider? userAvatar;
  final ValueChanged<SheftModule> onModuleSelected;
  final VoidCallback? onUserTap;
  final VoidCallback? onSettingsTap;

  static const double _wideBreakpoint = 900;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _CornerPatternPainter()),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= _wideBreakpoint;
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: wide ? _buildWide() : _buildNarrow(),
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

  // ---------------------------------------------------------------- layouts

  Widget _buildWide() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopBar(
          wide: true,
          userName: userName,
          userAvatar: userAvatar,
          onUserTap: onUserTap,
          onSettingsTap: onSettingsTap,
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(_C.logoWidth + 70, 0, 56, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Heading(large: true)),
              Padding(padding: EdgeInsets.only(top: 40), child: _Tagline()),
            ],
          ),
        ),
        const SizedBox(height: 36),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 56),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < _modules.length; i++) ...[
                      if (i > 0) const SizedBox(width: 48),
                      Expanded(
                        child: _ModuleCard(
                          spec: _modules[i],
                          onTap: () => onModuleSelected(_modules[i].module),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        const Padding(
          padding: EdgeInsets.fromLTRB(64, 28, 64, 28),
          child: _Footer(wide: true),
        ),
      ],
    );
  }

  Widget _buildNarrow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopBar(
          wide: false,
          userName: userName,
          userAvatar: userAvatar,
          onUserTap: onUserTap,
          onSettingsTap: onSettingsTap,
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: _Heading(large: false),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              for (var i = 0; i < _modules.length; i++) ...[
                if (i > 0) const SizedBox(height: 20),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: _ModuleCard(
                      spec: _modules[i],
                      onTap: () => onModuleSelected(_modules[i].module),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const Spacer(),
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: _Footer(wide: false),
        ),
      ],
    );
  }
}

// ======================================================================
// Cores e dados dos módulos (valores estimados a partir da imagem)
// ======================================================================

class _C {
  _C._();

  static const double logoWidth = 180;

  static const background = Color(0xFFF5F7FC);
  static const logoBar = Color(0xFF0B2342);
  static const navy = Color(0xFF0E2A52);
  static const brandBlue = Color(0xFF1A6FE0);
  static const logoBlue = Color(0xFF5AA2F8);
  static const muted = Color(0xFF8A96AE);
  static const mutedStrong = Color(0xFF7B88A8);
  static const subtitle = Color(0xFF7F8CAB);
  static const divider = Color(0xFFD3DAE6);
  static const accentBar = Color(0xFFC9D6EE);
}

class _ModuleSpec {
  const _ModuleSpec({
    required this.module,
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.border,
    required this.iconBackground,
    required this.iconColor,
    required this.titleColor,
    required this.textColor,
    required this.buttonColor,
  });

  final SheftModule module;
  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradient;
  final Color border;
  final Color iconBackground;
  final Color iconColor;
  final Color titleColor;
  final Color textColor;
  final Color buttonColor;
}

const _modules = <_ModuleSpec>[
  _ModuleSpec(
    module: SheftModule.business,
    title: 'Empresarial',
    description: 'Gestão empresarial,\nplanejamento e controle\nda produção.',
    icon: Icons.apartment_outlined,
    gradient: [Color(0xFFEAF2FD), Color(0xFFE3EDFB)],
    border: Color(0xFFCFE0F5),
    iconBackground: Color(0xFFD3E3F8),
    iconColor: Color(0xFF1B4F8F),
    titleColor: Color(0xFF164A86),
    textColor: Color(0xFF4B5B7C),
    buttonColor: Color(0xFF174C8C),
  ),
  _ModuleSpec(
    module: SheftModule.personal,
    title: 'Pessoal',
    description:
        'Organização financeira,\nobjetivos, produtividade\ne desenvolvimento pessoal.',
    icon: Icons.person_outline,
    gradient: [Color(0xFFE8F7EE), Color(0xFFE2F4EA)],
    border: Color(0xFFCDEBD9),
    iconBackground: Color(0xFFCFE9DD),
    iconColor: Color(0xFF0A6D47),
    titleColor: Color(0xFF0A6B45),
    textColor: Color(0xFF4C5E5C),
    buttonColor: Color(0xFF0B6B47),
  ),
  _ModuleSpec(
    module: SheftModule.studies,
    title: 'Estudos',
    description:
        'Aprendizado de PCP,\nferramentas organizacionais\ne sistemas de gestão.',
    icon: Icons.school_outlined,
    gradient: [Color(0xFFEFEBFB), Color(0xFFE9E4F8)],
    border: Color(0xFFDAD3F3),
    iconBackground: Color(0xFFDCD5F4),
    iconColor: Color(0xFF3A2A7C),
    titleColor: Color(0xFF38227C),
    textColor: Color(0xFF50477A),
    buttonColor: Color(0xFF38227A),
  ),
];

// ======================================================================
// Barra superior: logo, usuário e configurações
// ======================================================================

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.wide,
    required this.userName,
    required this.userAvatar,
    required this.onUserTap,
    required this.onSettingsTap,
  });

  final bool wide;
  final String userName;
  final ImageProvider? userAvatar;
  final VoidCallback? onUserTap;
  final VoidCallback? onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final showName = MediaQuery.of(context).size.width >= 600;

    return Padding(
      padding: EdgeInsets.only(bottom: wide ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _LogoBar(),
          const Spacer(),
          Padding(
            padding: EdgeInsets.only(top: 18, right: wide ? 40 : 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: onUserTap,
                  borderRadius: BorderRadius.circular(24),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Avatar(name: userName, image: userAvatar),
                        if (showName) ...[
                          const SizedBox(width: 10),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 160),
                            child: Text(
                              userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF1F2F4F),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          size: 20,
                          color: _C.muted,
                        ),
                      ],
                    ),
                  ),
                ),
                if (wide)
                  Container(
                    width: 1,
                    height: 36,
                    margin: const EdgeInsets.symmetric(horizontal: 22),
                    color: _C.divider,
                  )
                else
                  const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Configurações',
                  onPressed: onSettingsTap,
                  icon: const Icon(
                    Icons.settings_outlined,
                    size: 26,
                    color: _C.navy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Faixa azul-marinho com o logotipo, no canto superior esquerdo.
/// Para usar o arquivo de logo real, troque o conteúdo por
/// `Image.asset('assets/logo_dark.png')`.
class _LogoBar extends StatelessWidget {
  const _LogoBar();

  Widget _tile(Color color) => Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFF2F7FE);
    return Semantics(
      label: 'SheftGrid',
      child: Container(
        height: 80,
        constraints: const BoxConstraints(minWidth: _C.logoWidth),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        color: _C.logoBar,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [_tile(_C.logoBlue), const SizedBox(width: 3), _tile(white)]),
                const SizedBox(height: 3),
                Row(children: [_tile(_C.logoBlue), const SizedBox(width: 3), _tile(white)]),
              ],
            ),
            const SizedBox(width: 10),
            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Sheft', style: TextStyle(color: Colors.white)),
                  TextSpan(text: 'Grid', style: TextStyle(color: _C.logoBlue)),
                ],
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.image});

  final String name;
  final ImageProvider? image;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 20,
      backgroundColor: const Color(0xFFDDE6F5),
      backgroundImage: image,
      child: image == null
          ? Text(
              _initials,
              style: const TextStyle(
                color: _C.navy,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }
}

// ======================================================================
// Cabeçalho e rodapé
// ======================================================================

class _Heading extends StatelessWidget {
  const _Heading({required this.large});

  final bool large;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Bem-vindo ao',
          style: TextStyle(
            color: _C.mutedStrong,
            fontSize: large ? 24 : 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text.rich(
          TextSpan(
            children: const [
              TextSpan(text: 'Sheft', style: TextStyle(color: _C.navy)),
              TextSpan(text: 'Grid', style: TextStyle(color: _C.brandBlue)),
            ],
            style: TextStyle(
              fontSize: large ? 62 : 46,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Escolha o ambiente ideal para o seu momento.',
          style: TextStyle(
            color: _C.subtitle,
            fontSize: large ? 19 : 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _Tagline extends StatelessWidget {
  const _Tagline();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mais organização\npara o que importa.',
          style: TextStyle(color: _C.muted, fontSize: 14, height: 1.35),
        ),
        SizedBox(height: 10),
        _AccentBar(),
      ],
    );
  }
}

class _AccentBar extends StatelessWidget {
  const _AccentBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 3,
      decoration: BoxDecoration(
        color: _C.accentBar,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.wide});

  final bool wide;

  static const _style = TextStyle(color: _C.muted, fontSize: 14, height: 1.4);

  @override
  Widget build(BuildContext context) {
    const left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _AccentBar(),
        SizedBox(height: 10),
        Text('Diferentes caminhos.\nUm mesmo propósito.', style: _style),
      ],
    );
    const right = Text('Planejar hoje.\nConquistar amanhã.', style: _style);

    if (wide) {
      return const Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [left, right],
      );
    }
    return const Column(
      children: [
        Text(
          'Diferentes caminhos. Um mesmo propósito.',
          textAlign: TextAlign.center,
          style: _style,
        ),
        Text(
          'Planejar hoje. Conquistar amanhã.',
          textAlign: TextAlign.center,
          style: _style,
        ),
      ],
    );
  }
}

// ======================================================================
// Cartão de módulo
// ======================================================================

class _ModuleCard extends StatefulWidget {
  const _ModuleCard({required this.spec, required this.onTap});

  final _ModuleSpec spec;
  final VoidCallback onTap;

  @override
  State<_ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<_ModuleCard> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.spec;
    final lifted = _hovered || _focused;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final radius = BorderRadius.circular(18);

    return Semantics(
      button: true,
      label: 'Acessar módulo ${s.title}',
      onTap: widget.onTap,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0.0, lifted ? -4.0 : 0.0, 0.0),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: s.gradient,
            ),
            border: Border.all(
              color: _focused ? s.buttonColor : s.border,
              width: _focused ? 2 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0x1A102A5C),
                blurRadius: lifted ? 32 : 20,
                offset: Offset(0, lifted ? 14 : 8),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: widget.onTap,
              onFocusChange: (value) => setState(() => _focused = value),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: s.iconBackground,
                      ),
                      child: Icon(s.icon, size: 56, color: s.iconColor),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      s.title,
                      style: TextStyle(
                        color: s.titleColor,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Altura mínima de 3 linhas para alinhar os botões dos cartões.
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 16 * 1.5 * 3),
                      child: Text(
                        s.description,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: s.textColor,
                          fontSize: 16,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: _AccessButton(color: s.buttonColor),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão visual "Acessar →". O toque é tratado pelo cartão inteiro, para
/// que exista um único alvo de toque e de foco por módulo.
class _AccessButton extends StatelessWidget {
  const _AccessButton({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Acessar',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(width: 14),
          Icon(Icons.arrow_right_alt, color: Colors.white, size: 28),
        ],
      ),
    );
  }
}

// ======================================================================
// Padrão decorativo discreto no canto inferior direito
// ======================================================================

class _CornerPatternPainter extends CustomPainter {
  const _CornerPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const tile = 26.0;
    const pitch = tile + 5.0;
    const reach = 240.0;

    canvas.save();
    canvas.translate(size.width, size.height);
    canvas.rotate(math.pi / 4);
    for (var i = -9; i <= 1; i++) {
      for (var j = -9; j <= 1; j++) {
        final cx = i * pitch;
        final cy = j * pitch;
        final distance = math.sqrt(cx * cx + cy * cy);
        if (distance > reach) continue;
        final alpha = 0.16 * (1 - distance / reach);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, cy), width: tile, height: tile),
            const Radius.circular(7),
          ),
          Paint()..color = Color.fromRGBO(120, 140, 185, alpha),
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}