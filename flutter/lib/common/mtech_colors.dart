import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/mtech_glass.dart';
import 'package:flutter_hbb/models/platform_model.dart';

/// Personalizacao de cores do aplicativo.
///
/// Modos:
///  - original: as cores padrao atuais do aplicativo (nada e sobrescrito);
///  - mtech: cores da logomarca M-Tech (azul-marinho + vermelho);
///  - custom: cores escolhidas pelo usuario.
class MtechColors {
  MtechColors._();

  static const Color navy = Color(0xFF1E3A6E);
  static const Color red = Color(0xFFED1C24);

  static const String _kMode = 'mtech-color-mode';
  static const String _kPrimary = 'mtech-color-primary';
  static const String _kAccent = 'mtech-color-accent';

  /// 'original', 'mtech' ou 'custom'.
  static String get mode {
    final v = bind.mainGetLocalOption(key: _kMode);
    return (v == 'mtech' || v == 'custom') ? v : 'original';
  }

  static Color? parse(String text) {
    final h = text.trim().replaceAll('#', '');
    if (h.length != 6) return null;
    final v = int.tryParse(h, radix: 16);
    return v == null ? null : Color(0xFF000000 | v);
  }

  static String toHex(Color c) =>
      '#${(c.value & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  /// Cor principal (botoes). Nulo = cor original.
  static Color? get primaryOverride {
    switch (mode) {
      case 'mtech':
        return navy;
      case 'custom':
        return parse(bind.mainGetLocalOption(key: _kPrimary));
    }
    return null;
  }

  /// Cor de destaque (barras, marcas, chaves). Nulo = cor original.
  static Color? get accentOverride {
    switch (mode) {
      case 'mtech':
        return red;
      case 'custom':
        return parse(bind.mainGetLocalOption(key: _kAccent));
    }
    return null;
  }

  /// Substitui MyTheme.accent nos lugares em que a cor de destaque aparece.
  static Color get accent => accentOverride ?? MyTheme.accent;

  /// Cores dos detalhes M-Tech (selecao Remota/Local, barras dos paineis).
  static Color get brandNavy => primaryOverride ?? navy;
  static Color get brandRed => accentOverride ?? red;

  static Color _on(Color c) =>
      c.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;

  /// Aplica as cores escolhidas sobre um tema existente.
  static ThemeData apply(ThemeData t) =>
      MtechGlass.applyTheme(_thinScrollbars(_applyColors(t)));

  /// Barras de rolagem finas (3 pixels) em todo o aplicativo.
  static ThemeData _thinScrollbars(ThemeData t) {
    return t.copyWith(
      scrollbarTheme: t.scrollbarTheme.copyWith(
        thickness: MaterialStateProperty.all(3.0),
        radius: const Radius.circular(3),
        crossAxisMargin: 2,
      ),
    );
  }

  static ThemeData _applyColors(ThemeData t) {
    final p = primaryOverride;
    final a = accentOverride;
    if (p == null && a == null) return t;
    final primary = p ?? t.colorScheme.primary;
    final secondary = a ?? t.colorScheme.secondary;
    var out = t.copyWith(
      colorScheme: t.colorScheme.copyWith(
        primary: primary,
        secondary: secondary,
        onPrimary: _on(primary),
        onSecondary: _on(secondary),
      ),
    );
    if (p != null) {
      final dark = t.brightness == Brightness.dark;
      out = out.copyWith(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: p,
            foregroundColor: _on(p),
            disabledForegroundColor: dark ? Colors.white70 : null,
            disabledBackgroundColor: dark ? Colors.white10 : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        ),
      );
    }
    return out;
  }

  static const String _kBg = 'mtech-bg';

  /// Fundo do aplicativo ('' = padrao).
  static String get backgroundId => bind.mainGetLocalOption(key: _kBg);

  static Future<void> setBackground(String id) async {
    await bind.mainSetLocalOption(key: _kBg, value: id);
  }

  static Future<void> setMode(String m) async {
    await bind.mainSetLocalOption(key: _kMode, value: m == 'original' ? '' : m);
  }

  static Future<void> setCustom(Color primary, Color accent) async {
    await bind.mainSetLocalOption(key: _kPrimary, value: toHex(primary));
    await bind.mainSetLocalOption(key: _kAccent, value: toHex(accent));
    await bind.mainSetLocalOption(key: _kMode, value: 'custom');
  }

  /// Volta para as cores originais (as atuais do aplicativo).
  static Future<void> reset() async {
    await bind.mainSetLocalOption(key: _kMode, value: '');
    await bind.mainSetLocalOption(key: _kPrimary, value: '');
    await bind.mainSetLocalOption(key: _kAccent, value: '');
    await bind.mainSetLocalOption(key: _kBg, value: '');
  }

  /// Redesenha todas as janelas com as cores novas.
  static Future<void> reload() async {
    await reloadAllWindows();
  }
}
