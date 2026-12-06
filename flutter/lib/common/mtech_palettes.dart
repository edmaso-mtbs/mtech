import 'package:flutter/material.dart';

/// Paleta pronta: cores dos botoes e dos destaques, mais o fundo do vidro
/// (3 cores do degrade e 2 brilhos), nas versoes escura e clara.
class MtechPalette {
  final String id;
  final String name;
  final Color primary;
  final Color accent;
  final List<Color> dark;
  final List<Color> darkGlow;
  final List<Color> light;
  final List<Color> lightGlow;

  const MtechPalette({
    required this.id,
    required this.name,
    required this.primary,
    required this.accent,
    required this.dark,
    required this.darkGlow,
    required this.light,
    required this.lightGlow,
  });
}

class MtechPalettes {
  MtechPalettes._();

  static const List<MtechPalette> all = [
    MtechPalette(
      id: 'oceano',
      name: 'Oceano',
      primary: Color(0xFF0077B6),
      accent: Color(0xFF00B4D8),
      dark: [Color(0xFF03111F), Color(0xFF06304A), Color(0xFF0A4A6A)],
      darkGlow: [Color(0x6600B4D8), Color(0x660077B6)],
      light: [Color(0xFFE0F4FF), Color(0xFFD4ECFB), Color(0xFFE8F7F5)],
      lightGlow: [Color(0x6648CAE4), Color(0x66ADE8F4)],
    ),
    MtechPalette(
      id: 'por-do-sol',
      name: 'Pôr do sol',
      primary: Color(0xFFE76F51),
      accent: Color(0xFFF4A261),
      dark: [Color(0xFF1F0B14), Color(0xFF3A1226), Color(0xFF4A1A1A)],
      darkGlow: [Color(0x66F4A261), Color(0x66E63946)],
      light: [Color(0xFFFFF0E6), Color(0xFFFFE3E0), Color(0xFFFFF4D6)],
      lightGlow: [Color(0x66FFB68A), Color(0x66FF8FA3)],
    ),
    MtechPalette(
      id: 'floresta',
      name: 'Floresta',
      primary: Color(0xFF2D6A4F),
      accent: Color(0xFF52B788),
      dark: [Color(0xFF04140D), Color(0xFF0B2A1C), Color(0xFF123B26)],
      darkGlow: [Color(0x6652B788), Color(0x66168A5B)],
      light: [Color(0xFFE6F6EC), Color(0xFFDDF1E6), Color(0xFFEFF8DD)],
      lightGlow: [Color(0x6674C69D), Color(0x66B7E4C7)],
    ),
    MtechPalette(
      id: 'violeta',
      name: 'Violeta',
      primary: Color(0xFF6D28D9),
      accent: Color(0xFFEC4899),
      dark: [Color(0xFF120A24), Color(0xFF24104A), Color(0xFF3A1060)],
      darkGlow: [Color(0x668B5CF6), Color(0x66EC4899)],
      light: [Color(0xFFF1E8FF), Color(0xFFE9E0FF), Color(0xFFFFE4F1)],
      lightGlow: [Color(0x66A78BFA), Color(0x66F9A8D4)],
    ),
    MtechPalette(
      id: 'grafite',
      name: 'Grafite',
      primary: Color(0xFF374151),
      accent: Color(0xFF9CA3AF),
      dark: [Color(0xFF0B0D12), Color(0xFF151922), Color(0xFF1D222C)],
      darkGlow: [Color(0x449CA3AF), Color(0x44374151)],
      light: [Color(0xFFF1F3F6), Color(0xFFE9ECF1), Color(0xFFF4F4F6)],
      lightGlow: [Color(0x66CBD5E1), Color(0x66E5E7EB)],
    ),
    MtechPalette(
      id: 'rubi',
      name: 'Rubi',
      primary: Color(0xFFB91C1C),
      accent: Color(0xFFEF4444),
      dark: [Color(0xFF1A0709), Color(0xFF2E0B10), Color(0xFF3F0F18)],
      darkGlow: [Color(0x66EF4444), Color(0x66B91C1C)],
      light: [Color(0xFFFFECEC), Color(0xFFFFE0E0), Color(0xFFFFF0E8)],
      lightGlow: [Color(0x66FCA5A5), Color(0x66FECACA)],
    ),
  ];

  static MtechPalette? byId(String id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }
}
