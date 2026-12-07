import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common/mtech_palettes.dart';
import 'package:flutter_hbb/models/platform_model.dart';

/// Visual "Liquid Glass": fundo em degrade, paineis translucidos com
/// desfoque e botoes que se movem ao passar o mouse.
/// Vale so no tema escuro. A opcao "Classico" desliga tudo isso.
class MtechGlass {
  MtechGlass._();

  static const String _kStyle = 'mtech-style';

  /// Ligado por padrao. 'classic' = visual anterior.
  static bool get enabled =>
      bind.mainGetLocalOption(key: _kStyle) != 'classic';

  static Future<void> setEnabled(bool on) async {
    await bind.mainSetLocalOption(key: _kStyle, value: on ? '' : 'classic');
  }

  static const Color panelTop = Color(0x26FFFFFF);
  static const Color panelBottom = Color(0x0DFFFFFF);
  static const Color panelBorder = Color(0x33FFFFFF);
  static const Color surface = Color(0x14FFFFFF);

  // Versao clara (estilo macOS): vidro branco translucido.
  static const Color lightTop = Color(0xC8FFFFFF);
  static const Color lightBottom = Color(0x80FFFFFF);
  static const Color lightBorder = Color(0xE6FFFFFF);
  static const Color lightSurface = Color(0x80FFFFFF);

  static bool isActive(BuildContext context) => enabled;

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? surface : lightSurface;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? panelBorder : lightBorder;

  /// Deixa as superficies dos temas translucidas.
  static ThemeData applyTheme(ThemeData t) {
    if (!enabled) return t;
    final dark = t.brightness == Brightness.dark;
    return t.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: t.colorScheme
          .copyWith(background: dark ? surface : const Color(0x73FFFFFF)),
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  const _Glow(this.color, this.size);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
        ),
      ),
    );
  }
}

/// Fundo da janela: degrade escuro com dois brilhos coloridos.
class MtechGlassBackground extends StatelessWidget {
  final Widget child;
  const MtechGlassBackground({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!MtechGlass.isActive(context)) return child;
    final dark = MtechGlass.isDark(context);
    final pal = MtechPalettes.byId(bind.mainGetLocalOption(key: 'mtech-bg'));
    final List<Color> grad = pal != null
        ? (dark ? pal.dark : pal.light)
        : (dark
            ? const [Color(0xFF0A1024), Color(0xFF101A3C), Color(0xFF1A1142)]
            : const [Color(0xFFE6EFFF), Color(0xFFF1ECFF), Color(0xFFFFE9F2)]);
    final List<Color> glow = pal != null
        ? (dark ? pal.darkGlow : pal.lightGlow)
        : (dark
            ? const [Color(0x663B82F6), Color(0x668B5CF6)]
            : const [Color(0x6660A5FA), Color(0x66F0ABFC)]);
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: grad,
              ),
            ),
          ),
        ),
        Positioned(left: -140, top: -140, child: _Glow(glow[0], 560)),
        Positioned(right: -160, bottom: -180, child: _Glow(glow[1], 640)),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// Painel de vidro: translucido, com desfoque e borda clara.
class MtechGlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  const MtechGlassPanel(
      {Key? key,
      required this.child,
      this.padding = EdgeInsets.zero,
      this.radius = 16})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    if (!MtechGlass.isActive(context)) {
      return Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: r,
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: child,
      );
    }
    final dark = MtechGlass.isDark(context);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? const [MtechGlass.panelTop, MtechGlass.panelBottom]
                  : const [MtechGlass.lightTop, MtechGlass.lightBottom],
            ),
            border: Border.all(color: MtechGlass.borderOf(context)),
            boxShadow: [
              BoxShadow(
                  color: dark
                      ? const Color(0x33000000)
                      : const Color(0x261E3A6E),
                  blurRadius: 24,
                  offset: const Offset(0, 8)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Faz o filho crescer um pouco ao passar o mouse.
class MtechHoverLift extends StatefulWidget {
  final Widget child;
  final double scale;
  const MtechHoverLift({Key? key, required this.child, this.scale = 1.05})
      : super(key: key);

  @override
  State<MtechHoverLift> createState() => _MtechHoverLiftState();
}

class _MtechHoverLiftState extends State<MtechHoverLift> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    if (!MtechGlass.enabled) return widget.child;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Cartao de vidro da coluna esquerda (ID, senha, acesso e rede).
class MtechSideCard extends StatelessWidget {
  final Widget child;
  const MtechSideCard({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 5, 12, 5),
      child: MtechGlassPanel(
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        radius: 14,
        child: child,
      ),
    );
  }
}

/// Moldura do aviso "Por que instalar?": cartao de vidro no visual
/// Liquid Glass; no Classico, a faixa em degrade de antes.
class MtechInstallShell extends StatelessWidget {
  final Widget child;
  final Color start;
  final Color end;
  const MtechInstallShell(
      {Key? key, required this.child, required this.start, required this.end})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (MtechGlass.isActive(context)) {
      return MtechGlassPanel(
          padding: const EdgeInsets.all(16), radius: 14, child: child);
    }
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [start, end],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: child,
    );
  }
}
